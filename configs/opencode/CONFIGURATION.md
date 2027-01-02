# OpenCode Configuration Reference (`nixos-btw`)

> Machine- and LLM-readable map of the entire OpenCode setup on `nixos-btw` (NixOS 26.11 + Home Manager).
> **Canonical source:** `/home/nikos/.omni-nix/configs/opencode/CONFIGURATION.md`
> **Deployed read-only symlinks:** `~/.opencode/CONFIGURATION.md` and `~/.config/opencode/CONFIGURATION.md`

---

## 1. Golden Rules Before Editing

1. **Edit `~/.omni-nix`, never deployed symlinks.** Nearly all OpenCode configuration is declaratively managed by `/home/nikos/.omni-nix/modules/apps/opencode.nix` and `/home/nikos/.omni-nix/configs/opencode/`. Files under `~/.config/opencode/` and `~/.opencode/CONFIGURATION.md` are read-only Nix-store symlinks.
2. **Never run installer CLIs that write `opencode.json`** (for example `rust-anything setup --agent opencode` or `opencode upgrade`). `update` is `"disable"` and Home Manager owns `~/.config/opencode/opencode.json`.
3. **Keep `~/.config/opencode/` and `~/.opencode/` writable.** Deploy individual files or specific skill subpaths via Home Manager — never whole-directory `source = ...` links. Runtime state (`cli.json`, `dcp.jsonc`, `opencode.jsonc`, `~/.opencode/plan/`, unmanaged skills/commands) lives alongside the symlinks.
4. **Native V2 schema everywhere.** Both `opencode.json` and `opencode.jsonc` use OpenCode V2 keys (`update`, `plugins`, `permissions`, `agents`, `providers`, `mcp.servers`). Do not re-introduce deprecated V1 keys (`autoupdate`, `plugin`, `permission`, `agent`, `provider`, `small_model`, `mcp.<name>.enabled`).
5. **Flake visibility & deploy gate:**
   - Stage changes first: `git -C ~/.omni-nix add <files>` (flakes evaluate from the git index).
   - Check & build (passing the working-tree `velocity` override):
     - `nix flake check --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1"`
     - `nix build --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1" .#nixosConfigurations.nixos-btw.config.system.build.toplevel -L -o /tmp/opencode/<task>/result`
   - User activates with `omni-apply`, then runs `/reload` in OpenCode so the background service picks up the new config.

---

## 2. File Ownership Map

