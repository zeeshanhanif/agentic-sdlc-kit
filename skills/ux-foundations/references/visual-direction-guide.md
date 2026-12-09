# Visual-Direction Guide (Choose by Looking)

Read in Mode 1 (research), and in Modes 2–3 when the source defines values but
not a visual language (a brand book with colours only — run §6 alone). Skip it
in Mode 4 when the tool supplies a complete system.

**The failure mode this guide prevents: the generic AI-default look** (often
called "AI slop") — output that is competent but interchangeable, because every
decision nobody made was filled with the agent's most common pattern. The
defence is not a list of banned styles: such lists date, and the next default
takes the banned one's place. The defence is to make every choice traceable to
this project's inputs, and to let the user choose by looking.

## 1. Collect the taste inputs

Ask once, batched into the Phase 2 round; "none" is an acceptable answer to
each:

- **References** — 3–5 products, sites, or objects the user admires, from any
  domain, not only competitors. Save images under `docs/design-refs/`; links
  stay links.
- **Anti-references** — what the product must not look like. These become
  design.md's "Does not look like" list.
- **Competitors to stand apart from** — research them to learn the category's
  conventions *and* to differentiate from them.
- **Differentiation statement** — one line: the one thing a user should
  remember about how this product looks and feels. If the user can't say it,
  propose one from the SRS vision and confirm it.

## 2. Diverge before converging

Produce **three directions** — a fourth only if the user asks. They must be
genuinely different, not shades of one look.

Directions differ along these dimensions. Name the dimensions; take the
positions from this project, never from habit:

- palette stance (one dominant colour with sharp accents, or restrained)
- type character
- density
- composition (symmetric or asymmetric, grid behaviour)
- shape language
- imagery and illustration
- motion

Each direction's position on each dimension comes from the taste inputs and
the SRS — the audience, the domain, the differentiation statement. Write each
direction as:

- **Name** — describes this direction, not a generic style label.
- **Why it fits** — how it serves the differentiation statement, and which
  input drove each choice below.
- **Type pairing** — with the reason for each face.
- **Palette stance**, **signature element**, **composition stance**,
  **motion stance**.
- **Main trade-off** — stated honestly for every direction, not only your
  favourite.

**Divergence check.** Two directions that share a type pairing *and* a palette
stance are one look in two variants — replace one.

**Accessibility first.** Every direction meets the SRS accessibility bar before
it is shown. Fix contrast and target sizes inside the direction, never in the
user's pick afterwards.

**Self-check before showing.** For each choice in each direction, ask: does
this exist only because it is what I would produce by default? Tie it to an
input, or change it.

## 3. Render, then choose

Show each direction on **1–2 screens from the inventory** — prefer one
signature screen and one dense screen, so the user sees both the first
impression and everyday use.

- **With a connected design tool that can generate:** generate the boards
  there (see `design-tool-integrations.md`). If the user then has the tool
  build a design system from the chosen direction, ingest it through Mode 4.
  The project is then recorded as `mode: tool` with `direction_review: visual`
  — research carried out in a tool, not a change of plan.
- **Otherwise:** write one self-contained HTML file per direction under
  `docs/design-directions/` and ask the user to open them. Never put boards in
  `docs/design-refs/` — that folder is where Mode 2 looks for reference images,
  and a rejected board must never be picked up as one.

**Every board shows** (contents, not layout — present each board in its own
direction's visual language):

- the palette as swatches, with contrast values for the pairings that matter;
- a type specimen;
- the signature element;
- the 1–2 screens rendered in the direction;
- the trade-off, stated on the board.

Label placeholder content as placeholder. Never invent stats, testimonials, or
copy that could pass as real — it leaks into the product.

The user picks one, or blends ("direction 2 with direction 3's type"). Record
`direction_review: visual`. Choosing from text alone is allowed only when the
user explicitly declines to look — record `text-only`.

## 4. Neutral is a choice, not a fallback

A neutral, systematic direction is legitimate — an internal admin tool often
wants exactly that. For internal-tool surfaces, offer it up front as the quick
option. Apply it only when the user explicitly chooses it, and record
`direction_review: neutral-chosen`. Never fall back to it silently.

## 5. Boards are evidence, not authority

- Boards are never registered in the design manifest, and values are never
  read from them. tokens.json and design.md stay the only source of design
  values.
- List the chosen board, and any board a blend drew from, in
  `design_provenance.references` alongside the user's references.
- Rejected boards are scratch: nothing points at them, nothing checks them.
  Tell the user in the delivery summary that they may delete them once
  ui-design's signature pass has approved the visual bar — until then they are
  a free fallback if the direction fails on real screens.
- In design.md's prose provenance, record one line per direction shown: name,
  stance, trade-off, and why it was or wasn't chosen.

## 6. Codify the visual language

On confirmation, write design.md §1 Visual Language (see design-md-guide.md):
the personality and differentiation statement, signature elements,
composition rules, imagery, motion intent, and "Does not look like" from the
user's anti-references (if there are none, say so). Derive two to four taste
rules for §7. Then tokenize as usual — values go to tokens.json and §2, never
to §1.

In Modes 2–3, run only this step: fill §1 from what the source shows, and list
what it leaves undefined in Known Gaps. The user's source set the direction —
record `direction_review: from-source`.
