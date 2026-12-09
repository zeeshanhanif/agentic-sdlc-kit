# Strategy Guide (per-screen resolution and the three strategies)

The adapter's core. Strategy is resolved **per screen**, always in this order,
and every strategy converges on the same finish: conformance verified, states
covered, manifest entry written.

## Resolution order (per SCR ID)

1. **Manifest first.** If the screen already has a manifest entry (an anchor
   pass or an earlier feature designed it), reuse it — screens are shared
   across features, and the manifest is the single registry. In per-feature
   mode, re-check its **contract bindings** for *this* feature (the screen may
   now also display a new endpoint's data) and update the entry if bindings
   grew. Re-design an existing entry only when the user says so or
   re-verification flagged it.
2. **Source lookup.** Query connected design tools for the screen. **First
   stop: `design_provenance.source` in design.md §9** (populated when
   ux-foundations built the system from a tool): it names the tool
   and file/project where designs live, so look there before generic
   discovery. Then match by SCR-ID naming convention in the tool (recommend
   designers name frames with SCR IDs; record the mapping on first
   registration so later lookups are exact) or by prior partial
   registrations. Note the converse: modes 1–3 projects can still have
   screens in a tool (a designer started a file after ux-foundations), so
   a null `design_provenance.source` never skips this lookup when tools are
   connected. Found → **Strategy A**.
3. **Fallback per the routing policy.** Not found → the project's recorded
   policy: **Strategy C (code-native, the default)** or **Strategy B
   (generate)**. The policy is asked once on the first run that needs it —
   "when a screen isn't in your design source: spec it for code (default) or
   generate it?" — written into the manifest header, applied thereafter,
   overridable per screen on request. **The policy covers standard screens.**
   A signature screen without an approval goes through the signature pass
   (below) instead.

Why code-native is the default fallback for the long tail (standard
screens): generation is the flakiest path (preview-grade tooling,
conformance-checking overhead), and screens nobody
hand-designed are usually the long tail — forms, settings, empty states —
which design.md + the component layer renders well straight from code. Users
whose design file must remain the complete source of truth flip the policy to
generate.

## Strategy A — Register an existing design

The screen exists in a connected design tool. The skill does not design; it **fetches,
checks, fills, and registers**:

1. Fetch the screen's design data via the tool (see design-tool-integrations.md).
2. **Conformance check** against design.md/tokens.json: colors, type,
   spacing, components. Off-system elements → conform-or-escalate (below).
3. **Contract check** (per-feature mode): the screen presents what the bound
   endpoints return; UC alternate/exception flows have UI states (an error
   response the screen can't display is a gap).
4. **Fill missing states**: designers rarely draw empty/loading/error — spec
   the missing states code-natively (composition from design.md's state
   conventions) rather than demanding tool round-trips; record them as
   code-native *state supplements* on the same entry.
5. Write the manifest entry: `strategy: registered`, source locator, states,
   bindings, conformance result.

## Strategy B — Generate via a design tool

A generation-capable design tool produces the screen from the system:

1. Compose the generation input from authority: the relevant design.md
   sections (Visual Language, tokens, components, layout rules), the screen's
   inventory entry (purpose, tier, states), and — per-feature mode — the
   contract shapes it displays. Prefer generating against the project's system
   loaded in the tool; before generating, compare `policy.system_push` with
   design.md's "Last updated" date and push first only if the tool's copy is
   stale (the push rules live in ux-foundations' design-tool-integrations.md).
2. Generate; then run the **same conformance check as Strategy A** — generated
   output gets zero trust advantage; a generated off-system color is corrected
   or escalated exactly like a fetched one. This is what stops generation from
   quietly forking the system.
3. Iterate within reason (bounded attempts); persistent non-conformance →
   fall back to Strategy C for that screen and note it.
4. Register: `strategy: generated`, tool + artifact locator, states,
   bindings, conformance.

## Strategy C — Code-native spec

No tool involvement; the screen is specified precisely enough to build:

1. Write the structural spec in the feature's ui-design.md: layout (from
   design.md's grid/layout rules), composition (which components, arranged
   how), content/data mapping (which contract fields appear where), all
   states (default/empty/loading/error per the system's state conventions),
   responsive behavior (the surface's breakpoints), accessibility notes where
   the screen has specifics beyond the system rules.
2. Register: `strategy: code-native`, source = the spec's path+section,
   states, bindings.
3. Realization happens during feature implementation, with a **screenshot
   loop** at build time: render, screenshot, compare against the reference
   snapshot (if any), the spec and design.md, iterate — the code-native analog
   of design review. Mandatory for signature screens, recommended for the
   rest.

## The signature pass (signature screens, before the loop)

Signature screens (the inventory's Tier) get a human visual review before
features build on them. The pass runs in anchor mode, right after
ux-foundations. If it never ran, per-feature mode runs it for the screens it
meets — which is a pause for the user's review.

1. **Ask once:** "Review the signature screens now, or defer the reviews and
   run unattended?" Record the answer as `policy.visual_review_mode`. Under
   `defer`, record each unapproved signature screen `visual_review: deferred`
   and move on — never pause for it.
2. **Registered screens** (found in the user's tool): confirm all signature
   matches in one batch. That confirmation is the approval (`by: "source"`).
   Screens generated earlier are `generated`, not registered — they still need
   a review.
3. **Everything else — choose the strategy per screen and announce it:**
   generate when a generation-capable tool is connected, otherwise code-native
   with a rendered review. The user may override. If they expect generation and
   no tool is connected, say so — never downgrade silently.
4. **Rendering before the loop:** no app exists yet, so render a code-native
   signature screen as a standalone HTML mock built on design.md's CSS token
   block, with representative placeholder content (labelled as such). The mock
   is what the user reviews.
5. **One design by default.** Offer 2–3 options only when the user asks or the
   review comes back `changes-requested`. Options vary layout and hierarchy
   only — structure, what leads, grouping, where the primary action sits —
   inside design.md. An option that changes colours, type, or signature
   elements changes the direction: file an escalation toward ux-foundations'
   amendment path instead.
6. **A screen already drawn on a direction board** starts from the chosen
   board (registered if it lives in a tool). The direction step judged the
   visual language, not this screen's layout — it still gets its own review.
7. **Self-check before showing:** a layout that only reflects the tool's or
   your own default is revised before it goes to review.
8. **Record the review** in the manifest (`visual_review`), and on approval
   save the snapshot to `docs/design-snapshots/` and set `reference` — a PNG,
   or the standalone mock itself. When no snapshot can be made (a tool that
   can't capture, no rendering capability), set `reference: null` with the
   reason in `visual_review.note`; never claim a snapshot nobody saw.

## Conform-or-escalate (the authority rule, all strategies)

design.md + tokens.json are the authority. When a screen contains an
off-system element:

- **Correctable** (a raw hex that should be a token, a near-miss spacing) →
  correct it to the system; note the correction in the entry.
- **Genuine gap** (the screen legitimately needs a component/pattern/token
  the system lacks — e.g., the first data-dense table when the system never
  defined one) → **escalate**: file a proposed design-system amendment toward
  ux-foundations (what's needed, which screens need it, cited by SCR ID),
  record `escalation` on the manifest entry, and either wait or proceed with
  an explicitly-noted provisional treatment (user's call). The system absorbs
  the pattern once, properly — instead of screens accreting private forks.

The judgment line mirrors detailed-design's schema rule: composing existing
components in a new arrangement — yours. A new *kind* of thing the system's
vocabulary lacks — escalate.

## Anchor mode specifics

Anchor screens pick the **hardest compositions**, not the easiest — a dense
data screen, a primary-flow screen — because the mode's purpose is
falsification: does the system compose into real screens? The anchor set also
includes **every signature screen without an approval** (the signature pass,
above). Composition anchors may be skipped when the provenance says so (tool-
sourced, framework-constrained); the signature pass may not — it depends only
on whether unapproved signature screens exist. No contracts exist yet, so
bindings are empty and content uses representative placeholder shapes.
The deliverable's core is the **verdict**, which answers two questions:
does the system compose — cleanly / with these amendments (filed) / doesn't
compose (back to ux-foundations before features proceed) — and does it meet
design.md's Visual Language and differentiation statement? The second needs
the user's recorded sign-off; a "no" is filed toward ux-foundations'
amendment path exactly like a composition failure. Anchor entries carry `feature: anchor` and are first-class
manifest citizens — later features will find and reuse them via the Phase 2
manifest lookup.
