---
name: bambu-print-prep
description: Build and verify Bambu Studio 3MF print projects from CadQuery parts, including inlaid multi-material labels. Use for 3D-print preparation, slicer settings, Bambu 3MF export, or diagnosing label/gap issues after slicing.
---

# Bambu print preparation

Uses `hwkit` from `~/code/agent-toolkit` (`github.com/thomabir/agent-tooklit`) and local printer defaults from `lab/profile.toml` (`hwkit lab show`).

## Project setup
- Add the package at a pinned tag: `uv add "hwkit @ git+https://github.com/thomabir/agent-tooklit@<tag>"`.
- Generate and commit the project settings template:
  ```sh
  hwkit bambu flatten --out build/bambu-profiles
  hwkit bambu template --profiles build/bambu-profiles --out <project>/bambu-project-settings.json
  ```
  Regenerate it after updating Bambu Studio or changing `lab/profile.toml`.

## Writing the generator script
- Orient all parts for printing, with inlaid labels face-down on the build plate, and place all parts on one plate.
- Build and validate labels with `hwkit.labels` (`InlayRules(nozzle_d)`, `text`, `polarity_symbol`, `check_label`). Stop if `check_label` raises `ValueError`.
- Assign the body to filament 1, labels to filament 2, and pass `settings=hwkit.bambu.INLAY_OBJECT_SETTINGS`.
- Print labels before the body on inlay layers using `label_first_plate_settings(depth, template, 2, 1)`.
- Slow down speed and acceleration on label layers using `settings, layer_range, layer_gcode = slow_label_layers(depth, template)`. Pass `settings` and `layer_gcode=layer_gcode` to `write_project()`, and add `"layer_ranges": [layer_range]` to each object.
- Narrow label strokes (< 2 × nozzle diameter under Arachne) print as single extrusions and only adhere reliably on a clean plate at low speed.
- Write all outputs via `hwkit.bambu.project.write_project()` wrapped in `hwkit.outputs.OutputGuard.write_all()`.

## Before printing (remind the user)
- Wash the build plate with warm water and dish soap, dry it, and avoid touching the print area — finger oils cause localized adhesion failures on narrow lines.
- If a print fails, check plate cleanliness before tweaking design or slicer settings.

## Verification
```sh
hwkit bambu verify <project.3mf> --labels <labels.stl> --body <body.stl> --out build/verify
```

Report the measured values. `slice verified: all criteria met` confirms the sliced G-code (including max feed rate and `M201` acceleration on label layers), not a physical print. If the 3MF project format changes, ask the user to verify key settings in the Bambu Studio GUI (which only overrides system presets for keys listed in `different_settings_to_system`).

## Avoid
- Passing preset flags during verification (they override the project's own settings).
- Hand-editing `bambu-project-settings.json`.
- Overwriting files that `OutputGuard` flags as modified without asking the user.
