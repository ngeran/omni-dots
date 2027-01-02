{
  description = "Omni-Nix: Unified Desktop Architecture";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    # ONE nixpkgs, on purpose (2026-11-29): the channel now ships everything the
    # old extra pins bought us — Hyprland 0.57.2 + its version-coupled portal
    # 1.5.0, opencode 2.3.0, matugen 4.2.0 and davinci-resolve 21.1.2 — so those
    # apps follow the system lock and cannot drift away from it.
    # (One live exception: opencode is built from upstream's source pin until
    # the channel catches up with it — 2.6.6 as of 2026-12-20; see its input
    # below.)

    # History: `nixpkgs-unstable` fed matugen/opencode/davinci/hyprland until
    # 26.11 caught up; a `nixpkgs-davinci` exact rev pinned Resolve 21.1.1
    # while the channel was older (Blackmagic rotated the 21.1 zip — see
    # modules/apps/video-editing.nix); a `nixpkgs-nvidia` rev fed the GPU
    # driver until 26.11 shipped 620.73.04 itself (see
    # modules/nvidiagpu-compute.nix).
    # --- HARDWARE ---
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      # Follow the system nixpkgs: its modules only need lib/options, and an
      # unfollowed pin adds a second lock node that drifts on every update.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- HOME MANAGER ---
    # release-26.11 tracks the running release. It was cut after 26.11 shipped
    # (2026-12-06), so master would now carry 26.12-era changes that this
    # nixpkgs has not caught up with.
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- STYLIX ---
    # Same branch policy as home-manager. Its release-26.11 tip is the very
    # commit we already ran from master, so this is a URL change, not a jump.
    stylix = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # -- NIXVIM --
    nixvim = {
      url = "github:nix-community/nixvim/main"; # main (release-version check is disabled in modules/apps/nixvim/default.nix)
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # -- CLAUDE CODE (AI-powered development assistant) --
    # Claude Code is a terminal-based AI assistant from Anthropic.
    # Provides `claude` command for interactive coding help.
    # Documentation: https://docs.anthropic.com/en/docs/claude-code
    claude-code = {
      url = "github:ryoppippi/nix-claude-code";
      # Use the same nixpkgs version as the rest of the system
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # -- NETWATCH (real-time network diagnostics TUI) --
    # matthart1983/netwatch: Rust+libpcap "htop for your network" — per-process
    # connections, protocol decode (TLS/QUIC/HTTP/DNS), JA4 fingerprinting,
    # C2-beaconing/port-scan detection. Consumed via its UPSTREAM flake (it
    # ships its own buildRustPackage + committed Cargo.lock), pinned to a release
    # tag. NOT in nixpkgs. modules/apps/netwatch.nix cap-wraps the binary with
    # cap_net_raw,cap_bpf,cap_perfmon so the full tool runs without sudo.
    netwatch = {
      url = "github:matthart1983/netwatch/v0.29.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # -- RUST-ANYTHING (behavioral verification harness for Python/Go -> Rust ports) --
    # Consumed via its upstream flake (buildRustPackage + committed Cargo.lock),
    # pinned to a release tag like netwatch. Note: do NOT repeat the
    # github:<owner>/<repo>/ prefix in comments here — artcraft-upgrade.sh
    # requires an exact single match in flake.nix to rewrite the tag safely.
    rust-anything = {
      url = "github:erkamyaman/rust-anything/v6.5.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # -- OPENCODE (AI coding agent CLI) --
    # anomalyco/opencode (sst/opencode until the repo moved): consumed as a
    # SOURCE pin (same pattern as netwatch), tag v2.6.6, nixpkgs follows
    # ours. We do NOT use its `packages` output: modules/apps/opencode.nix
    # calls the tag's own nix/node_modules.nix and nix/opencode.nix against
    # OUR nixpkgs — the same two files that output wraps — so `rev` and the
    # node_modules hash stay pinned in this tree. (2026-12-06, when the pin
    # was v2.4.5, that output's hash did not reproduce and an observed one
    # was used; since v2.6.6 upstream's pinned hash reproduces here.) The
    # tag's build is headless: no embedded Web UI. Why the pin exists: the
    # 26.11 channel AND nixos-unstable still ship 2.3.0 and 2.5.1
    # (2026-12-20) while upstream is on 2.6.6. `omni-update` re-resolves
    # this tag; a version bump is the tag here, `nix flake update opencode`,
    # and `rev` + `hash` in the module (configs/opencode/CONFIGURATION.md
    # §8). When the channel catches up, drop the pin like the 2026-11-29
    # cleanup above.
    opencode = {
      url = "github:anomalyco/opencode/v2.6.6";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # -- VELOCITY (the quickshell bar/settings rice) --
    # The live config dir IS its own flake: HM module (tools, fonts, cliphist
    # unit, keybinds single source) + NixOS module (velocity-lock PAM).
    # Nix serves this input from the commit pinned in flake.lock; it never
    # reads the working tree, staged or not (Nix 2.35 — a `?dirty=1` on the
    # URL is dropped again the first time the tree is clean and the lock is
    # written). omni-apply, omni-update and the gate commands in CLAUDE.md
    # therefore pass --override-input velocity "git+file:///…?dirty=1":
    # that reads the tracked + STAGED files (`git add` a new file; no commit
    # needed) and is never written to the lock.
    velocity = {
      url = "git+file:///home/nikos/.config/quickshell";
      # Follow the system nixpkgs: the flake only wraps node/git for the bar,
      # and its own nixos-unstable pin otherwise adds a third lock node.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # -- AGENT-SKILLS (the ONE skills repo: opencode + Claude Code + skills CLI) --
    # ngeran/agent-skills, cloned at ~/github/ngeran/agent-skills (its GitHub
    # copy is the backup; the repo's install.sh links the clone on the other
    # machines). A local path like velocity, NOT git+ssh: omni-apply is
    # `sudo nixos-rebuild`, so a locked input that needs a key would be fetched
    # as root, which has none. Not a flake, so `inputs.agent-skills` is the
    # source tree and there is no nixpkgs to follow. modules/apps/opencode.nix
    # and modules/apps/claude.nix link their hand-maintained skills from
    # `skills/<name>` here (the former configs/opencode/skills and
    # configs/claude-skills copies are gone). Nix serves the locked commit, so:
    # edit in the clone, commit, `nix flake update agent-skills`, omni-apply,
    # and push to keep the backup in step with what the system runs.
    agent-skills = {
      url = "git+file:///home/nikos/github/ngeran/agent-skills";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, home-manager, stylix, nixos-hardware, claude-code, ... }@inputs: {
    # =========================================================================
    # PROJECT TEMPLATES — `nix flake init -t ~/.omni-nix#<name>`
    # =========================================================================
    # Per-stack scaffolds. Each ships a devShell (auto-loaded by direnv,
    # home/devshell.nix) PLUS a Nix-built container image and a `justfile`
    # driving build → docker smoke test (`just test`). See templates/<name>/.
    #
    #   #python / #react / #hugo / #astro — purpose-built per stack (Nix image + smoke test)
    #   #dev                      — kitchen-sink devShell only (no image)
    #   #llm                      — GPU fine-tuning devShell only (no image): python + uv, CUDA + Triton wired
    #   #rust                     — Rust devShell only (no image): the toolchain comes from rust-toolchain.toml
    templates.python = {
      path = ./templates/python;
      description = "Python — FastAPI service or plain script (Nix devShell + image)";
    };
    templates.hugo = {
      path = ./templates/hugo;
      description = "Hugo static site → nginx image, just → docker smoke test";
    };
    templates.react = {
      path = ./templates/react;
      description = "React (Vite) static build → nginx image, just → docker smoke test";
    };
    templates.astro = {
      path = ./templates/astro;
      description = "Astro + Tailwind v4 static site → nginx image, just → smoke test / Cloudflare Pages";
    };
    templates.dev = {
      path = ./templates/dev;
      description = "Project devShell — node / python / hugo / tailwind (direnv + nix flake)";
    };
    templates.llm = {
      path = ./templates/llm;
      description = "LLM / GPU fine-tuning devShell — python + uv, CUDA and Triton wired (no image)";
    };
    templates.rust = {
      path = ./templates/rust;
      description = "Rust devShell — toolchain read from rust-toolchain.toml (direnv + nix flake)";
    };
    # Bare `nix flake init -t ~/.omni-nix` still gives the kitchen-sink dev shell.
    templates.default = self.templates.dev;

    nixosConfigurations = {
      # --- MAIN DESKTOP RIG ---
      nixos-btw = nixpkgs.lib.nixosSystem {
        # Externally provide `inputs` to all modules. `_module.args.inputs`
        # (below) is resolved through `config`, which recurses infinitely if a
        # module uses `inputs` in its `imports` (e.g. hosts/desktop/default.nix
        # importing inputs.velocity.nixosModules.default).
        specialArgs = { inherit inputs; };
        modules = [
          nixos-hardware.nixosModules.common-cpu-amd
          nixos-hardware.nixosModules.common-pc-ssd

          ./core                          # Core systems settings
          ./hosts/desktop                 # Desktop hardware & graphic layer

          stylix.nixosModules.stylix      # Wallpaper -> palette generator

          { _module.args.inputs = inputs; }

          home-manager.nixosModules.home-manager {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
              users.nikos = import ./home/default.nix;
              backupFileExtension = "backup";
            };
          }
        ];
      };
    };
  };
}
