---
name: diagrams
description: Route technical diagrams, flowcharts, and decision trees between Mermaid, D2, and fireworks-tech-graph
---

# Skill: diagrams

Choose the right diagram engine for the job instead of forcing one tool everywhere.

## Tool Selection
- **Mermaid** — quick inline diagrams in Markdown, READMEs, PRs, and Ghostty viewing via `mddog`. Zero extra files or render steps.
- **`d2`** (`d2 --layout=elk` or `--layout=dagre`) — large decision trees, dense flowcharts, and complex dependency/network graphs (20+ nodes) where real graph auto-layout avoids box/edge collisions. Outputs SVG or PNG directly; supports `--sketch` and built-in themes.
- **`fireworks-tech-graph`** — curated architecture visuals (5-25 nodes), 12 polished visual styles, offline interactive pan/zoom HTML, editable `.drawio` / `.excalidraw` exports, screenshot import, and PR-diff diagram updates. Load the `fireworks-tech-graph` skill before authoring JSON.

## NixOS Invocation Rule
- Always run the Nix-wrapped **`fireworks-tech-graph`** binary on PATH (e.g. `fireworks-tech-graph validate`, `render`, `check`, `export-png`, `export-html`, `convert`, `doctor`) instead of bare `python3 "$SKILL_ROOT/scripts/fireworks.py"`. The wrapper provides scoped `cairosvg`, `pillow`, and `rsvg-convert` (`librsvg`).
- Skip the optional Puppeteer/GIF animation flow unless explicitly requested.
