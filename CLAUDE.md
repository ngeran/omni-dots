# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A NixOS + Home Manager **flake** that defines a single machine, `nixos-btw` (x86_64-linux, NixOS 26.11, AMD Ryzen CPU + NVIDIA GPU desktop). It installs the OS, packages, services, **ingests application configs** (fastfetch, tmux, hypr), and seeds theme files — but the actual desktop shell is **not** here.

**Two-repo split — understand this before editing:**
- `~/.omni-nix/` (this repo → **`github.com/ngeran/omni-dots`**) — the Nix flake. Declares system + home config, installs Quickshell as a package, and ingests app configs.
- `~/.config/quickshell/` (→ **`github.com/ngeran/velocity`**) — a separate git repo holding the QML desktop shell (bar, settings dashboard, login screen). It has its own `CLAUDE.md` and `MEMORY.md`. **Edit QML there, not here.**

**Why quickshell stays a separate repo (do NOT fold it into this flake):** it's actively edited in place (edit → Quickshell hot-reloads), and `~/.config/quickshell/` is a *hybrid* directory — static QML + an HM-managed seed (`stylix-palette.json`) + files Quickshell writes at runtime (`theme-active.json`, `wallpaper-config.json`, …). A read-only store symlink would break the dev loop and those writes. This flake only installs the `quickshell` package and bridges the theme seed into that dir.

`README.md` is accurate and documents the config-ingestion workflow + fresh-machine bootstrap — keep it in sync when you change the ingestion pattern.

## Build & deploy

```bash
omni-apply      # alias (defined in home/default.nix): sudo nixos-rebuild switch --flake ~/.omni-nix/#$(cat /etc/hostname) --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1"
omni-update     # alias (home/default.nix): nix flake update of ALL inputs, then the same switch (same override).
```

`omni-update` is the sledgehammer: it moves every input at once (nixpkgs included) and switches with no check in between. To update one input, run `nix flake update <input>` and go through the checks below.

- **Flakes evaluate from the git index.** A new or modified `.nix` file — or anything under `configs/` — is invisible to the build until `git add`-ed. This is the #1 cause of "my change did nothing."
- **The home directory is NOT a git repository.** It once was, and it leaked an entire browser profile to GitHub (committed `~/.config/chromium/` → cookies, passwords). It was abandoned. **Always scope git to a specific repo** (`git -C ~/.omni-nix …`), never bare `git …` from `~`. Never commit cache, browser profiles, shell history, or `~/.config/chromium` / `~/.cache`.
- **velocity is an input, and inputs come from the lock.** `~/.config/quickshell` is the `velocity` input. Nix serves a locked `git+file` input from the commit in `flake.lock` and never reads its working tree. That is why `omni-apply`, `omni-update` and checks 2–3 pass `--override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1"`: it reads velocity's tracked + staged files (`git -C ~/.config/quickshell add <changed files>`; no commit needed) and is never written to the lock. Without the flag a velocity change passes every check and never reaches the system (2026-12-06).
- **The check, run after every step, in this order.** The builder runs 1–5 and then stops; `omni-apply` and the commit are the user's.
  1. `git -C ~/.omni-nix add <changed files>` — nothing below sees a file that is not staged.
  2. `nix flake check --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1"` (from the repo root) — evaluation; must end with `all checks passed!`.
  3. `mkdir -p /tmp/opencode/<task> && nix build --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1" .#nixosConfigurations.nixos-btw.config.system.build.toplevel -L -o /tmp/opencode/<task>/result` — the whole system, built without sudo, nothing switched.
  4. The closure diff — what the change really adds and removes:
     ```bash
     cd /tmp/opencode/<task> && nix path-info -r /tmp/opencode/<task>/result | sort > new && nix path-info -r /run/current-system | sort > old
     comm -13 old new   # added
     comm -23 old new   # removed
     ```
     Give `result` its full path: a bare `result` is read as a flake reference and fails with `cannot find flake 'flake:result'`.
  5. The `reviewer` subagent on `git -C ~/.omni-nix diff --cached`.