| Deployed Path | Ownership / Mechanism | Source / Notes |
|---|---|---|
| `~/.config/opencode/opencode.json` | Nix HM (`xdg.configFile`) | Generated via `builtins.toJSON` (V2 schema) in `~/.omni-nix/modules/apps/opencode.nix` |
| `~/.config/opencode/AGENTS.md` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/AGENTS.md` (global always-on rules) |
| `~/.config/opencode/CONFIGURATION.md` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/CONFIGURATION.md` (this file) |
| `~/.opencode/CONFIGURATION.md` | Nix HM (`home.file`) | `~/.omni-nix/configs/opencode/CONFIGURATION.md` (same canonical source) |
| `~/.config/opencode/local-only.opencode.json` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/local-only.opencode.json` — copy to `<private-repo>/.opencode/opencode.json` for strict zero-cloud sessions |
| `~/.opencode/plan/` | Writable runtime dir | Plan mode working directory (`PLAN.md`) |
| `~/.config/opencode/prompts/{plan,build}.txt` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/prompts/` |
| `~/.config/opencode/agents/reviewer.md` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/agents/reviewer.md` (V2 frontmatter) |
| `~/.config/opencode/commands/{plan,ship}.md` | Nix HM (`xdg.configFile`) | `~/.omni-nix/configs/opencode/commands/` |
| `~/.config/opencode/skills/{nixos,astro,quickshell,python,design-catalog,diagrams}/SKILL.md` | Nix HM (`xdg.configFile`) | `${inputs.agent-skills}/skills/<name>/SKILL.md` (repo `ngeran/agent-skills`) |
| `~/.config/opencode/skills/rust-anything` | Nix HM (`xdg.configFile`) | `${inputs.rust-anything}/skills/rust-anything` (version-locked to installed binary) |
| `~/.config/opencode/skills/fireworks-tech-graph` | Nix HM (`mkOutOfStoreSymlink`) | `~/github/ai-plugins/fireworks-tech-graph/skills/fireworks-tech-graph` |
| `~/.config/opencode/plugins/tokeneconomizer.ts` | Nix HM (`mkOutOfStoreSymlink`) | `~/github/ai-plugins/TokenEconomizer/plugin/opencode/tokeneconomizer.ts` (must stay out-of-store; resolves sibling `scripts/` and `lib/` via `import.meta.url`) |
| `~/.config/opencode/opencode.jsonc` | **Unmanaged local file** | Local V2 `providers.strata` (`http://127.0.0.1:8080/v1`, `qwen4-35b-a3b-ud-q4_k_xl` with `#fast`/`#deep` variants; `settings.apiKey` = `{env:LOCAL_STRATA_API_KEY}` — needed whenever Strata is exposed, ignored on loopback; see Provider `strata` in §4) — OpenCode merges `.json` + `.jsonc` |
| `~/.config/opencode/cli.json` | **Unmanaged local file** | OpenCode V2 TUI settings (`theme`, `diffs`, `sidebar`, `thinking`, `animations`) |
| `~/.config/opencode/dcp.jsonc` | **Unmanaged local file** | Dynamic Context Pruning (`@tarquinen/opencode-dcp`) settings |
| `~/.config/opencode/skills/impeccable/` & `commands/impeccable.md` | **Unmanaged local files** | Installed `impeccable` v4.6.0 UI design/polish/live-browser skill (reads project `DESIGN.md`); separate from `~/.claude/skills/impeccable/` by design (different tool names & script paths — do not symlink) |
| `~/.claude/skills/*` | Hybrid (Nix HM + unmanaged) | Auto-discovered by OpenCode V2. Nix-managed (`modules/apps/claude.nix`): `plan-first`, `verify-work`, `token-hygiene`, `git-checkpoint`, `security-basics`, `three-strikes`; unmanaged: `code-organization`, `project-pipeline`, `wrangler` (`disable-model-invocation: true`), `impeccable`, plus symlinks into `~/.agents/skills/` (for Claude Code discovery) |
| `~/.agents/skills/*` | **Unmanaged local dir** | Auto-discovered by OpenCode V2 (`investigate-first`, `lean-build`, `migration`, `safe-refactor`, `surgical-patch`, plus manual-only `disable-model-invocation: true` skills `caveman*`, `find-skills`, `megacave`, `ultracave`; repo-specific skills live inside their own repos: `~/github/ngeran/alibi/.agents/skills/alibi`, `~/github/ngeran/alibi-v2/.agents/skills/*`, `~/.config/quickshell/.claude/skills/safe-delete`) |
| `~/.config/secrets/zai_key` | Out-of-tree secret (gitignored) | Raw Z.ai API key; exported as `ZAI_API_KEY` at bash startup (`modules/apps/opencode.nix` `programs.bash.initExtra`); shared with Claude Code (`modules/apps/essentials.nix`) |
| `~/.config/secrets/nvidia_key` | Out-of-tree secret (gitignored) | Raw NVIDIA NIM API key; exported as `NVIDIA_NIM_API_KEY` at bash startup (`modules/apps/opencode.nix` `programs.bash.initExtra`; non-catalog var name avoids auto-enabling the 18 built-in `nvidia/*` catalog models) |
| `~/.config/secrets/llm_gateway_key` | Out-of-tree secret (gitignored) | Visitor pass (`gw-…`) for the user's local `llm-gateway` (providers `gateway` and `gateway-anthropic`), minted with `llm-gateway new-key` — its hash goes under `[[keys]]` in the gateway's own `config.toml`; exported as `GATEWAY_KEY` at bash startup (`modules/apps/opencode.nix` `programs.bash.initExtra`; non-catalog var name, enables nothing but those two providers). Absent file → the export line is a no-op and `gateway/*` and `gateway-anthropic/*` stay listed but cannot authenticate |
| `~/.config/secrets/llm_gateway_admin_token` | Out-of-tree secret (gitignored) | Admin token for the local `llm-gateway`'s dashboard (`http://127.0.0.1:8081/dashboard`, its `admin_listen` — since 2026-12-26 the client port answers `404` there) and `/admin/*` routes — the value of `GATEWAY_ADMIN_TOKEN` when the gateway starts; minted with `head -c 24 /dev/urandom \| base64`. Read by the gateway's start script (`home/llm-gateway.nix`): without the file only the dashboard is off, the models still work |
| `~/.config/secrets/llm-gateway-master.key` | Out-of-tree secret (gitignored) | Master key that unlocks the local `llm-gateway`'s encrypted vault (`vault.json`); created 2026-12-26 with `llm-gateway gen-master-key` (mode 600). The gateway's start script (`home/llm-gateway.nix`) exports it as `GATEWAY_MASTER_KEY_FILE`; the unit does not start without it (one journal line, clean `exit 0`) and the vault stays off |
| `~/.config/secrets/strata_api_key` | Out-of-tree secret (gitignored) | Strata's API key (`sk-strata-…`), made by Home Manager's `applyStrataAccess` (`home/strata.nix`) the first time `programs.strata.host` is not `127.0.0.1`, and written into every Strata launch preset (`~/.config/strata/launch-presets/*.json`, mode 600). Once the key is in the presets, Strata answers `401` to every request without it — OpenCode and the `llm-gateway` included. Exported as `LOCAL_STRATA_API_KEY` at bash startup (`modules/apps/opencode.nix` `programs.bash.initExtra`); the name stays out of `STRATA_*` because that namespace is Strata's own (its server reads `STRATA_API_KEY`). Back on loopback the key leaves the presets and the file stays; to rotate, delete the file and switch again |
| `~/.config/secrets/llm_gateway_key_xaos` | Out-of-tree secret (gitignored) | Visitor pass (`gw-…`) for XAOS, an app on another device on the LAN — a second `llm-gateway` pass; minted 2026-12-26 with `llm-gateway new-key`, its hash under `[[keys]]` in the gateway's `config.toml` as `xaos` (`models = ["local-qwen", "claude-local-gw"]`, 60 requests/minute). Not exported here: copy it to the device by hand; any further device gets a pass the same way — never a provider key |
| `~/.local/share/opencode/` | Runtime state & logs | Auth, DB, and `log/opencode.log` (never delete/edit DB while diagnosing) |

