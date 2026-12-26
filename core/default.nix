{ config, lib, pkgs, ... }:

{
  # =========================================================================
  # Host platform
  # =========================================================================
  # Replaces the deprecated `system = "x86_64-linux"` argument to
  # nixpkgs.lib.nixosSystem (which emits the "'system' has been renamed to
  # 'stdenv.hostPlatform.system'" evaluation warning). Set once here for every
  # module — this flake defines a single x86_64-linux host.
  nixpkgs.hostPlatform = "x86_64-linux";

  # Bootloader setup
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 10;  # cap EFI entries so /boot can't fill up

  # Silence boot logs so they don't overlap with greetd (tuigreet) on TTY1.
  # Without this, systemd services and kernel messages print [ OK ] status
  # lines OVER the greeter while it is drawing → the classic corrupted TTY.
  # `quiet` suppresses most kernel output; show_status=auto shows systemd
  # status only on failure/slow boot (not every service start).
  boot.kernelParams = [ "quiet" "systemd.show_status=auto" "rd.systemd.show_status=auto" ];
  boot.consoleLogLevel = 3;   # 0=emerg..7=debug; 3 = only errors and above

  # Core Localization
  time.timeZone = "America/New_York";

  # Global Networking Core
  networking.networkmanager.enable = true;

  # 26.11 flipped this default to "loose"; pinned explicitly so a future nixpkgs
  # change cannot silently tighten it. Docker bridges, libvirt NAT and tailscale
  # all route asymmetrically — "strict" would drop their legitimate return traffic.
  networking.firewall.checkReversePath = "loose";

  # =========================================================================
  # Nix Package Manager Settings
  # =========================================================================
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      # From old config: Automatically links identical files in the store to save space
      auto-optimise-store = true;
      # Parallel builds — use all 16 threads of the 7700X (was unset → effectively 1).
      max-jobs = "auto";
      cores = 0;
      # Let nikos's user-level builds (just build, dev shells) use the trusted caches.
      trusted-users = [ "root" "nikos" ];
      # Pre-built binaries for nixvim + other nix-community packages, so omni-apply
      # doesn't compile them from source. cache.nixos.org kept as the primary.
      substituters = [
        "https://cache.nixos.org"
        "https://nix-community.cachix.org"
      ];
      # The nix-community key has to be the one published at https://nix-community.org/cache
      # (checked 2026-12-04). With any other key Nix drops every substitute from that cache
      # with a "not signed by any of the keys" warning per path, then builds or fetches the
      # path itself, so nothing breaks but the cache is never used.
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];

      # Emergency disk valve: if free space on / ever drops below this, the
      # next nix build automatically deletes old garbage instead of filling
      # the disk mid-build. On a ~1 TB disk this should never fire — it exists
      # for runaway builds (CUDA/Ollama closures are tens of GB at a time).
      min-free = "20G";
    };
    
    # Desktop smoothness during builds: run the nix daemon (the worker that
    # does ALL compiling/copying for nixos-rebuild and dev shells) at the
    # LOWEST CPU and I/O priority. The kernel then always schedules the
    # compositor, browser and games first — an `omni-apply` in the background
    # no longer makes the desktop stutter. Builds get slightly slower under
    # load; on an idle 16-thread 7700X you won't notice.
    daemonCPUSchedPolicy = "idle";   # only use CPU that nothing else wants
    daemonIOSchedClass = "idle";     # same for disk I/O

    # From old config: Automates system cleaning.
    # NOTE on the window: `--delete-older-than` also deletes old SYSTEM
    # GENERATIONS — i.e. your rollback points (boot-menu entries / --rollback).
    # 30d means you can always roll back to a system from the last month.
    # Storage cost is small because generations share almost all store paths —
    # only the changed packages accumulate. With ~750 GB free, a short window
    # would save nothing but risk losing the last-known-good system.
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
      persistent = true;             # run missed cycles after downtime (laptop was off)
      randomizedDelaySec = "30min";  # spread the GC load off the exact weekly mark
    };
  };

  # From old config: Required for proprietary drivers and many dev tools
  nixpkgs.config.allowUnfree = true;
  # (powertop is deliberately NOT installed — on an always-on-AC desktop its
  #  aggressive USB/device autosuspend + CPU tweaks fight NVIDIA power
  #  management and can drop USB peripherals.)

  # =========================================================================
  # Journal reliability — keep crash evidence out of the lost-write window
  # =========================================================================
  # journald keeps recent entries in memory and only fsyncs the journal files
  # every 5 minutes (the SyncIntervalSec default). A HARD freeze or power
  # loss silently destroys everything written since the last sync — exactly
  # what happened on 2026-08-17: the machine died in a GPU-induced hard
  # freeze and the journal just stopped, with none of the final kernel/NVIDIA
  # error lines that would have named the culprit. Syncing every 15 s bounds
  # the evidence loss to ~15 s. Cost: one tiny fsync on the NVMe every 15 s.
  # (26.11 removed `services.journald.extraConfig`; the key now goes through
  # `settings.Journal` and lands as the same journald.conf line.)
  services.journald.settings.Journal.SyncIntervalSec = "15s";

  # Journal size cap — backstop against one runaway process filling the disk.
  # 2026-11-01: quickshell's SystemClock DST bug re-armed a 1 ms timer for the
  # whole repeated fall-back hour and wrote ~2.9 million warnings (~1.8 GB) in
  # 60 minutes. The user-level velocity-logcap timer now truncates quickshell's
  # own runtime logs, but nothing bounds the journal, which receives every
  # process's output. 500M holds months of normal desktop noise; 200M for the
  # volatile /run journal is plenty while it exists; 1 month retention keeps
  # history long enough to debug a regression but not forever. Journald only
  # deletes archived files, so the first rotation after activation is what
  # brings the current 1.8 GB down.
  services.journald.settings.Journal.SystemMaxUse = "500M";
  services.journald.settings.Journal.RuntimeMaxUse = "200M";
  services.journald.settings.Journal.MaxRetentionSec = "1month";

  # =========================================================================
  # Performance + stability (desktop, always-on-AC)
  # =========================================================================
  # TCP BBR + fq_codel — better throughput + lower latency than the defaults
  # (cubic / pfifo_fast). Helps big downloads, docker pulls, LAN transfers.
  boot.kernelModules = [ "tcp_bbr" "sch_fq_codel" ];
  boot.kernel.sysctl = {
    "net.ipv4.tcp_congestion_control" = "bbr";
    "net.core.default_qdisc" = "fq_codel";
  };

  # Kill the largest process BEFORE the kernel OOM-killer freezes the whole
  # desktop (e.g. Ollama + a browser + a build maxing RAM). Better a killed tab
  # than a hard reboot.
  services.earlyoom.enable = true;

  # UPower daemon — event-driven battery/power state over DBus (no polling).
  # The quickshell bar's BatteryService uses Quickshell's native UPower client
  # on top of this instead of forking a sysfs-walk shell loop. Desktop today,
  # but this also classifies peripheral batteries (hidpp mouse) correctly and
  # unlocks power-profiles support later without another system change.
  services.upower.enable = true;

  # Compressed-RAM swap (zstd) — the PRIMARY swap, faster than disk. A safety
  # net for memory pressure; uses CPU only when actually swapping. The NixOS
  # zramSwap module gives zram a higher priority than the 4 GB disk swap
  # partition in hardware-configuration.nix (live: zram prio 5 vs disk prio -1),
  # so the disk partition is only touched as last-resort overflow once zram is
  # exhausted — not "no disk swap", but zram-first.
  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  # =========================================================================
  # Global User Definition
  # =========================================================================
  users.users.nikos = {
    isNormalUser = true;
    # Combined groups from current and old config
    extraGroups = [ 
      "wheel"           # Sudo
      "networkmanager"  # WiFi/Ethernet
      "render"          # GPU Compute
      "video"           # GPU Display
      "docker"          # If you use docker
      "libvirtd"        # If you use virtualization
      "dialout"         # USB-serial ports (ttyACM/ttyUSB) — CLI flash tools;
                        # browsers get in via the uaccess rule in modules/serial-access.nix
    ];
    # `tree` lives in home-manager (modules/apps/essentials.nix) — single source.
    # Up from boot, before login: the user's units (llm-gateway among them) start
    # with the machine and survive logout instead of waiting for a login.
    linger = true;
  };

  # Essential System-Wide Packages
  environment.systemPackages = with pkgs; [
    wget
    git
  ];

  # System State Version baseline
  system.stateVersion = "26.05";
}
