---
name: kicad-project
description: KiCad PCB project workflow (template, checks, outputs, README, parts, prices, PartsBox, release). Use for any KiCad schematic or PCB work, updating outputs or README, or preparing a board for manufacturing.
---

# KiCad project

Uses `hwkit` from `~/code/agent-toolkit` and the project template in `~/code/kicad-project-template` (`https://github.com/thomabir/kicad-project-template`). Field names, author, company, signature, and project ID pattern come from `lab/profile.toml` (`[kicad]`).

## Principles
- Run deterministic steps via `make` (`make help`) instead of doing them manually.
- Keep each decision in a single source of truth (schematic, board, script, or README) with no side files.
- Always ask the user for the project ID, revision (`rev`), date, and power budget.
- If a tool misbehaves, fix `hwkit` or add a helper rather than recording a workaround.

## Project layout
- `pcb/kicad/`: KiCad source files.
- `pcb/docs/`, `pcb/manufacturing/`, `pcb/bom/`: generated outputs (committed).
- `pcb/build/`: scratch directory (safe to delete).
- `pcb/manifest.json`: source hashes used by `make check` to detect stale outputs.

## Starting a new project
1. Copy the template and ask the user for the project ID and title.
2. Run `make init ID=PRJ-0123 TITLE='Name'`. Filenames use the title only; title blocks and the README heading use `<ID> <Title>`, with `rev` 0.1, today's date, and the lab company.
3. Run `make rules` to list available fab rules, ask the user which process to use, and copy it with `make rules PROCESS=<name>`.

## Parts and BOM
- Every BOM symbol needs: `Manufacturer`, `MPN`, `Datasheet`, `DigiKey`, `DigiKey PN`, `Mouser`, and `Mouser PN`. Optional fields: `Notes` (shown in the README BOM) and `Order Qty`. Mark non-physical symbols as "Exclude from BOM".
- To add a symbol, footprint, and 3D model, find the LCSC part number matching the MPN and run `make part LCSC=C123456`. This imports into the project `parts` library, embeds the STEP model in the footprint, and sets `LCSC Part`. Verify the LCSC part matches the MPN.
- Fill distributor fields with `make parts-fill` (dry run) and `make parts-fill WRITE=1`. Any `ISSUE` line (no exact match, multiple products, reel-only) requires picking the right part and writing the field.
- Update the local price cache (`pcb/bom/prices.csv`, untracked) with `make prices` whenever parts change and before releasing.
- Order files use distributor part numbers only. DigiKey upload is tested; Mouser upload is not yet tested — verify the column mapping on first use and update this skill.
- `Order Qty` (non-negative integer): `0` means in stock (do not order); `N` orders `max(N, qty × boards)`.

## Checking PartsBox stock
Run `make stock` to check on-hand stock per BOM line and list same-size/same-value candidates for missing parts:
- Substitute a stock part if its specs are equal or better for the circuit (value, package, voltage, dielectric, tolerance, tempco, power), or if a lower rating is still sufficient.
- Do not substitute a significantly more expensive class (for example, thin-film for thick-film).
- When substituting, update the symbol fields to the stock part and set `Order Qty` to `0`.
- For new jellybean parts, set `Order Qty` to a few USD worth.
- Report any `NOTE` lines about low stock to the user.
- `make stock` also writes `pcb/bom/stock.csv` and `pcb/bom/order-digikey-against-stock.csv` (order quantities minus on-hand stock, omitting covered lines). Both are untracked; while `stock.csv` exists, `make pcb` keeps regenerating the shortfall order file.
- Once order files are finalized, ask the user before running `make partsbox` (it writes to PartsBox).

## Design recommendations
Optional guidelines — follow unless the user prefers otherwise:
- Pour ground planes on ground nets and connect ground pads to them.
- Place `MountingHole` footprints near the corners on an integer mm grid relative to the board outline corner.
- Round board corners with arcs or a rounded rectangle on `Edge.Cuts`.
- Add `${TITLE} v${REVISION} ${ISSUE_DATE}` and the lab signature on silkscreen if space allows.

## Checks and outputs
- `make pcb` generates PDFs, renders, Gerbers, pick-and-place, BOM, iBOM, order files, and README blocks (plus STEP/GLB if the project has an enclosure), skipping KiCad exports when sources are unchanged.
- `make check` validates title blocks, outline, filled zones, custom rules loading, BOM fields, ERC, DRC, and up-to-date outputs/README (plus `case-fit` and `case-slice` if present). Exit 0 means clean.
- Set the default board count via `boards = n` under `[tool.hwkit]` in `pyproject.toml`, or override with `BOARDS=n`. Changing it re-runs affected targets.
- Refill zones in KiCad (`B`) and save before running `make check`.
- Commit generated outputs and the README together with the KiCad sources.

## README
- Keep every template section; fill it with content, `TODO`, or `N/A: <reason>`. HTML comments hold section guidance.
- Never hand-edit generated blocks (`titleblock`, `bom`); update them with `make readme`.
- Ask the user for the power budget and design rationale — propose drafts, do not invent numbers.

## Release
1. Confirm `make release` passes cleanly and all changes are committed.
2. Ask the user to verify the revision and date in the title blocks.
3. Ask before pushing and tagging: tag `pcb-v<rev>-<date>` and run `gh release create pcb-v<rev>-<date> --title "<title> PCB v<rev> (<date>)"` attaching the Gerber zip, position file, PDFs, and BOM files.
