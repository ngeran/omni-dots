# OpenCode Configuration Reference (`nixos-btw`)

> Machine- and LLM-readable map of the entire OpenCode setup on `nixos-btw` (NixOS 26.11 + Home Manager).
> **Canonical source:** `/home/nikos/.omni-nix/configs/opencode/CONFIGURATION.md`
> **Deployed read-only symlinks:** `~/.opencode/CONFIGURATION.md` and `~/.config/opencode/CONFIGURATION.md`

---

## 1. Golden Rules Before Editing

1. **Edit `~/.omni-nix`, never deployed symlinks.** Nearly all OpenCode configuration is declaratively managed by `/home/nikos/.omni-nix/modules/apps/opencode.nix` and `/home/nikos/.omni-nix/configs/opencode/`. Files under `~/.config/opencode/` and `~/.opencode/CONFIGURATION.md` are read-only Nix-store symlinks.
2. **Never run installer CLIs that write `opencode.json`** (for example `rust-anything setup --agent opencode` or `opencode upgrade`). `autoupdate` is `false` and Home Manager owns `~/.config/opencode/opencode.json`.
3. **Keep `~/.config/opencode/` and `~/.opencode/` writable.** Deploy individual files or specific skill subpaths via Home Manager — never whole-directory `source = ...` links. Runtime state (`cli.json`, `dcp.jsonc`, `opencode.jsonc`, `~/.opencode/plan/`, unmanaged skills/commands) lives alongside the symlinks.
4. **Flake visibility & deploy gate:**
   - Stage changes first: `git -C ~/.omni-nix add <files>` (flakes evaluate from the git index).
   - Check & build (passing the working-tree `velocity` override):
     - `nix flake check --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1"`
     - `nix build --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1" .#nixosConfigurations.nixos-btw.config.system.build.toplevel -L -o /tmp/opencode/<task>/result`
   - User activates with `omni-apply`. OpenCode watches config files and hot-reloads; run `/reload` if needed.

---

## 2. File Ownership Map

| Deployed Path | Ownership / Mechanism | Source / Notes |
|---|---|---|
| `~/.config/opencode/opencode.json` | Nix HM (`xdg.configFile`) | Generated via `builtins.toJSON` in `~/.omni-nix/modules/apps/opencode.nix` |
| `~/.config/opencode/AGENTS.md` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/AGENTS.md` (global always-on rules) |
| `~/.config/opencode/CONFIGURATION.md` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/CONFIGURATION.md` (this file) |
| `~/.opencode/CONFIGURATION.md` | Nix HM (`home.file`) | `~/.omni-nix/configs/opencode/CONFIGURATION.md` (same canonical source) |
| `~/.opencode/plan/` | Writable runtime dir | Plan mode working directory (`PLAN.md`) |
| `~/.config/opencode/prompts/{plan,build}.txt` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/prompts/` |
| `~/.config/opencode/agents/reviewer.md` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/agents/reviewer.md` |
| `~/.config/opencode/commands/{plan,ship}.md` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/commands/` |
| `~/.config/opencode/skills/{nixos,astro,quickshell,python,design-catalog,diagrams}/SKILL.md` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/skills/` |
| `~/.config/opencode/skills/rust-anything` | Nix HM (`xdg.configFile`) | `${inputs.rust-anything}/skills/rust-anything` (version-locked to installed binary) |
| `~/.config/opencode/skills/fireworks-tech-graph` | Nix HM (`mkOutOfStoreSymlink`) | `~/github/ai-plugins/fireworks-tech-graph/skills/fireworks-tech-graph` |
| `~/.config/opencode/plugins/tokeneconomizer.ts` | Nix HM (`mkOutOfStoreSymlink`) | `~/github/ai-plugins/TokenEconomizer/plugin/opencode/tokeneconomizer.ts` (must stay out-of-store; resolves sibling `scripts/` and `lib/` via `import.meta.url`) |
| `~/.config/opencode/opencode.jsonc` | **Unmanaged local file** | Local `provider.strata` (`http://127.0.0.1:8080/v1`, `qwen4-35b-a3b-ud-q4_k_xl`) — OpenCode merges `.json` + `.jsonc` |
| `~/.config/opencode/cli.json` | **Unmanaged local file** | OpenCode V2 TUI settings (`theme`, `diffs`, `sidebar`, `thinking`, `animations`) |
| `~/.config/opencode/dcp.jsonc` | **Unmanaged local file** | Dynamic Context Pruning (`@tarquinen/opencode-dcp`) settings |
| `~/.config/opencode/skills/impeccable/` & `commands/impeccable.md` | **Unmanaged local files** | Installed `impeccable` v4.6.0 UI design/polish/live-browser skill (reads project `DESIGN.md`) |
| `~/.claude/skills/*` | Hybrid (Nix HM + unmanaged) | Auto-discovered by OpenCode V2. Nix-managed (`modules/apps/claude.nix`): `plan-first`, `verify-work`, `token-hygiene`, `git-checkpoint`, `security-basics`, `three-strikes`; unmanaged/links: `code-organization`, `plan-tracker`, `project-pipeline`, `safe-delete`, `token-server`, `wrangler`, `impeccable`, plus links into `~/.agents/skills/` |
| `~/.agents/skills/*` | **Unmanaged local dir** | Auto-discovered by OpenCode V2 (`alibi`, `cavecrew`, `caveman*`, `investigate-first`, `lean-build`, `migration`, `safe-refactor`, `surgical-patch`, `verify-and-stop`, etc.) |
| `~/.config/secrets/zai_key` | Out-of-tree secret (gitignored) | Raw Z.ai API key; exported as `ZAI_API_KEY` at bash startup (`modules/apps/opencode.nix` `programs.bash.initExtra`); shared with Claude Code (`modules/apps/essentials.nix`) |
| `~/.local/share/opencode/` | Runtime state & logs | Auth, DB, and `log/opencode.log` (never delete/edit DB while diagnosing) |

