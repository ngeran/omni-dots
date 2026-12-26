# =============================================================================
# Strata — launcher wrapper + launch-preset access (`programs.strata`)
# =============================================================================
# Strata (the local LLM engine) is user-installed under ~/.local/share/strata by
# its own installer, NOT by Nix: no package pulls it in, so `strata update`
# stays user-managed across rebuilds. The flake owns exactly two things around
# it:
#
#   1. the `strata` launcher wrapper on PATH (`strataWrapper` below);
#   2. the ACCESS RULE of its launch presets — where Strata binds and on which
#      port (`programs.strata.host`, `programs.strata.port`), plus the two
#      things a non-loopback address needs. They follow automatically and are
#      never optional: an API key and the NixOS firewall port.
#
# Strata keeps one launch preset per model in
# ~/.config/strata/launch-presets/<name>.json (`"schema": "strata.launch/1"`,
# mode 0600 — it holds the key) and rewrites the file itself on every launch
# with an atomic replace. So the preset cannot be a home.file: it is patched at
# activation by `strata-apply-access`. The switch never touches the running
# server — the new address applies at the next `strata launch`.
#
# The key lives in ~/.config/secrets/strata_api_key (0600, out of tree) and is
# exported to shells as LOCAL_STRATA_API_KEY by modules/apps/opencode.nix.
#
# Verified against Strata terminal/0.1.78 (2026-12-26):
#   strata_cli/launch/access.py:28-35    host_for: local -> 127.0.0.1,
#                                        lan -> 0.0.0.0, address -> `listen`
#   strata_cli/launch/settings.py:25     ACCESS_KINDS (local, lan, address, …)
#   strata_cli/launch/settings.py:294    check_port: 1..65535
#   strata_cli/launch/settings.py:307    its own no-key warning: anyone who can
#                                        reach the port can use the model and
#                                        its tools (read and change files)
#   strata_cli/launch/store.py:40-61     a preset is rewritten by Strata with
#                                        an atomic replace, mode 0600
#   strata_cli/launch/store.py:160-164   …from the file it just read, so the
#                                        fields written here survive launches
#   strata_cli/launch/access.py:366-368  key format: "sk-strata-" + 32
#                                        url-safe characters
#   strata_cli/launch/cmd.py:599-602     a key is generated at launch only for
#                                        a non-local preset without one
#   serve/server.py:7925-7936            with a key set, a request without it
#                                        is answered with 401
# =============================================================================
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.strata;

  # ===========================================================================
  # SECTION: programs.strata.host -> Strata's launch-preset fields
  # ===========================================================================
  # The only mapping. It is read both by the apply script's arguments and by
  # `exposed` below.
  #
  # An IPv4 literal: four decimals 0-255 without leading zeros, so one address
  # has exactly one spelling. POSIX ERE matched by builtins.match against the
  # whole string; `[.]` is a literal dot, so no backslash escape is involved.
  octet = "(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])";
  hostIsIpv4 =
    builtins.match "${octet}[.]${octet}[.]${octet}[.]${octet}" cfg.host != null;

  # Checked in plain Nix: this repo has no pattern for an option type that
  # inspects a string's content. Evaluation stops with the option's name.
  # The message is parenthesised on purpose: `throw "a" + "b"` parses as
  # `(throw "a") + "b"` and would raise with the first fragment only.
  checkedHost =
    if hostIsIpv4 then cfg.host
    else throw (
      "programs.strata.host: \"${cfg.host}\" is not an IPv4 literal. "
      + "Use \"127.0.0.1\" (private), \"0.0.0.0\" (every interface) "
      + "or one address of this machine."
    );

  isLoopback = checkedHost == "127.0.0.1";

  # Strata's own `access` kinds. `address` binds the one address in `listen`.
  access =
    if isLoopback then "local"
    else if checkedHost == "0.0.0.0" then "lan"
    else "address";
  listen = if access == "address" then checkedHost else null;

  # ===========================================================================
  # SECTION: The `strata` launcher wrapper
  # ===========================================================================
  # Strata's bundled CUDA runtime (`libcudart.so.13`) loads `libcuda.so.1` by
  # name at runtime, which on NixOS lives only under `/run/opengl-driver/lib`
  # (not on nix-ld's search path). Wrap the binary instead of putting
  # ~/.local/share/strata/bin on home.sessionPath:
  # - home.sessionPath sits ahead of the HM profile and would shadow a wrapper;
  # - scoping LD_LIBRARY_PATH to this wrapper avoids shadowing driver libs for
  #   every other app in the session.
  strataWrapper = pkgs.writeShellApplication {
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
  };

  # ===========================================================================
  # SECTION: The access rule on disk — `strata-apply-access`
  # ===========================================================================
  # Writes the rule into the presets. A packaged script rather than inline
  # activation code so that it can be run against a scratch copy of the preset
  # directory before it ever runs for real. It is NOT on PATH: the activation
  # calls it by store path. coreutils and jq come with it, so it does not
  # depend on the shell it happens to run in.
  strataApplyAccess = pkgs.writeShellApplication {
    name = "strata-apply-access";
    runtimeInputs = [ pkgs.coreutils pkgs.jq ];
    text = ''
      # Writes the flake's access rule into Strata's launch presets. Run by
      # home.activation.applyStrataAccess with Nix-derived arguments.

      usage() {
        printf '%s\n' \
          "usage: strata-apply-access --preset-dir DIR --key-file FILE" \
          "                         --access local|lan|address [--listen ADDR] --port N" \
          "" \
          "Rewrites access, listen, port, no_key and api_key in every" \
          "strata.launch/1 preset in DIR and leaves every other file alone." \
          "" \
          "local: no key; api_key is removed from the presets." \
          "other: a key is mandatory. Used: the key in FILE, else the single" \
          "       key the presets already share (then saved to FILE), else a" \
          "       new one (saved to FILE, mode 0600)." \
          "" \
          "Each preset is replaced atomically with mode 0600. The key is" \
          "never printed." \
          "" \
          "exit: 0 every preset written, 1 a preset could not be written," \
          "     2 bad arguments (nothing is written)" \
          >&2
      }

      bad-arg() {
        usage
        printf 'strata-apply-access: %s\n' "$1" >&2
        exit 2
      }

      fail() {
        printf 'strata-apply-access: %s\n' "$1" >&2
        exit 1
      }

      # =====================================================================
      # SECTION: Arguments — validated again here, whatever Nix checked
      # =====================================================================
      preset_dir=""
      key_file=""
      access=""
      listen=""
      port=""

      # Four decimals 0-255 without leading zeros: the same shape the Nix
      # check accepts for programs.strata.host.
      ipv4_re='^(25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])(\.(25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])){3}$'

      while [ $# -gt 0 ]; do
        case "$1" in
          --preset-dir) [ $# -ge 2 ] || bad-arg "missing value for $1"; preset_dir=$2; shift 2 ;;
          --key-file) [ $# -ge 2 ] || bad-arg "missing value for $1"; key_file=$2; shift 2 ;;
          --access) [ $# -ge 2 ] || bad-arg "missing value for $1"; access=$2; shift 2 ;;
          --listen) [ $# -ge 2 ] || bad-arg "missing value for $1"; listen=$2; shift 2 ;;
          --port) [ $# -ge 2 ] || bad-arg "missing value for $1"; port=$2; shift 2 ;;
          *) bad-arg "unknown argument: $1" ;;
        esac
      done

      [ -n "$preset_dir" ] || bad-arg "--preset-dir is required"
      [ -n "$key_file" ] || bad-arg "--key-file is required"
      [ -d "$preset_dir" ] || bad-arg "--preset-dir $preset_dir is not a directory"
      case "$access" in
        local | lan | address) ;;
        *) bad-arg "--access must be local, lan or address, not '$access'" ;;
      esac
      if [ "$access" = address ]; then
        [ -n "$listen" ] || bad-arg "--access address needs --listen ADDR"
      elif [ -n "$listen" ]; then
        bad-arg "--listen goes with --access address only"
      fi
      if [ -n "$listen" ] && [[ ! "$listen" =~ $ipv4_re ]]; then
        bad-arg "--listen must be an IPv4 literal, not '$listen'"
      fi
      # No leading zero, so the port has one spelling in the presets.
      if ! [[ "$port" =~ ^[1-9][0-9]{0,4}$ ]] || [ "$port" -gt 65535 ]; then
        bad-arg "--port must be 1-65535, not '$port'"
      fi
      key_dir="$(dirname "$key_file")"

      # =====================================================================
      # SECTION: The key — resolved before any preset is touched
      # =====================================================================
      key=""             # what goes into the presets; stays "" for `local`
      key_source="none"  # where it came from: "file", "adopted", "generated"

      # The shell export (modules/apps/opencode.nix) trims the same characters,
      # so every client sends exactly what the server compares against.
      key-from-file() {
        [ -s "$key_file" ] || return 1
        key="$(tr -d '\n\r ' < "$key_file")" || return 1
        [ -n "$key" ]
      }

      # A key file is born private: a 0600 temp file in the target's directory
      # (same filesystem), then renamed over the target.
      write-key-file() {
        local old_umask tmp
        # A missing directory is created private. -m applies to the deepest
        # level only, which is the point: the key's directory, not ~/.config.
        # shellcheck disable=SC2174
        [ -d "$key_dir" ] || mkdir -p -m 700 "$key_dir" || return 1
        old_umask="$(umask)" || return 1
        umask 077
        if ! tmp="$(mktemp "$key_file.XXXXXX")"; then
          umask "$old_umask"
          return 1
        fi
        umask "$old_umask"
        if ! printf '%s\n' "$key" > "$tmp"; then
          rm -f "$tmp" || true
          return 1
        fi
        if ! chmod 600 "$tmp" || ! mv -f "$tmp" "$key_file"; then
          rm -f "$tmp" || true
          return 1
        fi
      }

      if [ "$access" != local ]; then
        if key-from-file; then
          key_source="file"
        else
          # The keys the presets already hold, one distinct value per line.
          # Only a strata.launch/1 preset is asked; an unreadable file is not
          # an answer.
          key_query='select(.schema == "strata.launch/1") | .api_key // empty | select(type == "string" and length > 0)'
          existing_keys="$(
            for f in "$preset_dir"/*.json; do
              [ -f "$f" ] || continue
              jq -r "$key_query" "$f" 2> /dev/null || true
            done | sort -u
          )" || fail "cannot read the presets in $preset_dir; they are left as they were"

          key_count=0
          first_key=""
          while IFS= read -r line; do
            [ -n "$line" ] || continue
            key_count=$((key_count + 1))
            [ -n "$first_key" ] || first_key="$line"
          done <<< "$existing_keys"

          if [ "$key_count" -eq 1 ]; then
            # Keep the key apps may already be configured with.
            key="$first_key"
            key_source="adopted"
          elif [ "$key_count" -gt 1 ]; then
            # A new key would silently invalidate every one of them.
            fail "no key in $key_file and the presets hold $key_count different keys; put the key to keep into $key_file — nothing was written"
          else
            # Strata's own format (access.py:366-368): "sk-strata-" + 32
            # url-safe characters = 24 random bytes in unpadded base64.
            random="$(head -c 24 /dev/urandom | base64 | tr '+/' '-_' | tr -d '=\n')" \
              || fail "cannot read /dev/urandom; the presets are left as they were"
            key="sk-strata-$random"
            key_source="generated"
            [[ "$key" =~ ^sk-strata-[A-Za-z0-9_-]{32}$ ]] \
              || fail "the generated key is malformed; nothing was written"
          fi

          # The key file is where the shell export, OpenCode and llm-gateway
          # read the key from — it is written before the first preset is.
          write-key-file || fail "cannot write $key_file; the presets are left as they were"
        fi
      fi

      # =====================================================================
      # SECTION: The presets — five fields each, replaced atomically
      # =====================================================================
      if [ "$access" = local ]; then with_key=false; else with_key=true; fi
      if [ -n "$listen" ]; then listen_json="\"$listen\""; else listen_json=null; fi
      listen_shown=none
      [ -z "$listen" ] || listen_shown="$listen"

      # jq's own $variables are bound by --arg/--argjson below, so the filter
      # is single-quoted on purpose: nothing from the shell is interpolated
      # into it. `-S` keeps Strata's sorted layout (store.py:76-86).
      # shellcheck disable=SC2016
      filter='.access = $access | .listen = $listen | .port = $port | .no_key = false
         | (if $with_key then .api_key = $key else del(.api_key) end)'

      patch-preset() {
        local preset=$1 old_umask tmp
        if ! jq -e '.schema == "strata.launch/1"' "$preset" > /dev/null 2>&1; then
          printf 'strata-apply-access: %s is not a strata.launch/1 preset; leaving it untouched\n' "$(basename "$preset")" >&2
          return 0
        fi
        old_umask="$(umask)" || return 1
        umask 077
        if ! tmp="$(mktemp "$preset.XXXXXX")"; then
          umask "$old_umask"
          return 1
        fi
        umask "$old_umask"
        if ! jq -S --arg access "$access" --argjson listen "$listen_json" \
          --argjson port "$port" --arg key "$key" --argjson with_key "$with_key" \
          "$filter" "$preset" > "$tmp"; then
          rm -f "$tmp" || true
          return 1
        fi
        if ! chmod 600 "$tmp" || ! mv -f "$tmp" "$preset"; then
          rm -f "$tmp" || true
          return 1
        fi
      }

      status=0
      for f in "$preset_dir"/*.json; do
        [ -f "$f" ] || continue
        if patch-preset "$f"; then
          printf '%s: access=%s listen=%s port=%s key=%s\n' \
            "$(basename "$f")" "$access" "$listen_shown" "$port" "$key_source"
        else
          printf 'strata-apply-access: could not rewrite %s; it is left as it was\n' "$(basename "$f")" >&2
          status=1
        fi
      done
      exit "$status"
    '';
  };

  # Where the rule lives on disk.
  presetDir = "${config.home.homeDirectory}/.config/strata/launch-presets";
  keyFile = "${config.home.homeDirectory}/.config/secrets/strata_api_key";

  # The script's arguments from the Nix values, quoted for the activation.
  presetDirArg = lib.escapeShellArg presetDir;
  keyFileArg = lib.escapeShellArg keyFile;
  accessArg = lib.escapeShellArg access;
  portArg = lib.escapeShellArg (toString cfg.port);
  listenFlag = lib.optionalString (listen != null) " --listen ${lib.escapeShellArg listen}";
in
{
  options.programs.strata = {
    enable = lib.mkEnableOption "the Strata launcher wrapper and launch-preset access";

    host = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      example = "0.0.0.0";
      description = ''
        The address Strata binds, as an IPv4 literal. `127.0.0.1` keeps Strata
        private (Strata access `local`). `0.0.0.0` listens on every interface
        (`lan`). Any other address binds that one address of this machine
        (`address`). Host names and IPv6 fail the evaluation.

        A non-loopback address always comes with an API key and, unless
        openFirewall is false, with the open firewall port. It applies at the
        next `strata launch`; the switch never touches the running server.
      '';
    };

    port = lib.mkOption {
      type = lib.types.ints.between 1 65535;
      default = 8080;
      description = ''
        The port Strata listens on (Strata's own range is 1-65535). OpenCode's
        and llm-gateway's `strata` provider hardcode this port: changing it is
        a manual edit in both.
      '';
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Open the port on the NixOS firewall while Strata is exposed (host is
        not `127.0.0.1`). Off = you handle the port yourself.
      '';
    };

    exposed = lib.mkOption {
      type = lib.types.bool;
      readOnly = true;
      internal = true;
      # Lazy `&&`: the host is only checked, and exposed only derived, while
      # the module is enabled. This is the one value the firewall reads.
      default = cfg.enable && !isLoopback;
      description = "Strata binds a non-loopback address.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ strataWrapper ];

    # Applies the access rule at activation, after every home file is in
    # place. The script does the work; this feeds it the Nix-derived values
    # and never fails the switch: a problem is one warning line, and Strata
    # keeps its current address until a later switch succeeds.
    home.activation.applyStrataAccess = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ ! -d ${presetDirArg} ]; then
        echo "applyStrataAccess: ${presetDir} does not exist (Strata is not installed); nothing to do"
      elif ! ${strataApplyAccess}/bin/strata-apply-access \
        --preset-dir ${presetDirArg} \
        --key-file ${keyFileArg} \
        --access ${accessArg}${listenFlag} \
        --port ${portArg}; then
        echo "applyStrataAccess: a launch preset could not be rewritten; Strata keeps its current address until the next successful switch" >&2
      fi
    '';
  };
}
