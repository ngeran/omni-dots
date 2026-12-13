{ inputs, config, pkgs, ... }:

{
  imports = [

  # --- NIXVIM ---
  inputs.nixvim.homeModules.nixvim
     
    ./apps.nix
    ./quickshell.nix
    ./artcraft                  # ★ ArtCraft apps + update check (versions.json)
    ./velocity.nix              # ★ the quickshell rice — HM module from the velocity flake (P3)
    ./hypridle.nix              # ★ idle daemon as a supervised systemd user unit
    ./chromium.nix              # ★ browser with keyring + NVDEC + native-Wayland flags
    ./stylix.nix
    ./git.nix
    ./dotfiles.nix
    ./devshell.nix              # ★ direnv + nix-direnv (per-project dev shells)
    ../modules/apps/essentials.nix
    ../modules/apps/programming.nix
    ../modules/apps/nixvim/default.nix
    ../modules/apps/video-editing.nix
    ../modules/apps/claude.nix
    ../modules/apps/opencode.nix    # ★ opencode CLI — model ladder + free MCP servers
    ../modules/apps/junos-mcp       # ★ read-only Junos MCP server (FastMCP + PyEZ)
    ../modules/apps/mddog.nix       # ★ mddog — Markdown rendered as the real page in Ghostty (upstream flake, tag-pinned)
    ../modules/apps/rust-anything.nix # ★ rust-anything — verified Python/Go -> Rust port harness (upstream flake, tag-pinned)
    ../modules/apps/diagrams.nix      # ★ d2 + librsvg + Nix-wrapped fireworks-tech-graph CLI
  ];

  programs.artcraft = {
    enable = true;
    versionsPath = "/home/nikos/.omni-nix/home/artcraft/versions.json";
    flakeRoot = "/home/nikos/.omni-nix";
  };

  home.username = "nikos";
  home.homeDirectory = "/home/nikos";

  # ── Strata LLM engine (user-installed, outside Nix) ─────────────────────────
  # Strata is installed by its own installer under ~/.local/share/strata (not
  # the Nix store), so no package pulls it in and `strata update` stays
  # user-managed across rebuilds. Its bundled CUDA runtime (`libcudart.so.13`)
  # loads `libcuda.so.1` by name at runtime, which on NixOS lives only under
  # `/run/opengl-driver/lib` (not on nix-ld's search path). Wrap the binary
  # instead of putting ~/.local/share/strata/bin on home.sessionPath:
  # - home.sessionPath sits ahead of the HM profile and would shadow a wrapper;
  # - scoping LD_LIBRARY_PATH to this wrapper avoids shadowing driver libs for
  #   every other app in the session.
  home.packages = [
    (pkgs.writeShellApplication {
      name = "strata";
      text = ''
        bin="${config.home.homeDirectory}/.local/share/strata/bin/strata"
        if [ ! -x "$bin" ]; then
          echo "strata: not installed at $bin" >&2
          exit 127
        fi
        case ":''${LD_LIBRARY_PATH:-}:" in
          *:/run/opengl-driver/lib:*) ;;
          *) export LD_LIBRARY_PATH="/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" ;;
        esac
        exec "$bin" "$@"
      '';
    })
  ];

  # Enable the standalone `home-manager` CLI so you can run `home-manager switch`
  # directly. The flake still owns activation via nixos-rebuild (omni-apply).
  programs.home-manager.enable = true;

  programs.bash = {
    enable = true;
    shellAliases = {
      btw = "echo I use nixos btw";
      # Rebuild from the EXACT locked inputs — this never pulls anything new.
      # The host is derived from /etc/hostname, NOT hardcoded (the flake used
      # to define a second host, dell3440 — removed 2026-10-31).
      # One exception, on purpose: velocity (the quickshell rice) is read from
      # its WORKING TREE — tracked + staged files — not from the commit pinned
      # in flake.lock. Nix 2.35 serves a locked git+file input from the lock
      # and never looks at the working tree, so a velocity change passed every
      # check and never reached the system (2026-12-06, bar start path). The
      # override is per command, pulls nothing, and is never written to the
      # lock. The gate commands in CLAUDE.md carry the same flag.
      omni-apply = "sudo nixos-rebuild switch --flake ~/.omni-nix/#$(cat /etc/hostname) --override-input velocity \"git+file:///home/nikos/.config/quickshell?dirty=1\"";
      # Update everything, MANUALLY, when you decide (~monthly is plenty).
      # Moves flake.lock to the latest commit of each input branch
      # (nixos-26.11, nixos-hardware master, nixvim main, ...) and rebuilds.
      # Afterwards, commit flake.lock so the repo records what you run.
      # Rollback if an update misbehaves:
      #   sudo nixos-rebuild switch --rollback   (or older entry in boot menu)
      # Bisect a bad update per-input:
      #   nix flake lock --update-input <name>   (e.g. nixpkgs, nixvim)
      # Same velocity override as omni-apply, so both aliases deploy the
      # same velocity: the update re-pins velocity only when its tree is
      # clean, and the switch still builds the working tree.
      omni-update = "nix flake update --flake ~/.omni-nix/ && sudo nixos-rebuild switch --flake ~/.omni-nix/#$(cat /etc/hostname) --override-input velocity \"git+file:///home/nikos/.config/quickshell?dirty=1\"";
    };
  };

  home.stateVersion = "26.05";
}