---

## 3. Binary Build, Pin & Companion CLIs

- **OpenCode flake input (`flake.nix`):** `opencode = { url = "github:sst/opencode/v2.4.5"; inputs.nixpkgs.follows = "nixpkgs"; };`
- **Build (`modules/apps/opencode.nix`):** Calls `${inputs.opencode}/nix/node_modules.nix` (with pinned `rev = "891bb1ba"` and observed bun fetch `hash`) and `${inputs.opencode}/nix/opencode.nix` directly against local `nixpkgs`, because upstream's flake `packages` hash did not reproduce. Drop this upstream pin once `nixos-26.11` catches up past `v2.4.5`.
- **Packages installed by `modules/apps/opencode.nix`:** `opencodePkg`, `pkgs.nodejs` (for npx MCP servers), `ai-plugins-update`. Shell alias: `oc = "opencode"`.
- **Companion OpenCode tooling modules (`home/default.nix`):**
  - `modules/apps/rust-anything.nix` — tag-pinned flake input (`github:erkamyaman/rust-anything/v5.3.1`), installs `rust-anything` CLI; tracked by `home/artcraft/versions.json`.
  - `modules/apps/diagrams.nix` — installs `pkgs.d2`, `pkgs.librsvg` (`rsvg-convert`), and the Nix-wrapped `fireworks-tech-graph` CLI (`python3.withPackages [ cairosvg pillow ]`).
  - `modules/apps/junos-mcp/` — read-only Junos MCP server (`junos-mcp`).

---

## 4. Providers, Models & Wire-Format Traps

- **Default `model`:** `zai-gateway/glm-5.4` (1M context, 128K output)
- **Default `small_model`:** `zai-gateway/glm-5.3-flash` (titles, summaries, `explore` & `reviewer` subagents — do **not** use `glm-5.4-flash`, the gateway rejects it with `1211 Unknown Model`)
- **Provider `zai-gateway` (`@ai-sdk/anthropic`):**
  - `options.baseURL = "https://api.z.ai/api/anthropic/v1"` — **MUST include `/v1`**. `@ai-sdk/anthropic` appends only `/messages`; missing `/v1` causes a silent 404 empty SSE stream and infinite 0-token step loops.
  - `options.apiKey = "{env:ZAI_API_KEY}"` plus headers `authorization = "Bearer {env:ZAI_API_KEY}"` and `anthropic-beta = "context-1m-2025-08-07"`.
  - **Model IDs MUST NOT have a `[1m]` suffix** (`glm-5.4`, `glm-5.3`, `glm-5.3-flash`). `[1m]` is a Claude Code convention; OpenCode passes IDs verbatim and Z.ai rejects `[1m]` with `1211 Unknown Model`.
- **Provider `ollama` (`@ai-sdk/openai-compatible`, local on-demand RTX 5080):**
  - `options.baseURL = "http://127.0.0.1:11434/v1"` — **MUST use `127.0.0.1`, not `localhost`** (IPv6 `::1` refusal).
  - Models: `qwen2.5:14b`, `qwen2.5:14b-agent` (anti-loop Modelfile in `modules/ollama.nix`). Start service on demand with `sudo systemctl start ollama`.
- **Provider `strata` (unmanaged `~/.config/opencode/opencode.jsonc`):**
  - `http://127.0.0.1:8080/v1`, model `qwen4-35b-a3b-ud-q4_k_xl` (`reasoning: true`, `attachment: true`, 128K context). Binary installed outside Nix under `~/.local/share/strata/bin` (on `home.sessionPath` in `home/default.nix`).

---

## 5. Agent Pipeline, Permissions & Context Controls

- **Global context controls (`opencode.json`):**
  - `plugin = [ "@tarquinen/opencode-dcp@3.2.1" ]` (pinned; never float `@latest`).
  - `compaction.auto = true`.
  - `tool_output = { max_lines = 600; max_bytes = 32768; }`.
