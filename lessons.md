# Lessons

General design principles that apply across projects — one bullet per entry, at most 100 entries (`hwkit lessons check lessons.md`).
When reaching the limit, merge, generalize, or move older entries to `lessons-archive.md` rather than deleting them outright.
Do not record tool workarounds here (fix the tool instead) or project-specific decisions (put those in the project's `DESIGN.md` or `AGENTS.md`).

## Verification

- State results only at the level supported by evidence: a slice check proves "slice verified" and DRC proves "DRC clean", but only testing the physical part proves it works.
- Never blame a user action for a defect until file contents or measurements confirm it.
- Check settings in the generated output (G-code header, Gerbers, order CSVs), not just the input — CLI and GUI tools can apply settings differently.
- A tool that exits silently on bad input has not verified anything. Test with a known-bad input to confirm it actually fails.

## Electronics

- Cross-check polarized parts and pinouts (diodes, electrolytics, transistors, connectors) against the datasheet, symbol, and footprint.
- Order by distributor part number, not MPN. A single MPN often has multiple packaging variants (cut tape vs. reel), and distributor upload tools pick arbitrarily.

## Mechanics and printing

- Size printed fit clearances to at least 2 × layer height, since printed surfaces quantize to layer boundaries by up to half a layer on each side.
- Clearance creates play. If a joint must sit tight, use preload (a flexing wedge face or spring) rather than shrinking the clearance.
- Print narrow first-layer features slowly; fast moves pull thin lines off the build plate.
- Before changing design or slicer settings after a print defect, rule out the basics: clean build plate, dry filament, and correct plate type. Localized defects on the plate usually mean contamination.
- Align mating and stop surfaces of printed parts to layer boundaries.
- Test-print critical mechanical features (snap hooks, press fits) before printing the full part.
- Keep printed features and the gaps between them at least 2 × nozzle diameter wide.
- Verify every coordinate-frame transform against a physical landmark (such as a connector side) to catch mirrored frames.

## Files

- Never silently overwrite a file that a human may have edited after generation; detect edits with hashes.
