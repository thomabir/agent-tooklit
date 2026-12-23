---
name: enclosure-design
description: Design a 3D-printed CadQuery enclosure for a KiCad PCB (snap fits, connector cut-outs, standoffs, inlaid labels) and verify fit against the KiCad STEP export. Use when designing a case for a PCB.
---

# Enclosure design

Uses `hwkit` from `~/code/agent-toolkit` (`github.com/thomabir/agent-tooklit`).

## Inputs
- Export the PCB as STEP and GLB using `kicad-cli` (path in `lab/profile.toml`):
  `kicad-cli pcb export step|glb --subst-models --force -o <file> <board>.kicad_pcb`
- Measure component positions and heights directly from the STEP geometry (bounding boxes, cylinder axes) rather than relying only on the README.

## Coordinate frame
- The case frame rotates the KiCad STEP frame 180° around Z: +X right from the front, +Y toward the rear, +Z up from the PCB top. Note that KiCad's top view is mirrored relative to this frame.
- Use `hwkit.fit.kicad_rotated_frame(pcb_w, pcb_t)`.

## Design guidelines
- Split the case along a connector axis so connector cut-outs split cleanly between base and lid and the PCB drops in vertically.
- Use a lap joint (lid skirt outside, base lip inside) with 0.15 mm lateral clearance.
- Support the PCB on base standoffs with locating pins, clamped from above by lid hold-down posts.
- Put cantilever snap hooks on the lid engaging windows in the base, keeping bending strain ≤ ~1.3% (`1.5 * t * y / L²`). Remember vertical arms print with layers running across the bend.
- For a rattle-free case, use preloaded 45° hooks: place the window top below the contact line so seated arms stay deflected inward (~0.5 mm at the seam, ≥ 0.2 mm on the PCB). The 45° face pulls the lid down onto the PCB while still allowing release with a firm pull.
- End lid hold-down posts on the first layer boundary at or below the PCB top so the lid clamps the board against the standoffs.
- For 90° hooks (released through the windows only), allow vertical latch clearance ≥ 2 × layer height (note: this clearance introduces lid/PCB play).
- Align latch and lid-stop surfaces to layer boundaries measured from each part's print-bed face.
- Add backing collars behind panel connectors to absorb insertion force.
- Place inlaid labels on the face that prints on the build plate (see `bambu-print-prep`).
- Test-print a single snap hook and its window before printing the full enclosure.

## Verification
- Run `hwkit.fit.report(base, lid, pcb, flexing=hook_arms, latches=hooks_90deg, latch_margin=2 * layer_height)` and confirm no unexpected interferences.
- For preloaded hooks, seat the lid on the PCB and run `hwkit.fit.report(base, lid, pcb, flexing=hook_arms, preloaded=hook_arms)`. Assert the preload range in the generator script and raise `ValueError` if out of bounds.
- Generate exploded assembly renders (see `exploded-render`) and prepare the print project (see `bambu-print-prep`).
