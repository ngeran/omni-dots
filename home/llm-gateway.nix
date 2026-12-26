# llm-gateway as a supervised systemd user unit.
#
# The gateway is the user's own Rust proxy in ~/github/ngeran/llm-gateway (a
# separate repo). This flake does not build it. It starts the release binary
# that is built there by hand, and keeps it running.
#
# Up from boot: `linger = true` on the user (core/default.nix) starts the user
# manager with the machine, so this unit runs before anyone logs in and
# survives logout.
#
# Paths only, nothing secret on a command line. The start script points the
# gateway at its master key file and reads the admin token file. Nothing else:
# no provider, no key, no key file of a provider. Those keys live in the
# gateway's own encrypted vault.
{ pkgs, ... }:

let
  repo = "/home/nikos/github/ngeran/llm-gateway";
  masterKeyFile = "/home/nikos/.config/secrets/llm-gateway-master.key";
  adminTokenFile = "/home/nikos/.config/secrets/llm_gateway_admin_token";

  # What starts the gateway. `writeShellApplication` adds `set -euo pipefail`,
  # puts coreutils on PATH and runs shellcheck on the text at build time.
  startScript = pkgs.writeShellApplication {
    name = "llm-gateway-start";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      # Something this machine lacks: say so once and exit cleanly, so systemd
      # does not restart the unit in a loop.
      for wanted in "${repo}/target/release/llm-gateway" "${repo}/config.toml" "${masterKeyFile}"; do
        if [ ! -e "$wanted" ]; then
          echo "llm-gateway: not starting, missing: $wanted" >&2
          exit 0
        fi
      done

      export GATEWAY_MASTER_KEY_FILE="${masterKeyFile}"

      # The dashboard token. Without the file the dashboard is simply off and
      # the models keep working.
      if [ -f "${adminTokenFile}" ]; then
        GATEWAY_ADMIN_TOKEN="$(tr -d '\n\r ' < "${adminTokenFile}")"
        export GATEWAY_ADMIN_TOKEN
      fi

      exec "${repo}/target/release/llm-gateway" "${repo}/config.toml"
    '';
  };
in
{
  systemd.user.services.llm-gateway = {
    Unit = {
      Description = "llm-gateway (local LLM proxy)";
      # A bad config.toml or a corrupt vault makes the gateway exit at once.
      # With RestartSec=3 the default start limit (5 per 10 s) never trips —
      # five restarts span 12 s — so the unit would retry forever. 5 per 30 s
      # does trip: after a few quick failures it stays failed until fixed.
      StartLimitIntervalSec = 30;
      StartLimitBurst = 5;
    };
    Service = {
      WorkingDirectory = repo;
      ExecStart = "${startScript}/bin/llm-gateway-start";
      Restart = "on-failure";
      RestartSec = 3;
      TimeoutStopSec = 20;
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };
}