- Rollback: `sudo nixos-rebuild switch --rollback`. `nixos-rebuild dry-activate` still works as a no-switch activation test.

## File map

Where things are, so nobody has to rediscover it. Paths are real (checked 2026-12-05 with `/tmp/opencode/ledger-prune/check-map.sh`); the *why* is in the sections below.

| I want to add or change… | Edit |
|---|---|
| a system package or service | the matching file in `modules/`; a new file must be imported in `hosts/desktop/default.nix` |
| a dev or AI/agent CLI | `modules/apps/dev-tools.nix`, or one file per CLI in `modules/apps/ai-tools/` (imported by `dev-tools.nix`) |
| a user-level package | the `home.packages` list of the matching home module (`modules/apps/essentials.nix`, `programming.nix`, …); a new module is imported in `home/default.nix` |
| anything in the editor | `modules/apps/nixvim/default.nix` — one file: plugins, LSP, keymaps, theme bridge |
| an ingested app config | `configs/` + `home/dotfiles.nix`; the workflow is in `README.md` |
| a flake input | `flake.nix` `inputs`, then `nix flake update <input>` |
| a project template | `templates/` + a `templates.<name>` block in `flake.nix` + a row in `DEV-ENVIRONMENTS.md` |
| the `omni-*` aliases | `home/default.nix` |

