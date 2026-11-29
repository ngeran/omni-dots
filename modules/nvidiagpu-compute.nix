# =========================================================================
# NVIDIA GPU + CUDA compute  (replaces modules/amdgpu-compute.nix)
# =========================================================================
# Migrated AMD RX 7600 XT (ROCm) → NVIDIA RTX 5080 Blackwell (CUDA).
# Driver/kernel/tools only — the Ollama service lives in modules/ollama.nix
# (still CUDA, still on this GPU; split out for model-specific tuning).
#
# The 5080 (Blackwell GB203) needs driver >= 570 with OPEN kernel modules —
# proprietary modules have NO Blackwell support at all (not just "not recommended").
# The driver is the channel's production branch (26.11 ships 620.73.04) — no
# beta driver needed.
# Don't hardcode the exact version here; verify what's actually resolved with:
#   nix eval --raw .#nixosConfigurations.<host>.config.hardware.nvidia.package.version
#
# Hyprland-on-NVIDIA requirements baked in:
#   • hardware.nvidia.modesetting.enable = true     — REQUIRED for Wayland
#   • boot.kernelParams "nvidia_drm.modeset=1"      — REQUIRED for Wayland
#   • open kernel modules                            — MANDATORY on Blackwell (≥570)
#
# NOTE: requires nixpkgs.config.allowUnfree = true (nvidia driver, nvidia-settings,
# and ollama-cuda are all unfree) — set this in flake.nix / configuration.nix if
# it isn't already set globally.
#
# GPU driver swaps load at BOOT — after `omni-apply`, REBOOT:
#     omni-apply && systemctl reboot
# (If the graphical session is unusable, run omni-apply from a TTY: Ctrl+Alt+F2.)
# =========================================================================
{ config, pkgs, ... }:

