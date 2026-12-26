{ inputs, config, lib, pkgs, ... }:

let
  # Strata's address is a Home Manager setting (programs.strata,
  # home/strata.nix); the firewall is its one system-level consequence.
  strata = config.home-manager.users.nikos.programs.strata;
  # llm-gateway's client door — the same number as `listen` in its config.toml
  # (~/github/ngeran/llm-gateway); change both together.
  gatewayPort = 24681;
in

{
  imports = [
    ./hardware-configuration.nix
    inputs.velocity.nixosModules.default # velocity-lock's PAM service — the flake owns it now (P3)
    ../../modules/audio.nix
    ../../modules/bluetooth.nix
    ../../modules/nvidiagpu-compute.nix  # NVIDIA RTX 5080 + CUDA (was amdgpu-compute.nix)
    ../../modules/ollama.nix             # local LLM (CUDA) — Qwen2.5-Coder-32B tuned for 16 GB VRAM
    ../../modules/ghost-drive.nix        # suppress MSI monitor's broken 22 KB virtual USB storage (kills sda I/O spam)
    ../../modules/apps/virtualization.nix
    ../../modules/greetd.nix
    ../../modules/apps/file-manager.nix
    ../../modules/stylix.nix
    ../../modules/matugen.nix        # runtime wallpaper→palette generator (hybrid with stylix)
    ../../modules/fonts.nix
    ../../modules/apps/desktop-apps.nix
    ../../modules/apps/wallpaper-engine.nix  # animated wallpapers (mpvpaper) — driven by Quickshell's WallpaperService
    ../../modules/apps/dev-tools.nix
    ../../modules/apps/imagemagick.nix
    ../../modules/apps/ghostscript.nix
    ../../modules/apps/sniffnet.nix    # network traffic monitor (cap-wrapped, runs unprivileged)
    ../../modules/apps/hashcat.nix     # GPU password cracker (CUDA backend wrapped for the RTX 5080)
    ../../modules/apps/netwatch.nix    # network diagnostics TUI (eBPF/cap-wrapped, runs unprivileged)
    ../../modules/pwnagotchi.nix       # USB OTG gadget ethernet + avahi/mDNS host-side for the pwni
    ../../modules/serial-access.nix    # uaccess ACL on ttyACM/ttyUSB — browser firmware flashers (Web Serial)
    ../../modules/ssh.nix
    ../../modules/vpn.nix              # WireGuard (NM) + Tailscale for the velocity bar's nikos.wireguard plugin
    ../../modules/vnc.nix              # TigerVNC viewer for the velocity bar's nikos.vnc plugin
  ];

  networking.hostName = "nixos-btw";

  # =========================================================================
  # Animated wallpapers — the module above is imported but opt-in.
  # =========================================================================
  # Without this switch the engine daemon/binary never exist, and Quickshell's
  # WallpaperService has NO video backend: the live library
  # (~/Pictures/Live-Wallpapers, all mp4) silently falls back to awww, which
  # cannot decode video. Integrated mode (autostart = false, the default):
  # the daemon only keeps mpvpaper instances alive; WallpaperService drives
  # every `set`/`pause`/`resume` over the wallpaper-engine CLI.
  services.wallpaperEngine.enable = true;

  # Tailscale daemon + operator access for the bar's WireGuard/Tailscale
  # plugin (see modules/vpn.nix). WireGuard itself is NM connections only.
  services.velocityVpn.enable = true;

  # TigerVNC client for the bar's VNC plugin (see modules/vnc.nix): puts
  # vncviewer + vncpasswd on the system PATH.
  services.velocityVnc.enable = true;

  # =========================================================================
  # Local LLM traffic: llm-gateway is the LAN door, Strata stays on loopback
  # =========================================================================
  # Strata (the user-installed local LLM engine) binds 127.0.0.1:8080 until
  # programs.strata.host in home/strata.nix names a wider address. That is a
  # Home Manager option, so this is the one place a system module reads a home
  # option. exposed, port and openFirewall come from option defaults in
  # home/strata.nix (home/default.nix sets only `enable`) and nothing there
  # reads the firewall, so the read cannot loop.
  #
  # llm-gateway (home/llm-gateway.nix) is the only door onto the LAN: it alone
  # holds Strata's key, and every app or device uses a visitor pass. Its client
  # port is opened here. The address it listens on is its own config.toml's
  # business (~/github/ngeran/llm-gateway); its dashboard and admin routes
  # stay on loopback (admin_listen, 127.0.0.1:8081) and are not opened.
  networking.firewall.allowedTCPPorts =
    [ gatewayPort ]
    ++ lib.optionals (strata.exposed && strata.openFirewall) [ strata.port ];

  # =========================================================================
  # ArtCraft creative suite (photocraft / vectorcraft / pdfcraft)
  # =========================================================================
  # The apps and their update lifecycle live in the Home Manager module
  # home/artcraft/default.nix (versions.json + artcraft-check/upgrade).
  # This host half only provides the privileged rebuild entry point the
  # Quickshell plugin calls: a FIXED nixos-rebuild command, no user args.
  environment.etc."artcraft-switch".source = pkgs.writeScript "artcraft-switch" ''
    #!${pkgs.runtimeShell}
    # Fixed on purpose: artcraft-upgrade runs this via `sudo -n`.
    exec /run/current-system/sw/bin/nixos-rebuild switch --flake /home/nikos/.omni-nix#nixos-btw
  '';
  security.sudo.extraRules = [
    {
      users = [ "nikos" ];
      commands = [
        {
          command = "/etc/artcraft-switch";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # =========================================================================
  # Boot speed — stop waiting for the network at boot
  # =========================================================================
  # `systemd-analyze blame` showed NetworkManager-wait-online.service eating
  # 14.5 s of the ~18 s userspace boot: it blocks boot completion until EVERY
  # interface (Wi-Fi + Ethernet) reports "online". Nothing on this machine
  # needs the network before the desktop appears — the heavyweight daemons
  # (ollama, libvirtd) are on-demand, and docker clients tolerate the daemon
  # coming up on its own. This removes the
  # service from network-online.target's wants, so boot no longer waits on
  # link state. The network still comes up in the background exactly as
  # before; NM itself is untouched.
  systemd.services.NetworkManager-wait-online.wantedBy = lib.mkForce [ ];
  # ===== KERNEL — latest stable (7.3.6 on this channel) =====
  # History: we used to track linuxPackages_latest, then on 2026-08-21 an
  # update bumped it to 7.2, which the then-current NVIDIA open module
  # (595.71.05) could not compile against (missing `#include <string.h>`
  # under 7.2's headers). We pinned 7.1; on 2026-09-12 the channel REMOVED
  # linux 7.1 (end-of-life upstream) and the build broke again, so the
  # 26.11 upgrade initially stayed on `linuxPackages` (the 6.18 LTS default).
  #
  # Unlocked again on 2026-11-29: this channel ships driver 620.73.04, and
  # its open module compiles against 7.3.6 (verified by building
  # `nvidia-kernel-modules-620.73.04-7.3.6`). `linuxPackages_latest` is
  # preferred over a pinned `linux_7_3` because a pinned series gets
  # EOL-removed and breaks the build — exactly what happened with 7.1.
  #
  # After an `omni-update` that moves the kernel major (7.4+), re-check the
  # module: the failure mode is a kernel-module build error, so the switch
  # aborts and the running system is untouched.
  boot.kernelPackages = pkgs.linuxPackages_latest;
  # Modern AMD P-State EPP driver (Zen 4) — better frequency scaling than acpi-cpufreq.
  # Concatenated with core's + NVIDIA's kernelParams.
  boot.kernelParams = [ "amd_pstate=active" ];

  # =========================================================================
  # Storage Configurations
  # =========================================================================
  fileSystems."/mnt/INLAND-500GB" = {
    device = "UUID=e3fbe232-e469-489f-a4fb-72369b790171";
    fsType = "ext4";
    options = [ "defaults" "nofail" ];
  };

  fileSystems."/mnt/WD_BLACK-500GB" = {
    device = "UUID=f5f52fbd-5857-45a5-8cee-5776b5b39894";
    fsType = "ext4";
    options = [ "defaults" "nofail" ];
  };

  # Native Kernel Bind Mounts for Neovim Persistence
  # Maps your volatile home space cleanly to your persistent storage block
  fileSystems."/home/nikos/.local/share/nvim" = {
    device = "/persist/home/nikos/.local/share/nvim";
    fsType = "none";
    options = [ "bind" "noauto" "x-systemd.automount" ];
  };

  fileSystems."/home/nikos/.local/state/nvim" = {
    device = "/persist/home/nikos/.local/state/nvim";
    fsType = "none";
    options = [ "bind" "noauto" "x-systemd.automount" ];
  };

  systemd.tmpfiles.rules = [
      "d /persist/home/nikos                       0755 nikos users -"
      "d /persist/home/nikos/.local                0755 nikos users -"
      "d /persist/home/nikos/.local/state          0755 nikos users -"
      "d /persist/home/nikos/.local/state/nvim     0755 nikos users -"
      "d /persist/home/nikos/.local/share          0755 nikos users -"
      "d /persist/home/nikos/.local/share/nvim     0755 nikos users -"
    ];

  # =========================================================================
  # Compositor Environment
  # =========================================================================
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    # 0.57.2, straight from the channel (2026-11-29: the unstable lock that
    # used to carry it was dropped — 26.11 ships the same 0.57.2, so the
    # compositor no longer needs a second nixpkgs). Why 0.57.x:
    # its start-hyprland wrapper now HANDLES signal-terminated children
    # instead of leaving a dead VT — exactly the 2026-11-23 black-screen mode
    # (Hyprland SIGABRT after Xid 175, greeter never came back) — and init no
    # longer grabs realtime scheduling (crashes under RT-scheduling load,
    # fixed in 0.57.2).
    # portalPackage moves WITH the compositor: xdg-desktop-portal-hyprland is
    # version-coupled to it (screencast sharing breaks on mismatch), so both
    # come from the same package set — here, the system channel.
    package = pkgs.hyprland;
    portalPackage = pkgs.xdg-desktop-portal-hyprland;
  };

  # Modern way to handle Portals
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = [ "hyprland" "gtk" ];
  };

  # =========================================================================
  # Screen Locking (hyprlock) — MUST be enabled via this module, not a package
  # =========================================================================
  # hyprlock authenticates your password through Linux-PAM. Installing the
  # `hyprlock` PACKAGE alone does not create /etc/pam.d/hyprlock, so PAM falls
  # back to /etc/pam.d/other, which on NixOS DENIES everything — the screen
  # locks and NO password can ever unlock it (lockout until you switch to a
  # TTY and kill the process). Enabling the NixOS module installs hyprlock AND
  # wires the PAM service. This is why `hyprlock` was removed from
  # modules/apps/desktop-apps.nix — one source of truth (the module installs
  # the package itself).
  programs.hyprlock.enable = true;

  # The line above silently switches on the NixOS hypridle module too (nixpkgs
  # hyprlock.nix sets services.hypridle.enable = true), which installs the
  # UPSTREAM unit in graphical-session.target.wants — a SECOND start path for a
  # daemon that home/hypridle.nix already starts from environment.lua, after the
  # session environment is imported. Hyprland 0.57 starts that target and its
  # own `import-environment` as two concurrent spawns, so the target's start is
  # NOT ordered after the import: a daemon it starts can run without
  # HYPRLAND_INSTANCE_SIGNATURE, and hypridle's screen-off/wake `hyprctl` calls
  # then fail silently (the race that broke the bar's workspace dots,
  # 2026-12-06). Off: one daemon, one unit, one start path. The module was also
  # the only source of the unit's PATH — home/hypridle.nix owns that now.
  # mkForce because the module defines the flag plainly. hyprlock itself is
  # unaffected: its PAM service and package come from programs.hyprlock.
  services.hypridle.enable = lib.mkForce false;
  # The disabled module also put the package on the system PATH; keep that, so
  # this change touches ONLY the daemon's start path and no caller loses the
  # binary. (system-path still gets a new store path — the entry moves in the
  # list — and polkit restarts on every system-path change anyway, exactly as
  # on any switch that adds or removes a system package.)
  environment.systemPackages = [ pkgs.hypridle ];

  # velocity-lock's PAM service moved to the velocity flake's NixOS module
  # (imported at the top of this file — inputs.velocity.nixosModules.default,
  # P3). Same lockout logic as hyprlock above: the package/script alone wires
  # nothing, and PAM would fall back to /etc/pam.d/other (DENY all).
  # bin/velocity-lock refuses to lock while the service file is missing, so a
  # stale profile cannot wedge the session.

  # =========================================================================
  # Secrets — gnome-keyring, unlocked automatically at login
  # =========================================================================
  # Without a keyring daemon, Chromium silently falls back to storing saved
  # passwords in PLAINTEXT inside ~/.config/chromium. Enabling gnome-keyring
  # gives apps (Chromium via the gnome-libsecret flag in home/chromium.nix,
  # seahorse, network secrets) an encrypted store on disk, held in memory
  # after unlock.
  #
  # The PAM piece comes for free: NixOS's greetd module defaults
  # security.pam.services.greetd.enableGnomeKeyring to this same switch, so
  # the keyring unlocks with your login password at the tuigreet prompt —
  # no extra prompt after login.
  services.gnome.gnome-keyring.enable = true;

  # NOTE: user groups live in ONE place — core/default.nix (users.users.nikos).
  # A second extraGroups list here used to re-add networkmanager/render/video;
  # NixOS merges lists, so it was harmless but misleading (two places to check
  # when auditing permissions). Removed — edit groups in core only.

  # Enable unpatched dynamic binaries to run seamlessly
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    # Add any common missing shared libraries here if needed later
    stdenv.cc.cc
    zlib
  ];

 }
