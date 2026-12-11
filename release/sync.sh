#!/usr/bin/env bash
# Builds the directory-release branch, the only thing the Claude directory
# reads, from a release tag: copies a fixed file list, runs the guards, and
# commits "Sync from <tag>". Never edit directory-release by hand.
# See CLAUDE.md §2.
#
#   release/sync.sh <tag>            build, check, commit and push directory-release
#   release/sync.sh <ref> --dry-run  build and check only; nothing is committed
set -euo pipefail

BRANCH=directory-release
REPO_URL=https://github.com/zeeshanhanif/agentic-sdlc-kit
GUARD_KIB=480   # margin under the directory's 500 KiB cap on non-image text
# Everything that ships. release/README.md is written as README.md.
SHIP=(skills .claude-plugin/plugin.json .claude-plugin/icon.png LICENSE NOTICE release/README.md)

ref=${1:-}
mode=${2:-}
if [ -z "$ref" ]; then echo "usage: release/sync.sh <tag> [--dry-run]" >&2; exit 2; fi
if [ -n "$mode" ] && [ "$mode" != --dry-run ]; then echo "unknown option: $mode" >&2; exit 2; fi
commit=$(git rev-parse -q --verify "$ref^{commit}") || { echo "not a commit: $ref" >&2; exit 2; }

build=$(mktemp -d)
trap 'rm -rf "$build" "$build.index"' EXIT
git archive "$commit" -- "${SHIP[@]}" | tar -x -C "$build"
mv "$build/release/README.md" "$build/README.md"
rmdir "$build/release"

fail=0
err() { echo "FAIL: $*" >&2; fail=1; }

# Guard: file types, refused names, hidden paths, and total non-image text.
total=0
count=0
while IFS= read -r -d '' f; do
  rel=${f#"$build"/}
  count=$((count + 1))
  case "$rel" in
    *.png|*.jpg|*.jpeg|*.gif|*.webp|*.ico) ;;
    *) total=$((total + $(wc -c < "$f"))) ;;
  esac
  case "$rel" in
    *.md|*.txt|*.json|*.yaml|*.yml|*.png|*.jpg|*.jpeg|*.gif|*.webp|*.ico|LICENSE|NOTICE) ;;
    *) err "file type the directory refuses: $rel" ;;
  esac
  case "/$rel" in
    */CLAUDE.md|*/CLAUDE.local.md|*/AGENTS.md) err "file name the directory refuses: $rel" ;;
  esac
  case "$rel" in
    .claude-plugin/plugin.json|.claude-plugin/icon.png) ;;
    .claude-plugin/*) err "only plugin.json and icon.png may sit in .claude-plugin: $rel" ;;
    .*|*/.*) err "hidden path: $rel" ;;
  esac
done < <(find "$build" -type f -print0)
kib=$(( (total + 1023) / 1024 ))
echo "Payload: $count files, non-image text $total bytes ($kib KiB); guard $GUARD_KIB KiB, directory cap 500 KiB"
[ "$total" -le $((GUARD_KIB * 1024)) ] || err "non-image text is $kib KiB, over the $GUARD_KIB KiB guard"

# Guard: the short README runs nothing.
if grep -nEi '(^|[^[:alnum:]_-])(npx|bunx|pnpx|uvx|pipx|curl|wget)([^[:alnum:]_-]|$)|\|[[:space:]]*(ba|z)?sh([^[:alnum:]]|$)' "$build/README.md" >&2; then
  err "README.md holds a download-and-run command (lines above)"
fi

# Guard: every README link is absolute; links into this repo point at a file
# that exists at <ref>, and at a heading that exists in it.
slugs() {  # GitHub-style heading anchors of a Markdown file at <ref>, skipping code fences
  git show "$commit:$1" | perl -CS -ne '
    if (/^\s*(```|~~~)/) { $fence = !$fence; next } next if $fence;
    next unless /^#{1,6}\s+(.*?)\s*#*\s*$/;
    $_ = lc $1; s/[^\w\- ]//g; s/ /-/g; print "$_\n"'
}
while IFS= read -r link; do
  case "$link" in
    "$REPO_URL"/blob/main/*)
      target=${link#"$REPO_URL"/blob/main/}
      path=${target%%#*}
      anchor=
      [ "$path" = "$target" ] || anchor=${target#*#}
      if ! git cat-file -e "$commit:$path" 2>/dev/null; then
        err "README.md links to $path, which is not in $ref"
      elif [ -n "$anchor" ] && ! slugs "$path" | grep -qxF "$anchor"; then
        err "README.md links to $path#$anchor, but no heading in $path makes that anchor"
      fi ;;
    https://*) ;;
    *) err "README.md link is not absolute: $link" ;;
  esac
done < <(perl -ne 'print "$1\n" while /\]\(\s*([^)\s]+)/g; print "$1\n" if /^\s*\[[^\]]+\]:\s*(\S+)/' "$build/README.md")

# Guard: plugin.json's version matches the tag.
version=$(sed -nE 's/^[[:space:]]*"version":[[:space:]]*"([^"]+)".*/\1/p' "$build/.claude-plugin/plugin.json" | head -n 1)
if [[ $ref =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] && git rev-parse -q --verify "refs/tags/$ref" >/dev/null; then
  [ "$ref" = "v$version" ] || err "plugin.json says $version, but the tag is $ref"
elif [ -z "$mode" ]; then
  err "a real sync needs a release tag (v$version), not $ref"
else
  echo "Note: $ref is not a release tag, so the version check is skipped (plugin.json says $version)."
fi

# Guard: directory-release holds only commits this script made.
parent=
if git ls-remote --exit-code --heads origin "$BRANCH" >/dev/null 2>&1; then
  git fetch -q origin "+refs/heads/$BRANCH:refs/remotes/origin/$BRANCH"
  parent=$(git rev-parse "refs/remotes/origin/$BRANCH")
  stray=$(git log --format='%h %s' "$parent" | grep -vE '^[0-9a-f]+ Sync from v[0-9]+\.[0-9]+\.[0-9]+$' || true)
  [ -z "$stray" ] || err "$BRANCH has commits this script didn't make; reconcile them first:
$stray"
fi

echo "Top level:"
(cd "$build" && find . -mindepth 1 -maxdepth 2 | sed 's|^\./|  |' | sort)

if [ "$fail" -ne 0 ]; then echo "Guards failed; nothing committed." >&2; exit 1; fi
if [ -n "$mode" ]; then echo "Dry run: every guard passed; nothing committed."; exit 0; fi

gitdir=$(git rev-parse --absolute-git-dir)
tree=$(cd "$build" && GIT_DIR="$gitdir" GIT_WORK_TREE="$build" GIT_INDEX_FILE="$build.index" \
  sh -c 'git add -A -f . && git write-tree')
if [ -n "$parent" ] && [ "$(git rev-parse "$parent^{tree}")" = "$tree" ]; then
  echo "$BRANCH already matches $ref; nothing to do."
  exit 0
fi
new=$(git commit-tree "$tree" ${parent:+-p "$parent"} -m "Sync from $ref")
git push origin "$new:refs/heads/$BRANCH"
echo "Pushed $BRANCH at $new (Sync from $ref)."