{
  # =========================================================================
  # 1. Kernel modules + params — NVIDIA on Wayland REQUIRES nvidia_drm.modeset=1
  # =========================================================================
  boot.initrd.kernelModules = [ "nvidia" "nvidia_modeset" "nvidia_uvm" "nvidia_drm" ];
  boot.kernelParams = [
    "nvidia_drm.modeset=1"   # REQUIRED for Hyprland/Wayland
    "nvidia_drm.fbdev=1"     # working framebuffer console on the TTY
  ];

  # =========================================================================
  # 2. Graphics pipeline + NVIDIA driver
  # =========================================================================
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      nvidia-vaapi-driver   # VA-API → NVDEC bridge (browsers, mpv, ffmpeg decode)
    ];
  };

  # NVIDIA has no native VA-API on Linux — apps need to be told to use the
  # bridge above, and to prefer the faster direct-rendering backend over EGL.
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
  };

  # NixOS gate: `videoDrivers = [ "nvidia" ]` is the TRIGGER that adds the NVIDIA
  # kernel module to the tree + wires libglvnd/OpenGL. Without it the initrd build
  # dies with "modprobe: FATAL: Module nvidia not found". It does NOT start X —
  # xserver stays disabled; we're pure-Wayland via greetd. This just registers
  # the driver so `boot.initrd.kernelModules` (below/above) can resolve `nvidia`.
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    # Match the driver to the running kernel (boot.kernelPackages = pkgs.linuxPackages —
    # the channel default; see the KERNEL block in hosts/desktop/default.nix for why).
    #
    # The channel's production driver, no override. 26.11 ships 620.73.04 — the
    # same release this machine ran from a pinned `nixpkgs-nvidia` input between
    # 2026-11-23 and 2026-11-29, so the 26.11 upgrade deleted the pin and the
    # override together (see flake.nix).
    #
    # History, in case the card acts up again. Xid 69 (GPU channel error on the
    # compositor's channel; identical Hyprland coredumps 2026-11-03 and
    # 2026-11-08, mouse-stutter prodrome each time) hit on 26.05's frozen
    # 595.71.05. A pin of 595.112.07 (2026-11-08) ran 15 clean days, then the
    # 2026-11-23 boot black-screened with Xid 175 (10s GSP RPC timeout → Xid 154
    # "GPU Reset Required" → Hyprland SIGABRT in initEGL → black screen WITH
    # signal; full story in that boot's journal / coredumpctl). 595.112.07 is
    # the FINAL R595 point release, so the pin moved to R620 production
    # 620.73.04 (R620 replaced R595 as production on 2026-11-04; new GSP
    # firmware build). Xid history on this card — 154 (Jul, RTD3) → 79 (Aug,
    # bus) → 69 (Nov, 595.71.05) → 175 (Nov, 595.112.07) — says each driver hop
    # reshuffles the failure mode; R620 is the one lever left.
    #
    # If a newer driver is ever needed before the channel has it: the kernel
    # package set re-instantiates nvidia-x11 FROM SOURCE in its own scope
    # (linux-kernels.nix: `nvidiaPackages = dontRecurseIntoAttrs (lib.makeExtensible (_: callPackage
    # ../os-specific/linux/nvidia-x11 { }))`), so overriding top-level
    # pkgs.nvidiaPackages never reaches boot.kernelPackages.nvidiaPackages. And a
    # prebuilt unstable package would carry unstable's kernel vermagic and fail
    # to load on our kernel. What worked: a second flake input pinned to an
    # exact rev, instantiated via the kernel set's OWN callPackage —
    #     package = (config.boot.kernelPackages.callPackage
    #       (inputs.<pin> + "/pkgs/os-specific/linux/nvidia-x11") { }).stable;
    # Wrapping that in `boot.kernelPackages.extend` was tried and failed
    # empirically with "attribute 'stable' missing" — avoid re-introducing it.
    # `hardware.nvidia.open = true` below makes the NixOS module load
    # `package.open`, built by the same expression.
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    modesetting.enable = true;     # REQUIRED for Wayland compositors
    open = true;                   # MANDATORY on Blackwell — proprietary modules do not
                                    # support GB20x at all. Do NOT flip this to false to
                                    # troubleshoot; it will break GPU init entirely.
    powerManagement.enable = true; # saves/restores VRAM state across suspend/resume
    nvidiaSettings = true;         # `nvidia-settings` GUI
  };

  # =========================================================================
  # 2b. Disable dynamic (RTD3) GPU power management — fix for Xid 154 freezes
  # =========================================================================
  # On 2026-07-25 the machine hard-froze (no input, hard reset required). The
  # frozen boot's kernel log showed an NVIDIA GSP firmware heartbeat timeout
  # fired from the modesetting idle timer → Xid 154 → full-GPU-reset-required
  # → frozen display:
  #     NVRM: GPU0 _kgspIsHeartbeatTimedOut: Heartbeat timed out ... timeout 5200
  #     NVRM: GPU0 _kgspRpcRecvPoll: LibOS heartbeat timed out
  #     NVRM: Xid (PCI:0000:01:00): 154, GPU recovery action ... 0x1 (GPU Reset Required)
  # The hang originated in IdleTimerProc — the GPU entered a low-power (RTD3)
  # state and the GSP failed to wake cleanly. Disabling dynamic power management
  # is the #1 mitigation for this class of Blackwell-open-module GSP hang. On an
  # always-on-AC desktop the only cost is a little idle GPU wattage.
  #
  # powerManagement.enable above (VRAM save/restore on suspend) is unrelated and
  # stays on — that governs sleep/resume, not idle RTD3.
  #
  # Verify after rebuild:  cat /sys/module/nvidia/parameters/NVreg_DynamicPowerManagement
  # (expect 0x00 / "disabled"). NOTE (driver 595): that sysfs path no longer
  # exists — the authoritative read is now:  grep DynamicPowerManagement
  # /proc/driver/nvidia/params  (confirmed "0" on 2026-08-17, and again "0" on
  # driver 620.73.04 on 2026-11-26). Recheck after every driver change.
  #
  # RECURRENCE 2026-08-17 — twice in one day, and the second one was CAUGHT
  # by the journald SyncIntervalSec=15s hardening (core/default.nix):
  #     NVRM: Xid (PCI:0000:01:00): 79 ... GPU has fallen off the bus.
  # Xid 79 = the GPU dropped off the PCIe BUS — a hardware-layer fault
  # (card / slot / power delivery / link), not a driver setting. Observed
  # trigger: heavy CPU+IO load (`just test` in a project: nix build + docker
  # image load/run) while the GPU idled on display duty; both crashes showed
  # black screen + fans at 100%. Others report the same Xid 79 on RTX 5080s
  # across driver branches 580/595/610 AND Windows (open-gpu-kernel-modules
  # #1151) — i.e. not fixable from this config. The BIOS slot setting ("Auto")
  # was capping the link at PCIe Gen3 x16 despite Gen5 card+board; changed to
  # x16 (unlocked) on 2026-08-17 — verify with `nvidia-smi -q` GPU Link Info
  # (Max should be 5; Current drops to Gen1/2 at idle, that's power saving).
  # Escalation: reproduce the trigger → if Xid 79 recurs, set the slot to
  # Gen4 (known Xid-79 mitigation, ~1% perf cost) → reseat the card + check
  # power cables → RMA the card with the logged Xid lines as evidence.
  # After any crash: journalctl -b -1 -k | grep -iE "xid|nvrm"
  boot.extraModprobeConfig = ''
    options nvidia "NVreg_DynamicPowerManagement=0x00"
  '';

  # =========================================================================
  # 3. System tools — NVIDIA/CUDA introspection
  # =========================================================================
  environment.systemPackages = with pkgs; [
    nvtopPackages.nvidia   # GPU monitor
    clinfo                 # OpenCL info (works via the nvidia OpenCL ICD)
    pciutils               # lspci — confirm the 5080 is seated
    ocl-icd                # ICD loader
  ];
}
