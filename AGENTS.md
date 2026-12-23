# AGENTS.md

Entry point for coding agents. `CLAUDE.md` delegates here.

## Using this toolkit in a hardware project
- Read the relevant skill in `skills/<name>/SKILL.md` before starting:
  - `kicad-project`: KiCad workflow (template, checks, outputs, README, parts, release).
  - `enclosure-design`: 3D-printed enclosure for a KiCad PCB.
  - `bambu-print-prep`: Bambu Studio 3MF print project, inlaid labels, and slice verification.
  - `exploded-render`: Blender exploded assembly views.
  - `partsbox`: PartsBox inventory checks, project BOMs, and API setup.
  - `retro`: Capture findings from a finished project into this toolkit.
- General design principles live in `lessons.md` (older/removed ones in `lessons-archive.md`).
- Local equipment and defaults live in `lab/profile.toml` (`hwkit lab show`).
- PCB fab process rules live in `src/hwkit/fab/*.kicad_dru`.
- CLI and Python library: `hwkit` (`hwkit -h`).

## Contributing to this toolkit
- Keep writing concise, clear, and human-readable.
- Put knowledge in code first (fix the tool, add a check or helper), then in skills, then in `lessons.md`.
- Only turn a rule into a code check if it is deterministic and always holds. Put optional recommendations in a skill instead.
- `lessons.md` holds general design principles — one bullet per entry, max 100 (`hwkit lessons check lessons.md`, enforced by tests). No tool workarounds or project-specific notes. Move removed entries to `lessons-archive.md`.
- Keep lab-specific paths and defaults in `lab/profile.toml`.
- CLI output format: a brief summary followed by `ISSUE:` and `NOTE:` lines only. Write detailed reports to files.
- Before committing, run `uvx ruff check`, `uvx ruff format`, and `uv run --group dev pytest`.
- For releases: bump the version in `pyproject.toml` and `src/hwkit/__init__.py`, tag `vX.Y.Z` with behaviour changes in the tag message, and push with tags. Projects pin a tag.
