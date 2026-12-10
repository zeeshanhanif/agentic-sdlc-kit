# Execution Guide (the task loop)

Mechanics for Phase 3 — one task at a time, in tasks.md order, each executed
the same way. The loop's invariant: **after every task, the repo is in a
state a fresh session can pick up cold** — checkboxes current, work
committed, nothing important only in memory.

## Per-task cycle

1. **Read the task**: its done-when, the design sections it points at
   (technical-design §N / ui-design section), and the FR/UC it serves. If the
   task references a design section that doesn't answer what implementation
   needs, that's a divergence (see failure-and-escalation.md), not a license
   to invent.
2. **Survey the touchpoint**: the files this task changes, the conventions in
   force there (technical-design §2 recorded them; the code confirms them),
   the stubs to replace (skeleton stubs carry comments naming their
   replacing feature).
3. **Implement** the smallest change that satisfies the design. Follow the
   established envelope/error/naming conventions exactly — a second
   convention is a defect even if internally clean.
4. **Satisfy the done-when in its stated kind.** tasks.md writes each
   done-when as the right kind for the task's nature; execute the
   classification, don't improvise it:
   - **Behavioral tasks** (logic, decisions, transformations, contract
     semantics, validation) — the done-when names test artifacts: author them
     with the task, in the inherited frameworks (from the harness — never
     introduce a different runner), tracing to the acceptance criteria (name
     the AC/FR in the test description where natural). They are the done-when
     made runnable and rerunnable.
   - **Structural/realization tasks** (schema objects, wiring, realizing a
     screen spec, config) — the done-when is a demonstration: it applied
     cleanly, it builds, it renders and conforms. Zero new test files is
     legitimate here; the behavior gets covered by the tasks that build logic
     on the structure. Never manufacture ceremony tests — and never skip the
     demonstration either. Verification is universal; test artifacts are not.
5. **Run the done-when** — actually run it: the test command from
   scaffold-notes/agent-instructions, the migration against the local store,
   the rendered screen against its spec. **Start from a known state**: don't
   trust something already listening on the expected port — a leftover
   process from an earlier session serves *old code*, and a test that passes
   against it is a false green on work this run never did. Verify the running
   process is this run's, or restart it (bring the local stack up per
   scaffold-notes' commands). Green → proceed; red → the fix-loop.
   **Verification timing is three-tier**: a task's own done-when is all that
   runs per task (task-scoped, fast — never the E2E suite, which mid-feature
   has no complete path to traverse); the feature's E2E extension runs at its
   own pre-minted task, ordered after wiring/UI so the path it tests exists;
   the **full suites** — whole-repo tests, complete E2E including prior
   features' flows — run once, at the final verification task's gate.
6. **Task hygiene, then commit**: boundary/lint rules pass; no debug
   leftovers; tasks.md box checked; commit
   `FEAT-NNN T<k>: <imperative summary>`. One task, one commit — don't batch.

## Tasks that introduce a configuration variable

A task needing a new environment variable (a service URL, a third-party
setting, a tunable) handles it **in the same task**, three steps:

1. **Add it to the owning unit's config template** — name plus placeholder,
   never a working value; mark it under the secrets grouping if disclosure
   would cause harm, and note its scope if it isn't universal (`# prod only`).
   The templates are the project's variable inventory; an unrecorded variable
   effectively doesn't exist.
2. **Set it in the local config** so the task's own done-when can actually
   run — real local value, gitignored file, never the template.
3. **Flag it in the delivery summary as a deployment-affecting change** —
   "FEAT-007 adds `REDIS_URL`; deployed environments need it before the next
   deploy." A variable not captured at birth becomes a service that dies on
   boot after a perfectly green pipeline.

## UI tasks specifically

- Screens come from the manifest entry: **registered/generated** → realize
  from the source locator, conformance rules still binding (the tool design
  is the layout authority; the design system is the values authority);
  **code-native** → build from the spec section.
- Then the **screenshot loop**, for every strategy: render, screenshot,
  compare, fix, re-render — bounded by the same attempt rule as everything
  else. **Mandatory for signature screens**, recommended for standard ones.
  - Compare against the entry's `reference` snapshot (layout) and design.md
    (values) — files on disk, never a fetch from a design tool. An entry with
    `visual_review: deferred` or no snapshot compares against the spec and
    design.md.
  - **A match means the same structure and hierarchy**: layout regions and
    their arrangement, what leads, grouping, primary-action placement, the
    signature element present — and values that come from tokens. Text,
    real data and pixel-level difference don't count; chasing them burns the
    attempt budget. Compare at the snapshot's viewport; other breakpoints
    against the spec's responsive notes.
  - Render through the project's E2E framework when it has one (no new
    runner). The capture is a verification step: don't commit its script or
    images unless the project already keeps visual tests.
  - Nothing can render → record "visual comparison not performed" in the
    task's commit message and the delivery summary. Never claim a match
    nobody saw.