---

## 3. Binary Build, Pin & Companion CLIs

- **OpenCode flake input (`flake.nix`):** `opencode = { url = "github:anomalyco/opencode/v2.6.6"; inputs.nixpkgs.follows = "nixpkgs"; };` (the repo moved from `sst/opencode`; v2.6.6 since 2026-12-20)
- **Build (`modules/apps/opencode.nix`):** Calls `${inputs.opencode}/nix/node_modules.nix` (with pinned `rev = "bd15a6c2"` and the tag's `nix/hashes.json` → `nodeModules.x86_64-linux` bun fetch `hash`) and `${inputs.opencode}/nix/opencode.nix` directly against local `nixpkgs` — the same two files upstream's flake `packages` output wraps — so `rev` and the hash stay pinned in this tree. The build is headless (`--skip-web-ui`): no embedded Web UI. Drop this upstream pin once `nixos-26.11` catches up with `v2.6.6`.
- **Packages installed by `modules/apps/opencode.nix`:** `opencodePkg`, `pkgs.nodejs` (for npx MCP servers), `ai-plugins-update`. Shell alias: `oc = "opencode"`.
- **Companion OpenCode tooling modules:**
  - `modules/apps/rust-anything.nix` (`home/default.nix`) — tag-pinned flake input (`github:erkamyaman/rust-anything/v5.3.1`), installs `rust-anything` CLI; tracked by `home/artcraft/versions.json`.
  - `modules/apps/diagrams.nix` (`home/default.nix`) — installs `pkgs.d2`, `pkgs.librsvg` (`rsvg-convert`), and the Nix-wrapped `fireworks-tech-graph` CLI (`python3.withPackages [ cairosvg pillow ]`).
  - `modules/apps/junos-mcp/` (`home/default.nix`) — read-only Junos MCP server (`junos-mcp`).
  - `modules/apps/dev-tools.nix` (`hosts/desktop/default.nix`) — installs `pkgs.nixfmt` and `pkgs.shfmt` for manual or per-project formatting. OpenCode's `formatter` is intentionally **not** enabled globally so editing legacy unformatted files does not trigger whole-file reflows; opt in per project with `{ "formatter": true }` in `<repo>/.opencode/opencode.json`.

---

## 4. Providers, Models, Variants & Wire-Format Traps

- **Default `model`:** `zai-gateway/glm-5.4` (1M context, 128K output)
- **Title / subagent model (`agents.title.model`, `agents.explore.model`, `reviewer.md`):** `zai-gateway/glm-5.3-flash` (do **not** use `glm-5.4-flash`, the gateway rejects it with `1211 Unknown Model`)
- **Provider `zai-gateway` (`package = "@opencode/ai/providers/anthropic"`):**
  - `settings.baseURL = "https://api.z.ai/api/anthropic/v1"` — **MUST include `/v1`**. The Anthropic provider appends only `/messages`; missing `/v1` causes a silent 404 empty SSE stream and infinite 0-token step loops.
  - `settings.apiKey = "{env:ZAI_API_KEY}"` plus top-level `headers` (`authorization = "Bearer {env:ZAI_API_KEY}"` and `anthropic-beta = "context-1m-2025-08-07"`).
  - **Model IDs MUST NOT have a `[1m]` suffix** (`glm-5.4`, `glm-5.3`, `glm-5.3-flash`). `[1m]` is a Claude Code convention; OpenCode passes IDs verbatim and Z.ai rejects `[1m]` with `1211 Unknown Model`.
- **Provider `ollama` (`package = "@opencode/ai/providers/openai-compatible"`, local on-demand RTX 5080):**
  - `settings.baseURL = "http://127.0.0.1:11434/v1"` — **MUST use `127.0.0.1`, not `localhost`** (IPv6 `::1` refusal).
  - Models: `qwen2.5:14b`, `qwen2.5:14b-agent`, `qwen2.5:1.5b`, `qwen2.5:1.5b-agent` (base models pulled by `services.ollama.loadModels`; the `-agent` anti-loop variants are Modelfile re-bakes in `modules/ollama.nix`) and `qwen2.5-1.5b-ngeran` (a fine-tune built and registered from the workspace `/mnt/INLAND-500GB/tune-models/qwen2.5_1.5b` with `just ollama-import` — declared here as a model entry only, not in Nix). Start service on demand with `sudo systemctl start ollama`.
- **Provider `gateway` (`package = "@opencode/ai/providers/openai-compatible"`, the user's local `llm-gateway` — its OpenAI door):**
  - `settings.baseURL = "http://127.0.0.1:24681/v1"` (8080 is Strata's), `settings.apiKey = "{env:GATEWAY_KEY}"` — a visitor pass sent as `Authorization: Bearer gw-…`, read at bash startup from `~/.config/secrets/llm_gateway_key` (§2). The gateway is `~/github/ngeran/llm-gateway` (its own repo with a gitignored `config.toml`; the binary is built there by hand, and `home/llm-gateway.nix` starts it as a systemd user unit — up from boot). The provider keys sit in its encrypted vault, not in the environment. Status, restart, logs:
    `systemctl --user status llm-gateway` · `systemctl --user restart llm-gateway` · `journalctl --user -u llm-gateway -n 50` (after a `cargo build --release --locked` in the repo, restart the unit)
  - LAN door (since 2026-12-26): `listen = "0.0.0.0:24681"` in the gateway's `config.toml` plus the open port in `hosts/desktop/default.nix` (`gatewayPort`) — another device on the LAN uses `http://<this-machine>:24681/v1` with a pass of its own (XAOS: `~/.config/secrets/llm_gateway_key_xaos`, §2; that pass reaches only `local-qwen` and `claude-local-gw` — anything else is `403`). The dashboard and `/admin/*` live on `admin_listen` only (`http://127.0.0.1:8081/dashboard`; the client port answers `404` there). Plain HTTP: a home LAN only.
  - Models are the gateway's **nicknames**, declared by hand — keep them in step with its `config.toml` (a nickname with dots must be quoted there, `[[models."nemotron-3.5-lightning"]]`): `local-qwen` (Strata's `qwen4-35b-a3b-ud-q4_k_xl`; images and reasoning in, with `#fast`/`#deep` variants like the direct provider), `smart` (the gateway's fallback chain: local Strata first, then Z.ai `glm-5.4`, then whatever else its `config.toml` lists), and Nemotron through NVIDIA NIM on the gateway's `nvidia` provider — `nemotron-3.5-lightning` (`nvidia/nemotron-3.5-lightning-30b-a3b`, 256K context / 32K output), `nemotron-3.5-super-vl` (`nvidia/nemotron-3.5-super-vl-120b-a12b`, 1M / 8K — NVIDIA's answer names the model `private/nvidia/nemotron-3.5-super-120b-a12b`; expected, not a wrong model), `nemotron-3-ultra` (`nvidia/nemotron-3-ultra-550b-a55b`, 1M / 32K). `local-qwen` and `smart`: 128K context / 16K output. All `capabilities.tools = true`; only `local-qwen` has variants. **Privacy:** NVIDIA logs free-tier I/O — do not use the Nemotron rows on private repos or secrets (same caveat as `nvidia-nemotron`). A wrong limit only moves compaction; a renamed nickname misses until this module follows.
  - Wire status 2026-12-22 (curl and `opencode run --standalone` against a temporary 8090 instance): every row answered; streaming and a `get_weather` tool call on `local-qwen` came back as `tool_calls`; with Strata unreachable `smart` moved on to `glm-5.4`.
  - A nickname the gateway serves only on its Anthropic door (`glm-5.4`, `glm-5.3-flash`) is refused here with `has no provider that speaks the openai format` — it belongs to `gateway-anthropic` below.
  - No pass file → the models stay listed but cannot authenticate. **Not available in `local-only` projects**: `local-only.opencode.json` allows only `strata` and `ollama`, right since `smart` can reach the cloud.
- **Provider `gateway-anthropic` (`package = "@opencode/ai/providers/anthropic"`, the same local `llm-gateway` — its Anthropic door):**
  - `settings.baseURL = "http://127.0.0.1:24681/v1"` — **MUST include `/v1`** (the Anthropic provider appends only `/messages`; the gateway serves `/v1/messages`). `settings.apiKey = "{env:GATEWAY_KEY}"` — the same pass as `gateway`, which the Anthropic provider sends as `x-api-key`; the gateway never forwards it upstream and signs Z.ai with the key from its own environment.
  - Top-level `headers` = `anthropic-beta = "context-1m-2025-08-07"` only: the gateway passes every `anthropic-*` header through unchanged and adds `anthropic-version` itself, so the 1M-context opt-in reaches Z.ai. No `authorization` header here — that one is the direct `zai-gateway`'s need.
  - Models: nicknames of the gateway's `zai_anthropic` provider, with the direct provider's limits — `glm-5.4` (1M context / 128K output) and `glm-5.3-flash` (1M / 64K). Wire status 2026-12-22: both answered streamed; a `get_weather` tool call on `glm-5.4` came back as `tool_use`, `stop_reason = "tool_use"`. Default model and agents stay on the direct `zai-gateway` — this is the ready-made target for a later switch (same wire, same limits).
- **Provider `nvidia-nemotron` (`package = "@opencode/ai/providers/openai-compatible"`, NVIDIA NIM free tier):**
  - `settings.baseURL = "https://integrate.api.nvidia.com/v1"`, `settings.apiKey = "{env:NVIDIA_NIM_API_KEY}"`. Uses distinct ID `nvidia-nemotron` and non-catalog env var `NVIDIA_NIM_API_KEY` so `/models` only lists the curated Nemotron models — model IDs `nvidia/nemotron-3.5-lightning-30b-a3b`, `nvidia/nemotron-3.5-super-vl-120b-a12b`, `nvidia/nemotron-3-ultra-550b-a55b`, selectable as `nvidia-nemotron/<model ID>` (e.g. `nvidia-nemotron/nvidia/nemotron-3.5-lightning-30b-a3b`). **Privacy:** NVIDIA logs free-tier I/O — do not use on private repos or secrets.
- **Provider `opencode` (built-in catalog overlay in `opencode.json`):**
  - Overlays a `#review` variant onto `opencode/deepseek-v4.1-flash-free` (`body = { thinking = { type = "disabled" }; temperature = 0.2; }`), keeping its catalog `low` / `high` / `max` variants intact. Select via `opencode/deepseek-v4.1-flash-free#review`.
- **Provider `strata` (unmanaged `~/.config/opencode/opencode.jsonc`, `package = "@opencode/ai/providers/openai-compatible"`):**
  - `http://127.0.0.1:8080/v1`, model `qwen4-35b-a3b-ud-q4_k_xl` (`capabilities.input = ["text", "image"]`, `capabilities.reasoning.supported = true`, 128K context / 16K output). Binary installed outside Nix under `~/.local/share/strata/bin`, exposed via a `strata` wrapper in `home/strata.nix` (`programs.strata`, `home.packages`) that prepends `/run/opengl-driver/lib` to `LD_LIBRARY_PATH` so bundled `libcudart` finds `libcuda.so.1`.
  - The address, port and API key are flake settings: `programs.strata.host`, `port` and `openFirewall` in `home/strata.nix` (options declared there; `home/default.nix` sets only `enable`), patched into Strata's launch presets by the `applyStrataAccess` activation. `127.0.0.1` is loopback without a key; anything wider (`0.0.0.0` = every interface) requires the key, opens the firewall port, and puts the key into the presets. This `baseURL` stays `127.0.0.1:8080` either way — local clients keep using loopback — so a different `port` is a manual edit here. Strata stays on loopback by default: `llm-gateway` is the only door onto the LAN. `settings.apiKey = "{env:LOCAL_STRATA_API_KEY}"` in `opencode.jsonc` (the secret row in §2) is harmless on loopback and needed whenever Strata is exposed — without it every request gets `401`.
  - Explicit variants: `#fast` (`body.chat_template_kwargs.enable_thinking = false`) and `#deep` (`enable_thinking = true`) — matches llama.cpp / vLLM Qwen thinking controls; verify against live Strata when running.
- **Gateway: what you see → what it means** (wordings: the ones recorded 2026-12-22 from the gateway's own log and error bodies; the rest, for the cases not provoked, are its source's own strings — `src/main.rs`, `src/config.rs`, `src/admin.rs`, `src/proxy.rs`):

  | You see | It means | Do this |
  |---|---|---|
  | `cannot listen on <listen address>:24681: … Address already in use` at startup (today `0.0.0.0:24681`) | another gateway holds the port | `ss -ltnp \| grep ':24681 '`, stop that pid, `systemctl --user restart llm-gateway` |
  | a startup error naming a field of `config.toml` (`unknown field …`, a duplicate, `… is not an ip:port`, `TOML parse error … invalid type: map, expected a sequence`) | a typo in the gateway's config — every table refuses unknown keys, and a nickname with dots must be quoted | fix the named line — the gateway refuses the whole file at startup, nothing half-loads (pre-build copy, while it lasts: `/tmp/opencode/gw-plan/config.toml.orig`) |
  | `INFO provider 'zai': env var ZAI_API_KEY is not set (a vault key can be used instead)` at startup | the provider has no key in the vault (the unit does not inherit a shell's exports) | `cd ~/github/ngeran/llm-gateway && GATEWAY_MASTER_KEY_FILE=~/.config/secrets/llm-gateway-master.key ./target/release/llm-gateway vault-add <provider> config.toml`, then `systemctl --user restart llm-gateway` |
  | `WARN GATEWAY_ADMIN_TOKEN is not set: the dashboard and key onboarding are switched off` | `~/.config/secrets/llm_gateway_admin_token` is missing | restore the file (mode 600); the models work without it |
  | `WARN no GATEWAY_MASTER_KEY: the key vault is OFF (environment-variable keys still work)` | `~/.config/secrets/llm-gateway-master.key` is missing, so the vault stays off | the start script does not start without it: `umask 077; ./target/release/llm-gateway gen-master-key > ~/.config/secrets/llm-gateway-master.key` |
  | `WARN key 'opencode' may use every model (its allow-list has "*")` | the pass may ask for any nickname | nothing, or list the nicknames in that key's `models` |
  | `401` `missing API key (Authorization: Bearer ... or x-api-key)` / `invalid key` | no pass sent, or a pass whose hash is not under `[[keys]]` | in OpenCode `echo "${GATEWAY_KEY:+set}"` (the file must exist, then a new shell); by curl, the pass against the `hash` line in `config.toml` |
  | `400` `model 'glm-5.4' has no provider that speaks the openai format` | asked through the wrong door | `gateway` is the OpenAI door, `gateway-anthropic` the Anthropic door — `/models` lists each nickname under the right one |
  | `502` `all providers failed: strata …`, and `strata unreachable: error sending request … trying next target` in the log | Strata is down or its `base_url` is wrong; a chain moves on only after a connect error, a 5xx, a 429, a 408 or 600 s without a first byte | `curl 127.0.0.1:8080/v1/models`; the `strata` `base_url` is `http://127.0.0.1:8080/v1` |
  | `401` from Strata (body `authentication_error`) — in OpenCode a failed `strata` request | Strata is exposed (`programs.strata.host` is not `127.0.0.1`) and the request carried no key or a stale one; once a key is in the launch presets, every request needs it, loopback included | OpenCode: `settings.apiKey = "{env:LOCAL_STRATA_API_KEY}"` in `opencode.jsonc`, then a new shell (`echo "${LOCAL_STRATA_API_KEY:+set}"`; the file is `~/.config/secrets/strata_api_key`). The `llm-gateway`: the same key under its `strata` and `strata_anthropic` providers (`vault-add`, done 2026-12-26). By curl: `curl -s -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $LOCAL_STRATA_API_KEY" 127.0.0.1:8080/v1/models` answers `200` |
  | `403` `this key may not use that model` from the gateway | the pass's `models` list does not include that nickname — by design for a limited pass (XAOS) | use a nickname on the pass's list; for your own pass list it under `[[keys]]` in the gateway's `config.toml` |
  | `502` `all providers failed: zai …`, and in the log `provider 'zai' answered 401 and the gateway has no key for it (…)` | the provider's key is missing from the vault (`vault-list config.toml` with `GATEWAY_MASTER_KEY_FILE` set) or was revoked | `vault-add` it again, then `systemctl --user restart llm-gateway` |
  | an upstream `400` / `Unknown Model` passed through | a nickname maps to an id the provider does not know | the id against `GET <upstream>/models`, then `config.toml` |
  | `429` with `Retry-After` | the LAST target's rate limit, passed through | wait |
  | two `finished` lines for one request in the activity log, the second with `error=Some("connection closed before the answer finished")` | OpenCode closes the stream as soon as it has the answer; the first line carries the usage | nothing |
  | `opencode models` shows no `gateway/` line | the config is not applied | `omni-apply`; `readlink -f ~/.config/opencode/opencode.json` is the new store path |
  | `gateway/*` is listed, every call says connection refused | the gateway unit is not running | `systemctl --user status llm-gateway`, then `systemctl --user start llm-gateway`; the direct providers keep working meanwhile |
  | dashboard `admin is off: set the GATEWAY_ADMIN_TOKEN environment variable` / `wrong admin token` / `too many wrong admin tokens; retry after Ns` | no token set / another word / five wrong tokens within 60 s, shut until the window is over | `~/.config/secrets/llm_gateway_admin_token` must exist (the start script reads it); paste its value as the token; wait a minute after the lockout |

---

## 5. Agent Pipeline, Permissions, Privacy & Context Controls

- **Global context controls (`opencode.json`):**
  - `update = "disable"`.
  - `plugins = [ "@tarquinen/opencode-dcp@3.2.1" ]` (pinned; never float `@latest`).
  - `compaction.auto = true`.
  - `tool_output = { max_lines = 600; max_bytes = 32768; }`.
- **V2 `permissions` precedence rule:** `permissions` is an ordered array of `{ action, resource, effect }` rules evaluated in order (**last match wins**); agent rules are appended after global rules. Put broad defaults (`"*"`) first and specific allows/asks/denies after.
- **Global `permissions`:** `edit`, `webfetch`, `websearch` = `ask`; `context7_*` = `deny`; `shell` defaults `*` = `ask`, allows read-only git (including `git -C * {status,diff,log,show} *`) / `ls` / `rg` / `just check|test` / `nix flake check` / `nixos-rebuild dry-build`, explicitly asks on `git push` / `rm` (plus trailing mutating-git guards so `git -C <repo> commit ...` never slips past a `git -C *` wildcard), and denies `nixos-rebuild switch`.
- **Agents (`agents.*`):**
  - `plan` (`zai-gateway/glm-5.4`, `steps = 24`, `system = "{file:./prompts/plan.txt}"`): read-only except `PLAN.md` / `**/PLAN.md` (and OpenCode V2 Plan mode `/home/nikos/.opencode/plan`), read-only shell allowlist including `git -C * {status,diff,log,show} *` + trailing mutating-git denies, `webfetch = "allow"`, `context7_* = "allow"`.
  - `build` (`zai-gateway/glm-5.4`, `system = "{file:./prompts/build.txt}"`): inherits global permissions + `context7_* = "allow"`.
  - `explore` (`zai-gateway/glm-5.3-flash`, `steps = 16`): read-only codebase search subagent (`skill: *` denied so it does not pay the `<available_skills>` prompt cost on every spawn).
  - `title` (`zai-gateway/glm-5.3-flash`): session title generation (replaces deprecated `small_model`).
  - `reviewer` (`agents/reviewer.md`, V2 frontmatter: `mode: subagent`, `zai-gateway/glm-5.3-flash`, `request.body.temperature: 0.1`, `steps: 12`): read-only diff reviewer against `PLAN.md`, denies `skill: *`, allows `git -C * {diff,status,log,show} *` + trailing mutating-git denies.
- **Slash commands:** `/plan` (`commands/plan.md`), `/ship` (`commands/ship.md`), `/impeccable` (unmanaged `commands/impeccable.md`).
- **Private / zero-cloud repos (`local-only.opencode.json`):**
  To lock a sensitive repo strictly to local models (blocking Z.ai / cloud providers for main sessions, `plan`, `build`, `explore`, `reviewer`, `title`, `summary`, and `compaction`):
  ```bash
  mkdir -p .opencode && cp ~/.config/opencode/local-only.opencode.json .opencode/opencode.json
  ```
  The template uses V2 `policies` (`provider.use`: deny `*`, allow `strata` & `ollama`) and pins `model` plus all 8 agents to `strata/qwen4-35b-a3b-ud-q4_k_xl`.

---

## 6. MCP Servers

- **Schema rule:** `mcp` MUST stay at the **top level** of `opencode.json` (sibling of `providers`, never nested under `providers`), using V2 `mcp.servers.<name>` with `disabled: true | false`.
- **Global local MCP servers:**
  1. `context7`: `["${pkgs.nodejs}/bin/npx", "-y", "@upstash/context7-mcp"]` (`disabled = false`, gated by `context7_*` deny globally and allow on `plan`/`build` so schemas are omitted from other agents).
  2. `sequential-thinking`: `["${pkgs.nodejs}/bin/npx", "-y", "@modelcontextprotocol/server-sequential-thinking"]` (**`disabled = true` globally** — avoids npx startup and schema overhead when reasoning models already think natively).
  3. `junos`: `["junos-mcp"]` (**`disabled = true` globally** — read-only lab MCP built by `modules/apps/junos-mcp/default.nix`; disabled globally so non-network sessions do not spawn `junos-mcp` or load its 6 tool schemas).
- **Per-project opt-in rule (full entry required):** OpenCode's V2 MCP config plugin replaces each server entry wholesale per config file (`servers.set(name, server)`), not via partial merge. To re-enable `junos` in a network repo's `<repo>/.opencode/opencode.json`, include `type` and `command`:
  ```json
  {
    "$schema": "https://opencode.ai/config.json",
    "mcp": {
      "servers": {
        "junos": {
          "type": "local",
          "command": ["junos-mcp"],
          "disabled": false
        }
      }
    }
  }
  ```
- **Heavy / niche MCP servers (e.g., `rust-anything mcp`):** Keep out of global `opencode.json` to avoid loading 30+ unused tool schemas in every session. Enable per-project in `<repo>/.opencode/opencode.json` when actively running a migration.

---

## 7. Skills & Rolling Plugins Layout

- **Hand-maintained skills (`agent-skills` flake input = `ngeran/agent-skills`, clone `~/github/ngeran/agent-skills`):** `nixos`, `astro`, `quickshell`, `python`, `design-catalog`, `diagrams` (plus the six Claude Code workflow skills in `modules/apps/claude.nix`). The same repo backs up every other installed skill and `install.sh` links it on the non-Nix machines.
- **Flake-pinned skill (`inputs.rust-anything`):** `rust-anything` — version-locked to the installed `rust-anything` binary.
- **Rolling-main repos (`~/github/ai-plugins/`):**
  - `TokenEconomizer` → symlinked into `~/.config/opencode/plugins/tokeneconomizer.ts`.
  - `awesome-design-md` → brand `DESIGN.md` catalog referenced by the `design-catalog` skill (hands off to `impeccable`).
  - `fireworks-tech-graph` → `skills/fireworks-tech-graph` symlinked into `~/.config/opencode/skills/fireworks-tech-graph`; invoked via the Nix-wrapped `fireworks-tech-graph` CLI (`cairosvg` + `pillow` + `librsvg`).
- **User-level third-party skills (`~/.agents/skills/`, not in the flake):** installed with the skills CLI — `npx skills add <owner/repo> -g -a opencode -y --skill <names…>`; `-a opencode -g` targets `~/.agents/skills/` itself, so no extra symlinks — and recorded in `~/.agents/.skill-lock.json`, the live inventory (what follows is a snapshot). OpenCode discovers the dir as a compat path (after `~/.claude/skills`, before `~/.config/opencode/skills`) and reloads skills live: no rebuild, no restart. Snapshot 2026-12-29, 22 skills from four sources: `JuliusBrussee/caveman` — `caveman`, `caveman-commit`, `caveman-compress`, `caveman-help`, `caveman-review`, `investigate-first`, `lean-build`, `megacave`, `migration`, `safe-refactor`, `surgical-patch`, `ultracave`; `archify.si` — `archify`, `archify-pr`; `vercel-labs/skills` — `find-skills`; `mattpocock/skills` — `code-review`, `codebase-design`, `diagnosing-bugs`, `grilling`, `grill-me`, `tdd`, `writing-for-agents`.
  - Invoke with `@<name>` (`@grill-me`, never `/grill-me`). `grill-me` is manual-only (`disable-model-invocation: true`): outside the model's list, no per-step cost.
  - The `mattpocock` set inside this pipeline: `tdd` tests only at the seams an approved `PLAN.md` step names, and `code-review` takes the spec from that plan (`AGENTS.md`). Do not run `setup-matt-pocock-skills`, `triage`, `to-spec` or `to-tickets` here: they add an issue-tracker process layer that competes with the `PLAN.md` ledger and the `plan`/`build`/`reviewer` agents.
  - `diagnosing-bugs` has the agent show captured artifacts (HAR files, traces, logs) and redact secrets only after they are seen (Snyk W007, high): scrub or pre-redact HAR files and production logs before a diagnosis session, and prefer env-var-based loops.
  - Cost (2026-12-29): the six model-invoked `mattpocock` descriptions are 475 tokens per step — `code-review` 132, `codebase-design` 95, `diagnosing-bugs` 68, `grilling` 64, `tdd` 60, `writing-for-agents` 56.

---

## 8. Update Mechanisms & Maintenance Recipes

| Component | How to Update |
|---|---|
| **OpenCode binary (`v2.6.6`)** | Bump tag in `flake.nix` (`inputs.opencode`), run `nix flake update opencode`, update `rev` and `hash` in `modules/apps/opencode.nix` (`hash` = that tag's `nix/hashes.json` → `nodeModules.x86_64-linux`), run the 5-step gate, close opencode sessions and back up `~/.local/share/opencode`, then `omni-apply`. |
| **Tag-pinned flake CLI (`rust-anything`)** | Checked every 30 min by `artcraft-check.timer` → Quickshell **SOFTWARE** popup (1-click **UPDATE**) or `artcraft-upgrade`. Never duplicate `github:<owner>/<repo>/` in `flake.nix` comments (`artcraft-upgrade.sh` requires exactly 1 match). |
| **Rolling-main AI plugins (`~/github/ai-plugins/*`)** | Run `ai-plugins-update` (fast-forward pulls clean repos, skips dirty trees, prints commit summary; no rebuild needed). |
| **Nixpkgs tools (`d2`, `librsvg`, `cairosvg`, `pillow`, `nodejs`, `nixfmt`, `shfmt`)** | `omni-update` (or targeted `nix flake update nixpkgs` + gate + `omni-apply`). |
| **Add a hand-maintained skill** | In `~/github/ngeran/agent-skills`: create `skills/<name>/SKILL.md` (YAML frontmatter `name` + one-line `description`), add its `provenance.json` entry, run `node tools/inventory.mjs`, commit, then `nix flake update agent-skills` in `~/.omni-nix` (push to keep the GitHub backup current), add `xdg.configFile."opencode/skills/<name>/SKILL.md".source = "${inputs.agent-skills}/skills/<name>/SKILL.md";` in `modules/apps/opencode.nix` only when Nix must serve it too (otherwise `install.sh` links it), run gate, `omni-apply`. |
| **Add a flake-pinned skill** | Add `xdg.configFile."opencode/skills/<name>".source = "${inputs.<name>}/skills/<name>";` in `modules/apps/opencode.nix`. |
| **Add a rolling git-cloned skill** | Clone into `~/github/ai-plugins/<repo>` and link via `config.lib.file.mkOutOfStoreSymlink` in `modules/apps/opencode.nix`. |
| **Third-party skills (`~/.agents/skills/*`)** | `npx skills check` (what is behind), then `npx skills update <names…>`; add with `npx skills add <owner/repo> -g -a opencode -y --skill <names…>`; remove with `npx skills remove <names…>`. No rebuild and no restart — OpenCode reloads skills live, the bar's SKILLS tab at its next poll (30 s). Back up the whole `~/.agents/` directory (`CLEAN-INSTALL.md` §1, §6). |
