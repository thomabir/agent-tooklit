---
name: retro
description: End-of-project review to capture findings into the toolkit (code, skills, lessons) and project docs. Use when the user asks for a retro or after finishing a hardware project or feature.
---

# Retro

Toolkit location: `~/code/agent-toolkit` (follow the contribution rules in its `AGENTS.md`).

1. Review the session, `git log`, and project diff since the last retro.
2. Collect candidate improvements in priority order:
   - A repeated manual step or tool bug → fix or add a helper/check in `hwkit`.
   - A workflow or process tweak → update `skills/*/SKILL.md`.
   - A general design principle for future projects → add one bullet to `lessons.md`.
   - A project-specific design decision → propose an addition to the project's `DESIGN.md`.
   - A project-specific agent fact → update the project's `AGENTS.md`.
   - An equipment or default change → update `lab/profile.toml`.
3. Keep only candidates backed by concrete evidence from the session (command output, measurement, or user feedback).
4. Write lessons as general principles, not incident reports (e.g., "Check polarized parts against datasheet, symbol, and footprint" rather than "PRJ-0042 had a reversed diode").
5. Present a short summary to the user and apply only approved items.
6. Run `hwkit lessons check lessons.md`. If over 100 entries, merge or move older entries into a dated section of `lessons-archive.md` before adding new ones.
7. In the toolkit repo, run the tests, then ask before committing, tagging a new version, and pushing with tags.
8. Update the pinned `hwkit` tag in the project if it relies on the new code.