- **Build from the system's component layer, tokens never raw values.**
  The layer is design.md's components plus, when a framework is mandated,
  any component in its catalogue, themed through design.md's framework
  mapping table. design.md's Do/Don'ts are binding.
  - An outside component (a marketplace component, a copied block, another
    package) may **realize what the spec already describes** — never add a
    visual element the spec lacks. Restyle it fully to tokens within the
    task. For complex behaviour (dialogs, menus, date pickers) prefer an
    unstyled behaviour library, one the project already has first; a new
    dependency is recorded like any other deviation.
  - Record each outside component as a design-system candidate: a
    `Design-candidate: <component>, <where used>, restyled from <source>`
    line in the task's commit message, plus the delivery summary. A later
    ux-foundations amendment finds them with
    `git log --grep '^Design-candidate:'`.
  - This is the small-and-design-consistent path; it doesn't pause the
    loop. **Escalate only for a new design decision**: a value with no
    token, a colour role or pattern the system lacks, or a change to an
    approved signature screen's layout — never a hard-coded hex.
- State supplements in the manifest (empty/loading/error specs) are part of
  the screen — not optional polish.

## The E2E task (when pre-minted)

tasks.md carries it only when the feature touches an architecture-named
critical flow. Extend the existing suite in the E2E workspace — same
framework, same conventions as the skeleton seed — to cover the path this
feature completes. It runs against the real local stack; a red E2E is a real
integration failure (diagnose which side), never a reason to loosen the spec.

## The final verification task

Always last, always present — and **it executes under the same per-task
cycle and bounded fix-loop as every other task**: a failing criterion or a
red suite here triggers diagnose → fix → re-run, up to the attempt bound
(each fix committed against the responsible earlier work), and exhaustion
stops the feature short of developer-done with the honest blocked state.
Before spending attempts, classify the red: code wrong → fix it (the normal
case); the acceptance test misencodes a criterion → fix the test *toward the
design* (legitimate, doesn't burn the budget the same way — record it in the
commit); the criterion itself unsatisfiable as designed → **divergence, stop
immediately and escalate** — no attempts are owed to a broken design.

Author the acceptance-level tests here if the
per-task tests don't already cover every criterion in technical-design §6 —
each criterion demonstrably checked, cited by AC/FR ID. Then the full gate:
feature suite green, whole-repo suite green (this feature broke nothing),
boundaries clean, E2E (when owed) green, **the coverage gate green where the
project enforces one**, no WIP markers in tasks.md or code. **The
anti-fake-green rule extends to coverage**: the threshold, its scope, and
its exclusion/ignore lists are configuration this skill never edits to get
green. A red coverage gate has the same two honest paths as a red test:
write the missing tests (the normal case — coverage red means behavior went
unasserted), or, if the threshold itself is genuinely wrong for this
codebase, that's a configuration divergence → escalate toward the
architecture's coverage stance, never quietly lower the number. Only then is
the feature developer-done.

## Session discipline

- **One task per iteration** is the unit of progress; a session may run many
  iterations, but each completes (or cleanly blocks) its task before the next
  begins. Never two tasks half-done.
- **Resume protocol**: on entry, the first unchecked box is the position; if
  it carries a WIP note, that note is the starting context — verify the
  described state against the actual code (the note may predate a human's
  intervention), then continue inside the remaining attempt budget.
- **Process hygiene — stop what this run started.** Anything started to
  demonstrate a done-when (dev servers, workers, the local stack) is stopped
  when that demonstration completes, tracked by the handle it was started
  with. At session end — **including a blocked stop, where it matters most** —
  nothing this run started is still running. Something deliberately left up
  (a dev server shared across several tasks in one session) is named in the
  delivery summary with the command to stop it. **Never kill by port scan or
  name pattern**: that port may belong to the user's editor, another project,
  or a database they run natively — this skill stops only what it owns, and
  handles a stale foreign process by starting clean (above), never by killing
  it.
- tasks.md is updated **in place, boxes only** — never restructured. A task
  that proves wrong-sized or wrongly ordered means the design changed:
  escalate, don't edit the program mid-run.