| File | Job |
|---|---|
| `flake.nix` | inputs, `templates.*`, the one `nixosConfigurations.nixos-btw` |
| `flake.lock` | pinned input revisions |
| `core/default.nix` | base system: bootloader, timezone, networking, nix settings, the `nikos` user, `stateVersion` |
| `hosts/desktop/default.nix` | wiring hub for everything system-level; Hyprland, XDG portals, nix-ld, mounts |
| `hosts/desktop/hardware-configuration.nix` | generated — hands off |
| `home/default.nix` | wiring hub for everything user-level; the `omni-*` aliases |
| `home/apps.nix` | cursor, GTK/Qt theme, dark mode |
| `home/artcraft/` | ArtCraft apps pinned in `versions.json`; `artcraft-check` / `artcraft-upgrade` (also bumps the `rust-anything` flake tag) |
| `home/chromium.nix` | Chromium + its flags |
| `home/devshell.nix` | direnv + nix-direnv (project shells) |
| `home/dotfiles.nix` | deploys `configs/` into `~/.config` |
| `home/git.nix` | git identity (`~/.config/git/config`) |
| `home/hypridle.nix` | hypridle as a systemd user unit |
| `home/llm-gateway.nix` | llm-gateway as a systemd user unit (started from boot; keys stay in the gateway's own vault); the LAN door for local LLM traffic — client port 24681 opened in `hosts/desktop/default.nix`, dashboard on loopback |
| `home/quickshell.nix` | the quickshell package |
| `home/stylix.nix` | the Stylix palette seed for Quickshell |
| `home/velocity.nix` | imports the Velocity HM module from `~/.config/quickshell` |
| `home/strata.nix` | Strata (user-installed LLM engine): the `strata` wrapper + `programs.strata` — bind address and port, and the API key anything wider than loopback requires, patched into Strata's launch presets at activation |
| `home/unsloth.nix` | Unsloth Studio (the fine-tuning web UI, user-installed by its own installer): the `unsloth-studio` launcher (+ `gpu-check`), the `unsloth-studio-install` helper and the app-menu entry — `programs.unsloth-studio` (home dir, port, `hfHome`); on demand, loopback, no unit |
| `modules/apps/essentials.nix` | Z.ai gateway env, `configure-claude`, theme-seed activation scripts, Starship prompt |
| `modules/apps/programming.nix` | cross-project foundations — no language toolchains, those live in project shells; `HF_HOME` = `/mnt/INLAND-500GB/hugging_face` (the Hugging Face cache for `hf`, Studio and any project shell without its own) |
| `modules/apps/nixvim/default.nix` | the whole Neovim config |
| `modules/apps/video-editing.nix` | DaVinci Resolve + Blender |
| `modules/apps/claude.nix` | Claude Code + its six workflow skills, linked from the `agent-skills` input |
| `modules/apps/opencode.nix` | OpenCode: providers, MCP servers, `ai-plugins-update`, config/prompts/agents/commands + `CONFIGURATION.md` deployed from `configs/opencode/`, six skills from the `agent-skills` input |
| the local `llm-gateway` wiring (keys, providers, start command, troubleshooting) | `configs/opencode/CONFIGURATION.md` §2 + §4. The gateway itself (`~/github/ngeran/llm-gateway`) is a separate repo: this flake starts it (`home/llm-gateway.nix`, a systemd user unit; the binary is built by hand there), OpenCode points at `127.0.0.1:24681` |
| `modules/apps/junos-mcp/` | read-only Junos MCP server (`default.nix` + `server.py`) |
| `modules/apps/rust-anything.nix` | rust-anything, from its tag-pinned upstream flake (tag bumped by `artcraft-upgrade`) |
| `modules/apps/diagrams.nix` | `d2`, `librsvg`, and Nix-wrapped `fireworks-tech-graph` CLI (`cairosvg` + `pillow`) |
| `modules/audio.nix` · `bluetooth.nix` · `fonts.nix` · `ssh.nix` | what the names say |
| `modules/ghost-drive.nix` | suppresses the MSI monitor's fake 22 KB USB disk |
| `modules/greetd.nix` | tuigreet → `start-hyprland` |
| `modules/matugen.nix` · `stylix.nix` | runtime / build-time wallpaper → palette (see the theming pipeline) |
| `modules/nvidiagpu-compute.nix` · `ollama.nix` | NVIDIA driver + CUDA / Ollama on demand |
| `modules/pwnagotchi.nix` · `serial-access.nix` | USB-gadget ethernet host side / uaccess on the serial devices |
| `modules/vpn.nix` · `vnc.nix` | WireGuard + Tailscale / TigerVNC viewer — for the Velocity bar plugins |
| `modules/apps/desktop-apps.nix` | desktop applications |
| `modules/apps/dev-tools.nix` · `ai-tools/` | dev tools; one file per dev CLI (jq, yq, uv, tmux, git-delta, docker-compose, websocat, `hf`) |
| `modules/apps/file-manager.nix` · `virtualization.nix` · `wallpaper-engine.nix` | Thunar / libvirt + docker / animated wallpapers |
| `modules/apps/imagemagick.nix` · `ghostscript.nix` · `sniffnet.nix` · `hashcat.nix` · `netwatch.nix` | what the names say |
| `configs/` | `fastfetch/`, `tmux/` (whole dir, read-only), `hypr/` (per file, dir stays writable), `opencode/` (skills live in the `agent-skills` input) |
| `templates/` | project starters: python, react, hugo, astro, llm, rust, dev (the default) |
| `wallpaper.jpg` | the Stylix palette source |
| `README.md` · `DEV-ENVIRONMENTS.md` · `CLEAN-INSTALL.md` | ingestion workflow + bootstrap / direnv + templates guide / wipe-and-reinstall walkthrough |
| `WORKFLOW.md` | older general NixOS guide — where it disagrees with this file, this file wins |
| `PLAN.md` · `docs/plan-archive.md` | live ledger (open items + the plan in progress) / finished plans |

## Architecture: three layers + a module pool

`flake.nix` assembles one `nixosConfigurations.nixos-btw` from three layers. Hardware comes from `nixos-hardware` (`common-cpu-amd` + `common-pc-ssd`) for CPU/SSD. The **GPU is not a nixos-hardware module**: NVIDIA RTX 5080 (Blackwell) + CUDA is configured entirely in `modules/nvidiagpu-compute.nix` (open kernel modules ≥570, modesetting, NVDEC) — driver/kernel/tools only; the Ollama service lives in `modules/ollama.nix`. It migrated from an AMD RX 7600 (ROCm); the old `amdgpu-compute.nix` is gone.

1. **`core/default.nix`** — base system imported at the flake top level: bootloader, timezone, networking, nix settings (flakes + auto-optimise + weekly GC), the `nikos` user, `system.stateVersion`.
2. **`hosts/desktop/`** — this machine's hardware + compositor layer. `hosts/desktop/default.nix` is the wiring hub: it imports `hardware-configuration.nix` (generated, mostly hands-off) plus the **system-level** modules, and sets up Hyprland, XDG portals, nix-ld, and mount points. **Add a new system service/module by importing it here.**
3. **`home/`** — Home Manager config for user `nikos`. `home/default.nix` is the wiring hub: it imports the home-level siblings (`apps.nix`, `quickshell.nix`, `artcraft/`, `velocity.nix`, `hypridle.nix`, `llm-gateway.nix`, `chromium.nix`, `strata.nix`, `unsloth.nix`, `stylix.nix`, `git.nix`, `dotfiles.nix`, `devshell.nix`) and the home modules under `modules/apps/` (`essentials.nix`, `programming.nix`, `nixvim/default.nix`, `video-editing.nix`, `claude.nix`, `opencode.nix`, `junos-mcp`, `rust-anything.nix`, `diagrams.nix`). **Add a new user-space module by importing it here.**

**`modules/`** — shared pool, split by which layer consumes them:
- System modules (imported in `hosts/desktop/default.nix`): `audio.nix` (PipeWire+WirePlumber), `bluetooth.nix`, `nvidiagpu-compute.nix` (NVIDIA driver/CUDA only), `ollama.nix` (on-demand local LLM — CUDA, models on `/mnt/INLAND-500GB`), `ghost-drive.nix` (usb-storage quirk that kills the MSI monitor's fake 22 KB disk), `apps/virtualization.nix` (libvirt+docker), `greetd.nix` (tuigreet → `start-hyprland`), `apps/file-manager.nix` (Thunar), `stylix.nix`, `matugen.nix`, `fonts.nix`, `ssh.nix`, `apps/desktop-apps.nix`, `apps/dev-tools.nix` (which also imports `apps/ai-tools/` — one file per AI/agent-dev CLI: jq, yq, uv, tmux, git-delta, docker-compose, websocat, `hf` — the Hugging Face Hub CLI, downloads into the HF cache), plus the smaller ones (`apps/wallpaper-engine.nix`, `apps/imagemagick.nix`, `apps/ghostscript.nix`, `apps/sniffnet.nix`, `apps/hashcat.nix`, `apps/netwatch.nix`, `pwnagotchi.nix`, `serial-access.nix`) and `inputs.velocity.nixosModules` (velocity-lock's PAM service).

**Home-level modules (siblings under `home/`):**
- `apps.nix` — cursor (`home.pointerCursor`, Bibata), GTK theme/icon-theme/cursor-theme, Qt platform theme, and dark mode (`dconf org/gnome/desktop/interface color-scheme = prefer-dark`). *Previously listed as orphaned — it is now imported and is what fixed cursor/icons/dark-mode.*
- `git.nix` — git identity via `programs.git.settings`. HM owns `~/.config/git/config` as a read-only store symlink, so **`git config --global` fails by design** ("Read-only file system"). Edit `home/git.nix` and rebuild instead.
- `dotfiles.nix` — the ingested-configs hub (see below).
- `stylix.nix` / `quickshell.nix` — theme seed bridge / installs the quickshell package.
- `hypridle.nix` — owns the hypridle package + its supervised systemd user unit (started explicitly by `configs/hypr/environment.lua`; NO Install section — see the file header). **Never** start hypridle as a bare `&` process again: unsupervised, and a `cp -n` cache copy would go stale.
- `llm-gateway.nix` — starts the user's `llm-gateway` as a supervised systemd user unit (up from boot). The gateway is built by hand in its own repo; the start script only points at the master key file and reads the admin token file — no provider, no key. Since 2026-12-26 it is also the LAN door for local LLM traffic: its `config.toml` sets `listen = "0.0.0.0:24681"` (port opened in `hosts/desktop/default.nix`) and `admin_listen = "127.0.0.1:8081"`, so the dashboard stays on loopback; other devices use a visitor pass of their own.
- `chromium.nix` — `programs.chromium` with keyring (`gnome-libsecret`), NVDEC (`VaapiVideoDecodeLinuxGL`) and native-Wayland (`ozone-platform-hint=auto`) flags. The hyprlock PAM service and gnome-keyring (auto-unlocked at greetd login via PAM) live in `hosts/desktop/default.nix`.
- `strata.nix` — `programs.strata` for the user-installed Strata engine: the `strata` wrapper (prepends `/run/opengl-driver/lib`) and the launch-preset access rule. `host` (default `127.0.0.1`) becomes Strata's `access`/`listen` (`local` for loopback, `lan` for `0.0.0.0`, `address` for one IPv4 literal) and `port` becomes its port; anything but loopback requires the API key `~/.config/secrets/strata_api_key`. The `applyStrataAccess` activation writes address, port and key into every `~/.config/strata/launch-presets/*.json` (atomic, mode 600, never fails the switch) — the presets cannot be `home.file` because Strata rewrites them itself on every launch. The firewall port is the system half: `hosts/desktop/default.nix` reads `programs.strata` and opens `port` while Strata is exposed. A change applies at the next `strata launch`, never to the running server. Strata stays on loopback by default — `llm-gateway` is the only door onto the LAN and every app or device uses a gateway pass.
- `unsloth.nix` — `programs.unsloth-studio` for Unsloth Studio, the fine-tuning web UI the official installer puts under `~/.local/share/unsloth-studio` (the same split as Strata: the flake owns the entry points, the installer owns the payload — its own uv, Python 3.13, the CUDA torch wheels; never a torch from nixpkgs). Three entry points: `unsloth-studio` (the launcher — sources the installer's `share/studio.conf`, sets `UNSLOTH_STUDIO_HOME`, `UNSLOTH_LLAMA_CPP_PATH`, `TRITON_LIBCUDA_PATH`, the driver + `libstdc++` + openssl on `LD_LIBRARY_PATH` (opened by name: the venv's CUDA wheels, and the prebuilt engines at run time), `HF_TOKEN` from `~/.config/secrets/hf_token`, a scoped `cc` + `make` for Triton JIT, `SSL_CERT_FILE` (the venv's uv-built Python finds no CA bundle on NixOS), `bubblewrap` for the sandbox around Studio's agent tool calls, then `unsloth studio -p <port>`; `unsloth-studio gpu-check` runs `templates/llm/scripts/gpu_check.py` with the venv's Python), `unsloth-studio-install` (runs `https://unsloth.ai/install.sh` as the user with `UNSLOTH_STUDIO_HOME` — the installer's env-override mode: no rc-file edit, no vendor `.desktop` — `UNSLOTH_SKIP_AUTOSTART=1`, `SSL_CERT_FILE` too (the prebuilt llama.cpp, whisper.cpp and audio.cpp are downloaded by the venv's Python), the same `LD_LIBRARY_PATH` (their preflight — `ldd`, a `--help` launch — and their run time need `libcuda`, `libstdc++` and openssl, which NixOS exposes nowhere globally), and it adds no cmake or compiler to PATH, so the installer takes the prebuilt llama.cpp as long as nothing global provides one), and a `makeDesktopItem` that opens ghostty on the launcher and keeps the window open. Before the install the launcher exits 127 with the hint. It runs on demand, on loopback (`programs.unsloth-studio.port`, 8888); no unit starts it. The installer is the user's, run after `omni-apply` (re-running it, or `unsloth-studio update`, is the repair path; `unsloth-studio verify-install` checks the install); models go to the session's `HF_HOME` — `/mnt/INLAND-500GB/hugging_face` on this machine (`modules/apps/programming.nix`) — or, when a session has none, to `hfHome` (the same path); the launcher never overrides an inherited value. The code path for when the UI is not enough is the `#llm` template (`templates/llm`).

## Ingested application configs (`configs/` + `home/dotfiles.nix`)

fastfetch, tmux, and hypr configs are version-controlled by **ingesting** them: checked-in trees under `configs/` deployed to `~/.config/<app>` by `home/dotfiles.nix` via `xdg.configFile`. They become **read-only Nix-store symlinks** — edit the file under `configs/` and rebuild; never edit `~/.config/<app>` directly.

**Two cases — get this right or you break runtime writes:**
- **Static config dir** (fastfetch, tmux — tmux's live theme file lives in `~/.cache/theme/tmux.conf`, not its config dir) → whole-dir source: `xdg.configFile."<app>".source = ../configs/<app>;`
- **Dir written to at runtime** (hypr — Quickshell writes `~/.config/hypr/quickshell-colors.conf` on theme changes) → deploy **per-file** (see the `hyprStaticFiles` list + `builtins.listToAttrs` pattern in `dotfiles.nix`) so `~/.config/hypr/` stays a real, writable directory; leave `quickshell-colors.conf` unmanaged. A whole-dir source would make the dir read-only and silently break the writes — same class of bug as `colors.json` below.

The full add-a-config workflow (copy → wire → dry-activate → `omni-apply` → verify → clean `.backup` → commit/push) is in `README.md` → "Tracking a new config file/folder".

## The theming pipeline (most non-obvious part)

Wallpaper → color palette → live desktop theme flows through three files across two repos. Do not collapse these into one — each is a specific read/write boundary:

1. **`modules/stylix.nix`** — [Stylix](https://stylix.danth.me/) generates a base16 palette **at build time** from `wallpaper.jpg`, in **palette-only mode** (`autoEnable = false`) so it does NOT theme apps itself (that would fight Quickshell's live theming). This is the **cold-boot seed** of a *hybrid*: **matugen** (`modules/matugen.nix`, from the channel — 26.11 ships 4.2.0 with a working `image` subcommand) is the **runtime** generator Quickshell runs on the live wallpaper for instant palettes with **no rebuild**. `qs-apply-wallpaper` (here) is the rebuild *fallback*; matugen is primary.
2. **`home/stylix.nix`** — bridges Stylix's palette into a **read-only seed** at `~/.config/quickshell/stylix-palette.json` (a `home.file` symlink into the nix store). This is a SEED only — regenerated every rebuild from the current wallpaper.
3. **`~/.cache/theme/colors.json`** — the **live, writable** theme channel. The Quickshell settings process writes it **atomically** (tmp + rename) on every theme change; the bar watches it via FileView. Seeded once (only if absent) by activation scripts in `modules/apps/essentials.nix` (`seedThemeColors`, plus `seedHyprlockColors` for the lock screen's `~/.config/hypr/quickshell-colors.conf`).

**Why colors.json is an activation script and not `home.file`:** `home.file` symlinks the target read-only into the nix store, which silently broke live theme switching (the settings process's write failed, so the file never changed and the bar's FileView never fired). Keep colors.json writable — never convert it to `home.file`.

**Changing the wallpaper:** matugen generates a new palette from the live wallpaper **instantly at runtime** (no rebuild) — the primary path (dashboard toggle "Auto-theme from wallpaper"). The legacy rebuild path — `qs-apply-wallpaper <image>` (system package from `modules/stylix.nix`) copies the image into the flake tree as `wallpaper.jpg` and rebuilds so Stylix regenerates the seed — is a fallback (`fallbackToRebuild`, off by default). When that fallback runs, the dashboard invokes it via `pkexec` under a **passwordless polkit rule** (for `wheel`, in `modules/stylix.nix`) — no GUI prompt and no sudoers entry; the rule itself needs one manual `sudo nixos-rebuild switch` to land. Paths inside are hardcoded to `/home/nikos` because pkexec runs as root.

## Secrets pattern

Secrets are **out of tree** at `~/.config/secrets/` (gitignored). They are injected at activation time, never committed.

- **Claude Code / z.ai gateway** is the canonical example. The flake routes Claude Code through a **z.ai Anthropic-compatible gateway** (`ANTHROPIC_BASE_URL = https://api.z.ai/api/anthropic`), with models remapped (`glm-4.7`, `glm-5.2[1m]`). `ANTHROPIC_AUTH_TOKEN` is read from `~/.config/secrets/zai_key` and written into `~/.claude/settings.json` by the `configure-claude` activation script in `modules/apps/essentials.nix`. **OpenCode shares the same file**: `modules/apps/opencode.nix` declares the direct `zai-gateway` provider (`glm-5.4`, `glm-5.3`, `glm-5.3-flash`) with `apiKey = "{env:ZAI_API_KEY}"` and exports that var at shell startup from the same `zai_key` — one location for every Z.ai key reference; no literal key may appear in any tracked `.nix` file.
  - OpenCode also defines the global **plan → build → reviewer** pipeline. Its prompt/agent/command files live under `configs/opencode/` and are deployed per-file into `~/.config/opencode/` by `modules/apps/opencode.nix`; Context7 tools are denied globally and enabled only for the `plan`/`build` agents; `@tarquinen/opencode-dcp` (pinned) does runtime context pruning. Edit the files under `configs/opencode/`, never the read-only deployed copies.
- **The local `llm-gateway` (the user's own Rust proxy, `~/github/ngeran/llm-gateway` — a separate repo) is started by this flake, not built by it.** `home/llm-gateway.nix` runs it as a supervised systemd user unit (up from boot: lingering is on) whose store-path start script only points at the master key file and reads the admin token file — the provider keys sit in the gateway's own vault, and nothing here names a provider. Rebuild the binary by hand in its repo, then `systemctl --user restart llm-gateway`. OpenCode points at it (`127.0.0.1:24681`) through the `gateway` and `gateway-anthropic` providers in `modules/apps/opencode.nix`. Two more secrets follow the same export pattern: `~/.config/secrets/llm_gateway_key` → `GATEWAY_KEY` (the visitor pass, exported by `programs.bash.initExtra`, guarded by the file's existence) and `~/.config/secrets/llm_gateway_admin_token` (read by the start script). Strata's key follows the same export pattern: `~/.config/secrets/strata_api_key` → `LOCAL_STRATA_API_KEY`, made by `applyStrataAccess` (`home/strata.nix`) the first time `programs.strata.host` is not `127.0.0.1` and written into every Strata launch preset; the name stays out of `STRATA_*` because that namespace is Strata's own (its server reads `STRATA_API_KEY`). The same key sits in the `llm-gateway`'s vault (its `strata` and `strata_anthropic` providers); XAOS, an app on another LAN device, holds a gateway pass of its own (`~/.config/secrets/llm_gateway_key_xaos`, `[[keys]]` name `xaos`, local models only). The provider rules and the troubleshooting table live in `configs/opencode/CONFIGURATION.md` (§2, §4), and what is still open sits in `PLAN.md` under "Open items carried over".
- **Do not manage `~/.claude/settings.json` with `home.file`.** It collides with the activation script: each switch would leave a real file that home-manager then tries to back up, and the accumulating `.backup` files eventually block switches ("would be clobbered"). The activation script is the sole writer. `programming.nix` sets `ANTHROPIC_AUTH_TOKEN_FILE` as an env fallback instead.

When adding a new secret: store the raw value in `~/.config/secrets/<name>`, read it from an activation script (`lib.hm.dag.entryAfter ["writeBoundary"]`), and never reference the literal in a tracked `.nix` file.

## Hardware specifics baked into the config

- **NVIDIA RTX 5080 (Blackwell, GB203):** needs **open** kernel modules — proprietary modules have NO GB20x support at all — on driver ≥570. `modules/nvidiagpu-compute.nix` sets `hardware.nvidia.open = true` + `package = nvidiaPackages.stable` (the channel's production driver — 620.73.04 on 26.11), `modesetting.enable = true`, and the Wayland-required `nvidia_drm.modeset=1` (+ `fbdev=1` for a working TTY framebuffer). Video decode goes through `nvidia-vaapi-driver` (NVDEC) with `LIBVA_DRIVER_NAME=nvidia` + `NVD_BACKEND=direct`. Ollama uses `ollama-cuda`. (Migrated from an AMD RX 7600 / ROCm — the old `gfx` override + `ollama-rocm` are gone.)
- **AMD Ryzen 7 7700X (Zen 4):** `amd_pstate=active` kernel param (`hosts/desktop/default.nix`) selects the modern P-State EPP driver.
- **Wi-Fi/Bluetooth:** Realtek RTL8922AE (Wi-Fi 7) — driven by `rtw89_8922ae`, which **auto-loads** (no force-load; the old `mt7922` force-load was removed — that name never existed in-kernel and errored every boot). `btusb` autosuspend is disabled in `modules/bluetooth.nix` to stop the ~20 s controller re-setup storm on reconnect.
- **Mounts** (`hosts/desktop/default.nix`): `/mnt/INLAND-500GB` and `/mnt/WD_BLACK-500GB` (both ext4), plus bind mounts mapping nvim state dirs onto `/persist` for persistence across reboots.

## Version pins & gotchas

- nixpkgs tracks **nixos-26.11**. There is ONE nixpkgs (2026-11-29): the old `nixpkgs-unstable` (Hyprland + its portal, opencode, matugen) and `nixpkgs-davinci` pins were dropped when 26.11 caught up to their versions, so those apps now follow the channel and cannot drift. home-manager and stylix moved to `release-26.11` (2026-12-06, the day their branches appeared). nixvim uses `main`. Its nixpkgs release-version check is disabled (`version.enableNixpkgsReleaseCheck = false`) and `nixpkgs.source` is pinned to the flake input to silence `follows` warnings — see `modules/apps/nixvim/default.nix`. Live exception (2026-12-06; last bumped 2026-12-20): opencode is built from UPSTREAM's source pin (`anomalyco/opencode` — `sst/opencode` until the repo moved — tag v2.6.6, nixpkgs follows ours; its flake `packages` output is bypassed — the module calls the tag's `nix/*.nix` itself so `rev` and the node_modules hash stay pinned in this tree; upstream's hash reproduces since 2.6.6) because the channel still ships 2.3.0 and unstable 2.5.1 — drop the pin when the channel catches up (same cleanup as 2026-11-29). The tag's build is headless: no embedded Web UI.
- `home-manager` uses `useGlobalPkgs` + `useUserPackages`, with `backupFileExtension = "backup"` (conflicting home files get `.backup` suffixes instead of blocking the switch). When you ingest a new config, HM moves the existing live `~/.config/<app>` to `<app>.backup` on first deploy — remove it after verifying the symlink.
- **On-demand heavy daemons:** `ollama` (CUDA) and `libvirtd` do **not** auto-start at boot — each has `systemd.services.<name>.wantedBy = lib.mkForce [ ]`. Bring one up when you need it: `sudo systemctl start {ollama|libvirtd}` (libvirtd also socket-activates on first virt-manager use). **Docker DOES still start at boot** by choice (it used to be required by the old k8s registry container; starting it is cheap and expected). Deliberate — these are heavyweight and not used every session.
- `wallpaper.jpg` is a large binary (~6.8 MB) committed directly to the repo and is the Stylix palette source. Edit by replacing the file, not by editing in place. (It feeds Stylix at build time; live wallpaper changes go through matugen, not this file.)
