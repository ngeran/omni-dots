# =============================================================================
# Unsloth Studio — launcher wrapper + installer helper (`programs.unsloth-studio`)
# =============================================================================
# Unsloth Studio is the browser UI of Unsloth (local LLM fine-tuning without
# writing code: QLoRA / LoRA / full, DPO, GRPO, export to GGUF). Like Strata,
# it is user-installed under ~/.local/share/unsloth-studio by its OWN
# installer (https://unsloth.ai/install.sh), not by Nix: the venv it makes
# holds a Python, uv's own build, the CUDA torch wheels and Unsloth itself —
# none of which nixpkgs should provide for this (its torch is CPU-only, and
# the rule of templates/llm is "uv, never pip, never nixpkgs torch"). The
# flake owns exactly three things around it:
#
#   1. the `unsloth-studio` launcher (`unsloth-studio` or `unsloth-studio
#      gpu-check`) — the venv's `unsloth studio` behind the environment a
#      NixOS box needs (see below), plus bubblewrap for the sandbox around
#      Studio's agent tool calls;
#   2. `unsloth-studio-install` — the official installer, run by the user
#      after the switch, with the variables that keep it inside its home;
#   3. the app-menu entry (ghostty on the launcher).
#
# What the venv needs on NixOS — the rules of templates/llm/flake.nix, which
# the qwen2.5 project proved on this GPU (2026-12-12):
#   - the CUDA wheels dlopen the driver's `libcuda.so.1` and a `libstdc++.so.6`
#     by name → LD_LIBRARY_PATH with /run/opengl-driver/lib (outside nix-ld's
#     search path) and the nixpkgs libstdc++;
#   - Triton looks for the driver through /sbin/ldconfig, which NixOS does not
#     have → TRITON_LIBCUDA_PATH;
#   - Triton compiles every kernel launcher at run time → a C compiler and
#     make on PATH, scoped to the launcher (the rule of dev-tools.nix: no
#     global toolchains);
#   - the venv's Python is uv's (python-build-standalone): its OpenSSL looks
#     for /etc/ssl/cert.pem, which NixOS does not have, and neither NixOS nor
#     the shell sets SSL_CERT_FILE → SSL_CERT_FILE: the bundle that curl, uv
#     and requests find by themselves (/etc/ssl/certs/ca-certificates.crt).
#     Without it every urllib call fails with CERTIFICATE_VERIFY_FAILED: the
#     first install here (2026-12-28) ended "limited: Unsloth optimized
#     llama.cpp unavailable", exit 1 — the prebuilt engines are downloaded
#     by that Python.
#   Beyond the venv: the prebuilt engines the installer downloads
#   (llama.cpp, whisper.cpp, audio.cpp) are ordinary Linux binaries, and
#   their preflight — `ldd` for llama.cpp, a `--help` launch for the other
#   two — and their run time need the driver's libcuda.so.1, a
#   libstdc++.so.6 and — llama.cpp — libssl.so.3 / libcrypto.so.3, none of
#   which NixOS exposes globally. The preflight inherits the caller's
#   LD_LIBRARY_PATH, so both wrappers put those directories on it — each
#   only when the caller's path does not have it. (The second install here,
#   2026-12-28, ended "limited … unavailable" again on
#   "missing=libstdc++.so.6,libssl.so.3,libcrypto.so.3" → "falling back to
#   source build" → "skipped (cmake not found)".) Verified in the
#   installed package (studio/ in the venv, unsloth 2026.12.17):
#     install_llama_prebuilt.py    binary_env 6359-6378 (the inherited
#                                  LD_LIBRARY_PATH; preflight 6040-6061)
#     install_audio_cpp_prebuilt.py  _loader_env 1122-1131
#     install_whisper_prebuilt.py  _validate_staged_server 736-761
#     backend/utils/prebuilt/child_env.py  scrubs secret-looking names
#                                  only, so the engines Studio spawns at
#                                  run time inherit the variable as well
#
# The environment is scoped to the wrappers on purpose, not put into
# home.sessionVariables / sessionPath: those apply to every app in the
# session and would shadow driver libraries and the profile's binaries.
#
# Verified against the installer's source (unsloth.ai/install.sh, main,
# 9118 lines, 2026-12-28):
#     648-659    with UNSLOTH_STUDIO_HOME set ("env-override mode"): the dir is
#                created, the data dir is $STUDIO_HOME/share, the shim goes to
#                $STUDIO_HOME/bin — and no rc file is edited (8936), no
#                vendor .desktop is written. Both matter here: ~/.bashrc and
#                ~/.profile are read-only store links, and the entry points
#                are Nix's.
#        1027    the venv: $STUDIO_HOME/unsloth_studio (its binary: bin/unsloth)
#   2081-2112    share/studio.conf, which the vendor launcher sources before
#                `exec "$UNSLOTH_EXE" studio -p PORT` (2037): the binary's
#                path, the install id, UNSLOTH_STUDIO_HOME and — when unset —
#                UNSLOTH_LLAMA_CPP_PATH=$STUDIO_HOME/llama.cpp
#   2614-2620    Python: UNSLOTH_PYTHON when given, else 3.13 (3.12 is Intel
#                Macs only) — the venv's Python is always uv's, never nixpkgs'
#   3160-3172    a missing cmake is fine ("using prebuilt llama.cpp … not
#                required to run"); a cmake on PATH instead starts a source
#                build that needs nvcc — which this machine has not (and does
#                not need: the wheels bundle CUDA)
#   3980-4040    a non-astral `uv` on PATH is "foreign": the installer puts
#                astral's pinned uv into $STUDIO_HOME/uv and leaves it alone
# =============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.unsloth-studio;

  # ===========================================================================
  # SECTION: Where the installer puts things
  # ===========================================================================
  venv = "${cfg.studioHome}/unsloth_studio";
  exe = "${venv}/bin/unsloth";
  studioConf = "${cfg.studioHome}/share/studio.conf";
  llamaCpp = "${cfg.studioHome}/llama.cpp";

  # The token file of modules/apps/programming.nix, which exports HF_TOKEN in
  # interactive shells only — a launch from the app menu has none.
  hfTokenFile = "${config.home.homeDirectory}/.config/secrets/hf_token";

  # The three library directories opened by name: the venv's CUDA wheels
  # need the driver's libcuda.so.1 and the nixpkgs libstdc++.so.6 (the
  # expression of templates/llm/flake.nix); the prebuilt llama.cpp needs
  # the same libstdc++ and, in addition, the nixpkgs openssl (the header
  # of this file). Both wrappers put them on LD_LIBRARY_PATH — the engines'
  # preflight during the install, the engines themselves at run time.
  # openssl is the build curl and node on this system already load, so it
  # shadows nothing. Each directory goes on the path only when the caller's
  # does not have it yet: a `#llm` project shell already carries the driver
  # and the gcc lib (templates/llm/flake.nix), and a guard keyed on one of
  # those alone would skip openssl — the one only the engines need.
  engineLibDirs = [
    "/run/opengl-driver/lib"
    "${pkgs.stdenv.cc.cc.lib}/lib"
    "${pkgs.openssl.out}/lib"
  ];

  # The same six checks as `just gpu-check` in templates/llm, run against
  # Studio's own venv instead of a project's.
  gpuCheckScript = ../templates/llm/scripts/gpu_check.py;

  # ===========================================================================
  # SECTION: The `unsloth-studio` launcher
  # ===========================================================================
  unslothStudio = pkgs.writeShellApplication {
    name = "unsloth-studio";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.stdenv.cc # Triton's kernel launchers are compiled at run time
      pkgs.gnumake
      pkgs.bubblewrap # the sandbox around Studio's agent tool calls
    ];
    # studio.conf is written by the installer at run time (below the user's
    # home), so it cannot be a build input; shellcheck's "not following"
    # notice on the `. ` line below is expected (its content was read:
    # install.sh 2081-2112).
    excludeShellChecks = [ "SC1091" ];
    text = ''
      # Usage: unsloth-studio [studio arguments…] | unsloth-studio gpu-check
      #
      # Starts Studio's web UI on 127.0.0.1:<port> (the first visit asks for
      # a password), or — `gpu-check` — runs the GPU smoke test with the
      # venv's Python, under the same environment.

      if [ ! -x "${exe}" ]; then
        echo "unsloth-studio: not installed at ${exe}" >&2
        echo "  install it with: unsloth-studio-install" >&2
        exit 127
      fi

      # What the vendor's own launcher sources before it execs the binary:
      # where the binary is (UNSLOTH_EXE), the install id, and — in
      # env-override mode — the Studio home and the default llama.cpp path.
      # Assignments and exports only (install.sh 2081-2112).
      if [ -r "${studioConf}" ]; then
        . "${studioConf}"
      fi

      # The environment a NixOS box needs (the header of this file). The
      # engines Studio spawns at run time (llama-server and the rest)
      # inherit the LD_LIBRARY_PATH set here: each directory only when the
      # caller's path lacks it, prepended in reverse so the path reads in
      # the list's order.
      export UNSLOTH_STUDIO_HOME="${cfg.studioHome}"
      export UNSLOTH_LLAMA_CPP_PATH="''${UNSLOTH_LLAMA_CPP_PATH:-${llamaCpp}}"
      export TRITON_LIBCUDA_PATH="/run/opengl-driver/lib"
      for _dir in ${lib.escapeShellArgs (lib.reverseList engineLibDirs)}; do
        case ":''${LD_LIBRARY_PATH:-}:" in
          *:"$_dir":*) ;;
          *) export LD_LIBRARY_PATH="$_dir''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" ;;
        esac
      done
      unset _dir
      # The CA bundle for the venv's Python (the header of this file): its
      # OpenSSL finds none on NixOS, so urllib — Studio's own HTTP — would
      # fail on every HTTPS request.
      export SSL_CERT_FILE="''${SSL_CERT_FILE:-/etc/ssl/certs/ca-certificates.crt}"
      ${lib.optionalString (cfg.hfHome != null) ''
        # The Hugging Face cache (models, datasets): the fallback when the
        # session has no HF_HOME. The session's own value (programming.nix)
        # wins, so the two never disagree.
        export HF_HOME="''${HF_HOME:-${cfg.hfHome}}"
      ''}

      # The Hugging Face token: only when the environment has none, and only
      # when the file really holds one (an empty export is not "unset").
      if [ -z "''${HF_TOKEN:-}" ] && [ -r "${hfTokenFile}" ]; then
        _hf_token="$(tr -d '\n\r ' < "${hfTokenFile}")"
        if [ -n "$_hf_token" ]; then
          export HF_TOKEN="$_hf_token"
        fi
        unset _hf_token
      fi

      if [ "''${1:-}" = "gpu-check" ]; then
        shift
        exec "${venv}/bin/python" "${gpuCheckScript}" "$@"
      fi
      exec "''${UNSLOTH_EXE:-${exe}}" studio -p ${toString cfg.port} "$@"
    '';
  };

  # ===========================================================================
  # SECTION: `unsloth-studio-install` — the official installer, inside its home
  # ===========================================================================
  unslothStudioInstall = pkgs.writeShellApplication {
    name = "unsloth-studio-install";
    runtimeInputs = [
      pkgs.bash # `sh` for the installer, which is a POSIX script
      pkgs.coreutils
      pkgs.curl
      pkgs.git # "without git the triton kernels training speedup is skipped"
    ];
    text = ''
      # Runs Unsloth's official installer with what this machine needs
      # around it. The payload is the installer's: astral's uv, Python 3.13,
      # the CUDA torch wheels and Unsloth, about 10 GB in total. Everything
      # else in the environment passes through (UNSLOTH_PYTHON, …).

      if [ "$(id -u)" -eq 0 ]; then
        echo "unsloth-studio-install: run it as your user, not as root" >&2
        exit 1
      fi

      mkdir -p "${cfg.studioHome}"

      # "env-override mode" (install.sh 648-659): everything goes under
      # UNSLOTH_STUDIO_HOME, and the installer then edits no rc file and
      # writes no vendor .desktop — both would fail on this machine, and the
      # entry points are Nix's.
      export UNSLOTH_STUDIO_HOME="${cfg.studioHome}"
      # The prebuilt inference engine goes inside the same home, not under
      # ~/.unsloth: the default the vendor's launcher would set (2109-2112).
      export UNSLOTH_LLAMA_CPP_PATH="${llamaCpp}"
      # Nothing starts here — `unsloth-studio` does, on demand.
      export UNSLOTH_SKIP_AUTOSTART=1
      # The CUDA wheels are large (templates/llm/flake.nix sets the same).
      export UV_HTTP_TIMEOUT="600"
      # The prebuilt engines (llama.cpp, whisper.cpp, audio.cpp) and the
      # flash-attn wheel check are downloaded by the venv's own Python with
      # urllib, which finds no CA bundle on NixOS (the launcher sets the same
      # variable). Without it the install ends "limited: Unsloth optimized
      # llama.cpp unavailable" and exits 1.
      export SSL_CERT_FILE="''${SSL_CERT_FILE:-/etc/ssl/certs/ca-certificates.crt}"
      # The libraries of the prebuilt engines (the header of this file):
      # the installer's preflight runs `ldd` on the extracted llama-server
      # and `--help` on the other two, with the LD_LIBRARY_PATH it inherits
      # — without libcuda, libstdc++ and openssl every engine is skipped
      # and the install ends "limited", exit 1. The same variable lets the
      # torch inside the setup see the GPU. Each directory only when the
      # caller's path lacks it (a `#llm` shell carries two of them).
      for _dir in ${lib.escapeShellArgs (lib.reverseList engineLibDirs)}; do
        case ":''${LD_LIBRARY_PATH:-}:" in
          *:"$_dir":*) ;;
          *) export LD_LIBRARY_PATH="$_dir''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" ;;
        esac
      done
      unset _dir

      # cmake and a C compiler are deliberately NOT on this PATH: with cmake
      # the installer builds llama.cpp from source, which needs nvcc (not on
      # this machine); without it, it takes the prebuilt engine (3160-3172).
      # Triton's compiler comes with `unsloth-studio`, at run time.
      curl -fsSL https://unsloth.ai/install.sh | sh

      echo
      echo "Next:"
      echo "  unsloth-studio gpu-check    the GPU, through Studio's own Python"
      echo "  unsloth-studio              http://127.0.0.1:${toString cfg.port}"
    '';
  };

  # ===========================================================================
  # SECTION: The app-menu entry
  # ===========================================================================
  # Runs the launcher and keeps the window open afterwards, so a message
  # printed before the exit — the not-installed hint, a crash — stays
  # readable instead of the window flashing shut.
  unslothStudioDesktop = pkgs.writeShellApplication {
    name = "unsloth-studio-desktop";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      _status=0
      "${unslothStudio}/bin/unsloth-studio" "$@" || _status=$?
      if [ "$_status" -ne 0 ]; then
        echo
        echo "unsloth-studio exited with status $_status"
      fi
      echo
      read -r -p "Press Enter to close this window..." _ || true
      exit "$_status"
    '';
  };

  # The pattern of the nvim entry in modules/apps/file-manager.nix. No icon:
  # the vendor's lives in the venv, which exists only after the install.
  desktopItem = pkgs.makeDesktopItem {
    name = "unsloth-studio";
    desktopName = "Unsloth Studio";
    comment = "Fine-tune local LLMs in the browser (on demand)";
    exec = "${pkgs.ghostty}/bin/ghostty -e ${unslothStudioDesktop}/bin/unsloth-studio-desktop";
    categories = [
      "Development"
      "Science"
    ];
  };
in
{
  options.programs.unsloth-studio = {
    enable = lib.mkEnableOption "the Unsloth Studio launcher, installer helper and app-menu entry";

    studioHome = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/.local/share/unsloth-studio";
      description = ''
        Where the official installer puts Unsloth Studio. It is passed as
        UNSLOTH_STUDIO_HOME, which keeps the installer inside this directory
        ("env-override mode": no rc-file edit, no vendor .desktop). The venv
        is `unsloth_studio/` inside it.
      '';
    };

    port = lib.mkOption {
      type = lib.types.ints.between 1 65535;
      default = 8888;
      description = ''
        The port `unsloth-studio` passes to `unsloth studio -p`. Studio binds
        127.0.0.1 by default; the first visit asks for a password.
      '';
    };

    hfHome = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = ''
        `HF_HOME` for Studio when the session has none — where huggingface_hub
        keeps models and datasets. null leaves the variable alone: the session's
        `HF_HOME` (modules/apps/programming.nix) when set, else Studio's default,
        `~/.cache/huggingface`.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      unslothStudio
      unslothStudioInstall
      desktopItem
    ];
  };
}
