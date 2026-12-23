---
name: partsbox
description: PartsBox inventory management (checking BOM stock, syncing project BOMs, and API/MCP setup). Use when comparing a BOM against lab stock or creating a PartsBox project for a PCB.
---

# PartsBox

Uses `hwkit` from `~/code/agent-toolkit`. See the `kicad-project` skill ("Checking PartsBox stock") for substitution rules.

## Project Makefile commands
- `make stock`: Checks PartsBox stock for every BOM line (exact MPN match, on-hand count, low-stock threshold) and suggests candidates for missing parts. Writes `stock.csv` and `order-digikey-against-stock.csv` to the BOM directory.
- `make partsbox`: Creates the PartsBox project (or replaces all entries if it already exists). Stock parts link by MPN; missing parts become named entries with manufacturer and value in the comments. Ask the user before running.

## Naming conventions
- Project name: `<project number> <title> v<rev>` (for example, `12.003 Demo Board v1.0` for folder `12.003 Demo Board`). The project number comes from the leading digits of the project folder name; title and revision come from the KiCad title block.
- Keep parts as linked parts. Because the API (`part/create`) only creates local parts, the user should link any newly created parts in the PartsBox UI afterwards (part ID, stock, and description are preserved).

## API key setup (once per machine)
Store `PARTSBOX_API_KEY=...` in `~/.partsbox/.env` (`chmod 600`), obtained from PartsBox Settings → Data. Never read or print the key.

## Optional MCP server
Only needed for ad-hoc queries outside `make stock` / `make partsbox`:
1. Clone and patch the server (upstream sends `project/entries`, but the API expects `entries`):
   ```sh
   git clone https://github.com/nickweedon/partsbox_mcp ~/code/partsbox_mcp
   git -C ~/code/partsbox_mcp am ~/code/agent-toolkit/patches/partsbox_mcp-entries-key.patch
   uv python pin --directory ~/code/partsbox_mcp 3.13
   uv sync --directory ~/code/partsbox_mcp
   ```
2. Register it in your agent's MCP config as a stdio server running:
   ```sh
   uv run --directory ~/code/partsbox_mcp partsbox-mcp
   ```
3. Restrict permissions to read-only (`list_*`, `get_*`), deny write tools, and deny direct reads of `~/.partsbox/**`.
- Note: check on-hand stock via `get_part_storage` (sources without a status). `get_part_stock` returns 0 even for stocked parts.
