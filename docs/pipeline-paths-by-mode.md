# Pipeline paths by UX source mode

`ux-foundations` always asks where the visual direction comes from. It offers
four **source modes**:

1. **Research** a new direction.
2. **Extract** from reference images in `docs/design-refs/`.
3. **Ingest** a design file or brand book.
4. **Connect** a design tool.

Your answer changes a handful of steps. The rest of the pipeline runs the
same way in every mode. This page shows which steps change, and where you are
asked to judge how things look.

**Legend:**
- **Gate**: you decide here; the pipeline waits for you.
- **New**: a step added in 2.1.0.
- **Unchanged**: runs as it did before 2.1.0.
- **Skipped**: doesn't run in this mode.

## The two visual gates

Taste is judged by you, twice, and both times before any feature is built.
Everything after the gates compares against what you approved, so the
per-feature loop doesn't stop for visual reviews in the normal case.

```mermaid
flowchart TD
    RE["requirements-engineering"] --> SA["software-architecture"]
    SA --> UX1["ux-foundations: direction"]
    UX1 --> G1{"Gate 1: choose the visual direction"}
    G1 --> UX2["ux-foundations: Visual Language, tokens, screen inventory with Tier"]
    UX2 --> AN["ui-design anchor mode: composition anchors, if recommended"]
    AN --> G2{"Gate 2: signature screens - review now or defer?"}
    G2 -->|review| SP["signature pass: approve each signature screen, snapshot saved"]
    G2 -->|defer| DF["reviews recorded as deferred"]
    SP --> PL["implementation-planning, project-scaffolding, initial-deployment"]
    DF --> PL
    PL --> LOOP["sdlc-orchestrator loop: detailed-design, ui-design, feature-implementation, acceptance-verification"]
    LOOP --> PV["pipeline-verify: any time"]
```

**Signature screens** are the few screens that carry the product's first
impression, typically one to three per surface. `ux-foundations` proposes a
**Tier** (signature or standard) for every screen in the inventory, and you
confirm it. Standard screens get no visual review; they follow the design
system.

## Path by mode

| Step | Mode 1: Research | Mode 2: Images | Mode 3: Design file | Mode 4: tool has all screens | Mode 4: tool has some screens | Mode 4: tool has the system only |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| requirements-engineering, software-architecture | Unchanged | Unchanged | Unchanged | Unchanged | Unchanged | Unchanged |
| ux-foundations: direction | **Gate, new.** Your taste inputs, then three different directions rendered as boards (HTML in `docs/design-directions/`, or in a connected tool); you choose. Neutral only if you pick it. | **Gate**, unchanged. Read from your images; played back for confirmation. | **Gate**, unchanged. Mapped from the file; played back for confirmation. | **Gate**, unchanged. Pulled from the tool; played back for confirmation. | Same as all screens. | Same as all screens. |
| ux-foundations: codify | **New.** Visual Language written from the chosen board. | **New.** Visual Language read from the images; gaps listed. | **New.** Visual Language from the file; gaps listed. | **New.** Visual Language written from the tool's design. | Same as all screens. | Same as all screens. |
| ux-foundations: screen inventory | **Gate, new.** Confirm each screen's Tier. | Same | Same | Same | Same | Same |
| ui-design anchor mode: composition anchors | Unchanged. Strongly suggested. | Unchanged. Suggested. | Unchanged. Suggested. | Unchanged. Usually skipped. | Unchanged. Usually skipped. | Unchanged. Usually skipped. |
| ui-design anchor mode: signature pass | **Gate, new.** One design per signature screen, as an HTML mock (or generated, if a tool is connected); you approve; snapshot saved. | Same as Mode 1. | Same as Mode 1. | **Gate, new, light.** Confirm the tool's signature screens in one batch; snapshots captured from the tool. | **Gate, new.** Batch-confirm the screens the tool has; review the missing ones, generated in the tool or as HTML mocks. | **Gate, new.** Screens generated in the tool (loading the system into it is offered first), or HTML mocks; you approve. |
| implementation-planning | Unchanged | Unchanged | Unchanged | Unchanged | Unchanged | Unchanged |
| project-scaffolding | **New** wiring: framework theme through design.md's mapping table; default palette (e.g. Tailwind) replaced by your tokens. | Same | Same | Same | Same | Same |
| initial-deployment | Unchanged | Unchanged | Unchanged | Unchanged | Unchanged | Unchanged |
| loop: detailed-design | Unchanged | Unchanged | Unchanged | Unchanged | Unchanged | Unchanged |
| loop: ui-design per feature | Standard screens as before; signature screens already approved. | Same | Same | Registers screens from the tool, as before. | Registers what exists; the rest by policy. | Generates or specs by policy, as before. |
| loop: feature-implementation | **New.** Screenshot loop against the approved snapshot (mandatory for signature screens). | Same | Same | Same | Same | Same |
| loop: acceptance-verification | **New.** Signature screens audited against their snapshot. | Same | Same | Same | Same | Same |
| sdlc-orchestrator | No visual-review pauses unless a review is still pending or changes were requested. | Same | Same | Same | Same | Same |
| pipeline-verify | **New** checks: tiers, reviews, snapshots, direction references, mapping table. | Same | Same | Same | Same | Same |

## Notes per mode

- **Mode 1, Research.** The only mode with a new direction gate: you look at
  rendered boards instead of reading adjectives. Rejected boards are scratch.
  Only the chosen board, and any boards a blend draws on, are recorded as
  references. Boards are evidence for the choice, never a design authority.
- **Modes 2 and 3, Images and Design file.** The direction comes from your
  source, so there are no boards. When the source defines values but no visual
  language (common for brand books), the gaps are listed for you to fill or
  accept.
- **Mode 4, tool has all screens.** The lightest path. Signature screens
  already exist, so the signature pass is a single batch confirmation. Where
  the tool can't capture a screen, you're asked for an exported image, or the
  snapshot is recorded as unavailable with the reason.
- **Mode 4, tool has some screens.** Existing screens are confirmed in a
  batch. Missing signature screens get a full review.
- **Mode 4, tool has the system only.** Before generating screens, the kit
  offers to load its design system into the tool, so generated screens start
  on-system. That load is only ever offered, never automatic, and it never
  writes into the tool your design came from.

## Running unattended

At the start of the signature pass, `ui-design` asks once: review the
signature screens now, or defer the reviews and run unattended. If you defer,
every signature screen is recorded as `deferred`, and nothing in the pipeline
waits for a visual review after the direction gate. Builds and audits compare
against the spec and design.md instead of a snapshot. When the plan completes,
the orchestrator's summary lists the deferred reviews, so they aren't
forgotten.

## Projects started before 2.1.0

Nothing changes until `ui-design` next writes the manifest. That write fills
in each screen's Tier and marks unreviewed signature screens `deferred` with
the note "designed before 2.1.0". `pipeline-verify` skips the new checks for
any document that predates 2.1.0 and reports them as skipped.
