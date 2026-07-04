---
tags: [standards, naming]
type: standard
status: living
---
# Naming Conventions

Consistency here keeps the vault navigable and the code collision-free.

## Mod identity
- Mod folder / id: `IanGavilan-Sprout` (replace `Author` with Ian's real author slug, no spaces, A-z only). This is the ModLoader convention.
- Internal codename: **Sprout**. Shipping/marketing name: TBD, tracked as a decision in [[DECISIONS]].
- Code prefix for globals, signals, custom nodes: `sprout_`.

## Vault files
- Foundational and standard docs: `Title_Case_With_Underscores.md` (matches existing files).
- Content specs: `Type - Name.md` inside the matching `02_Design/Content` area, e.g. `Weapon - Tandem Railgun.md`.
- Session logs: `YYYY-MM-DD_NN.md` (NN = session number that day) in `04_Production/Session_Log`.
- Decision records: `ADR-NNN - Short Title.md` if a decision needs its own file; otherwise a row in [[DECISIONS]].

## In-game content ids
- Item/weapon/enemy ids: `sprout_snake_case_id`. Never collide with vanilla ids.
- Assets: `sprout_<class>_<name>.png`, matching the id where possible.

## Tags (Obsidian)
Use a small controlled set so search stays useful: `vision`, `standards`, `design`, `system`, `content`, `production`, `pipeline`, `template`, `reference`, `friend-pack`, `meta`. Add a `status` in frontmatter (`draft`, `living`, `locked`, `done`, `cut`) rather than inventing new tags.

## Status vocabulary (frontmatter `status`)
- `draft` — being written, not trustworthy yet
- `living` — active and maintained
- `locked` — do not change without a logged decision (pillars, core scope)
- `done` — shipped/implemented and stable
- `cut` — moved to `99_Attic`