- **Permission precedence rule:** OpenCode applies the **last matching rule**, and Nix `builtins.toJSON` sorts keys **alphabetically**. `"*"` sorts before letters, so `"*"` naturally stays first as the broad default and specific patterns override it.
- **Global permissions:** `edit = "ask"`, `webfetch = "ask"`, `websearch = "ask"`, `"context7_*" = "deny"`; `bash` defaults `"*" = "ask"`, explicitly prompts on `"git push*"` and `"rm *"`, allows read-only git/ls/rg and `just check*`/`just test*`/`nix flake check*`/`nixos-rebuild dry-build*`, and denies `"nixos-rebuild switch*"`.
- **Agents:**
  - `plan` (`zai-gateway/glm-5.4`, `steps = 24`, prompt `{file:./prompts/plan.txt}`): read-only except `PLAN.md` / `**/PLAN.md` (and OpenCode V2 Plan mode `/home/nikos/.opencode/plan`), read-only bash allowlist, `webfetch = "allow"`, `"context7_*" = "allow"`.
  - `build` (`zai-gateway/glm-5.4`, prompt `{file:./prompts/build.txt}`): inherits global permissions + `"context7_*" = "allow"`.
  - `explore` (`zai-gateway/glm-5.3-flash`, `steps = 16`): read-only codebase search subagent.
  - `reviewer` (`agents/reviewer.md`, `mode: subagent`, `zai-gateway/glm-5.3-flash`, `temperature: 0.1`, `steps: 12`): read-only diff reviewer against `PLAN.md`.
- **Slash commands:** `/plan` (`commands/plan.md`), `/ship` (`commands/ship.md`), `/impeccable` (unmanaged `commands/impeccable.md`).

---

## 6. MCP Servers

- **Schema rule:** `mcp` MUST stay at the **top level** of `opencode.json` (sibling of `provider`, never nested under `provider`).
- **Global local MCP servers:**
  1. `context7`: `["${pkgs.nodejs}/bin/npx", "-y", "@upstash/context7-mcp"]` (`enabled = true`, gated by `"context7_*" = "deny"` globally and `"allow"` on `plan`/`build` so schemas are omitted from other agents).
  2. `sequential-thinking`: `["${pkgs.nodejs}/bin/npx", "-y", "@modelcontextprotocol/server-sequential-thinking"]` (`enabled = true`).
  3. `junos`: `["junos-mcp"]` (`enabled = true`; read-only lab MCP built by `modules/apps/junos-mcp/default.nix`).
- **Heavy / niche MCP servers (e.g., `rust-anything mcp`):** Keep out of global `opencode.json` to avoid loading 30+ unused tool schemas in every session. Enable per-project in `<repo>/.opencode/opencode.json` when actively running a migration.

---

## 7. Skills & Rolling Plugins Layout

- **Nix-managed repo skills (`configs/opencode/skills/`):** `nixos`, `astro`, `quickshell`, `python`, `design-catalog`, `diagrams`.
- **Flake-pinned skill (`inputs.rust-anything`):** `rust-anything` — version-locked to the installed `rust-anything` binary.
- **Rolling-main repos (`~/github/ai-plugins/`):**
  - `TokenEconomizer` → symlinked into `~/.config/opencode/plugins/tokeneconomizer.ts`.
  - `awesome-design-md` → brand `DESIGN.md` catalog referenced by the `design-catalog` skill (hands off to `impeccable`).
  - `fireworks-tech-graph` → `skills/fireworks-tech-graph` symlinked into `~/.config/opencode/skills/fireworks-tech-graph`; invoked via the Nix-wrapped `fireworks-tech-graph` CLI (`cairosvg` + `pillow` + `librsvg`).

---

## 8. Update Mechanisms & Maintenance Recipes

| Component | How to Update |
|---|---|
| **OpenCode binary (`v2.4.5`)** | Bump tag in `flake.nix` (`inputs.opencode`), run `nix flake update opencode`, update `rev` and `hash` in `modules/apps/opencode.nix`, run the 5-step gate, then `omni-apply`. |
| **Tag-pinned flake CLIs (`mddog`, `rust-anything`)** | Checked every 30 min by `artcraft-check.timer` → Quickshell **SOFTWARE** popup (1-click **UPDATE**) or `artcraft-upgrade`. Never duplicate `github:<owner>/<repo>/` in `flake.nix` comments (`artcraft-upgrade.sh` requires exactly 1 match). |
| **Rolling-main AI plugins (`~/github/ai-plugins/*`)** | Run `ai-plugins-update` (fast-forward pulls clean repos, skips dirty trees, prints commit summary; no rebuild needed). |
| **Nixpkgs tools (`d2`, `librsvg`, `cairosvg`, `pillow`, `nodejs`)** | `omni-update` (or targeted `nix flake update nixpkgs` + gate + `omni-apply`). |
| **Add a repo-owned skill** | Create `configs/opencode/skills/<name>/SKILL.md` (YAML frontmatter `name` + one-line `description`), add `xdg.configFile."opencode/skills/<name>/SKILL.md".source` in `modules/apps/opencode.nix`, stage, run gate, `omni-apply`. |
| **Add a flake-pinned skill** | Add `xdg.configFile."opencode/skills/<name>".source = "${inputs.<name>}/skills/<name>";` in `modules/apps/opencode.nix`. |
| **Add a rolling git-cloned skill** | Clone into `~/github/ai-plugins/<repo>` and link via `config.lib.file.mkOutOfStoreSymlink` in `modules/apps/opencode.nix`. |
