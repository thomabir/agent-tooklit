# agent-toolkit

> [!WARNING]
> **Heavily vibecoded — use with care.**

Reusable hardware-project tooling and workflows for humans and coding agents.

| Path | Contents |
| :--- | :--- |
| `src/hwkit/` | Python library and `hwkit` CLI |
| `skills/` | Agent playbooks (`SKILL.md`) for common workflows |
| `install-skills.sh` | Symlinks `skills/` into local agent skill directories |
| `lessons.md` | General design principles (max 100 entries) |
| `lessons-archive.md` | Archived and removed lessons |
| `lab/profile.toml` | Local lab equipment paths and print/KiCad defaults |
| `src/hwkit/fab/` | PCB manufacturer design rules (`.kicad_dru`) |
| `AGENTS.md` | Entry point for coding agents (`CLAUDE.md` points here) |
| `tests/` | Unit and reference tests |

## Install

Link the skills for your coding agents (defaults to `~/.agents/skills`, `~/.claude/skills`, and `~/.gemini/antigravity/skills`, or pass custom directories):

```sh
./install-skills.sh
```

In a hardware project, you can also add a short `AGENTS.md` pointing to `~/code/agent-toolkit/AGENTS.md` so any agent can follow the workflows even without native skill discovery.

Install the Python package in a project (pin a tag):

```sh
uv add "hwkit @ git+https://github.com/thomabir/agent-tooklit@v0.8.0"
```

For KiCad projects, start from [`kicad-project-template`](https://github.com/thomabir/kicad-project-template) (`~/code/kicad-project-template`). Its `Makefile` wraps `hwkit` (`make help`).

## Example

Generate a plate with an inlaid label, package it as a Bambu Studio project, and verify the sliced G-code (full script: `examples/inlay_lid.py`):

```python
from hwkit import lab, labels
from hwkit.bambu import INLAY_OBJECT_SETTINGS
from hwkit.bambu.project import label_first_plate_settings, write_project
from hwkit.outputs import OutputGuard

LAB = lab.load()
RULES = labels.InlayRules(nozzle_d=LAB["printer"]["nozzle_d"])
plate = cq.Workplane().box(40, 30, 3).translate((0, 0, 1.5))
label = labels.text("OUT", 7.0, 0, 0, 3.0, RULES, LAB["tools"]["label_font"])
labels.check_label("OUT", label, RULES, (-18, 18, -13, 13))  # raises ValueError if unprintable
plate = plate.cut(label)
# Flip both to print orientation, then write the 3MF project:
write_project(
    path,
    [{"name": "lid", "parts": [("lid", plate_p, 1), ("labels", label_p, 2)], "settings": INLAY_OBJECT_SETTINGS, "center": (128, 128)}],
    label_first_plate_settings(RULES.depth, template, 2, 1),
    template,
)
```

```sh
uv run hwkit bambu flatten --out build/example/profiles
uv run hwkit bambu template --profiles build/example/profiles --out build/example/bambu-project-settings.json --work build/example/template
uv run python examples/inlay_lid.py
uv run hwkit bambu verify build/example/out/lid.3mf --labels build/example/out/labels.stl --body build/example/out/lid.stl --out build/example/verify
```

The final line should read `slice verified: all criteria met`, with a coverage plot saved to `build/example/verify/coverage.png`.

## Commands

```sh
hwkit lab show
hwkit kicad init|fab-rules|import-part|check|outputs|order-files|fill-distributors|prices ...
hwkit readme update|check README.md --project <project.kicad_pro> --prices <prices.csv> --boards <n>
hwkit partsbox stock|project <project.kicad_pro>   # --out <bom dir> writes stock.csv and order-digikey-against-stock.csv
hwkit lessons check lessons.md
hwkit bambu flatten --out build/bambu-profiles
hwkit bambu template --profiles build/bambu-profiles --out bambu-project-settings.json
hwkit bambu verify <project.3mf> --labels <labels.stl> --body <body.stl> --out build/verify
hwkit bambu slice|check-project|check-gcode ...
```

## Tests

```sh
uv run --group dev pytest                                # unit tests
sh tests/reference_check.sh <project folder>             # flatten, template, and verify a reference project
uv run python tests/reference_render.py <project folder> # render a reference project
```

Run the reference check after updating Bambu Studio; it passes when the generated template matches the reference and verification prints `slice verified: all criteria met`.
