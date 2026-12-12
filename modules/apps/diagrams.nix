# Technical diagramming toolchain:
#   - `d2`: single-binary diagramming CLI with real Dagre/ELK auto-layout for
#     large decision trees, flowcharts, and complex graphs.
#   - `librsvg`: provides `rsvg-convert` on PATH as a fast native SVG->PNG
#     rasterizer fallback.
#   - `fireworks-tech-graph`: Nix-wrapped CLI over the rolling-main checkout at
#     ~/github/ai-plugins/fireworks-tech-graph with a scoped Python environment
#     (cairosvg + pillow) so PNG export and screenshot import work without pip
#     or global Python pollution.
{ config, lib, pkgs, ... }:

let
  # ============================================================================
  # Platform & Paths
  # ============================================================================
  isSupported = pkgs.stdenv.hostPlatform.system == "x86_64-linux";
  aiPluginsDir = "${config.home.homeDirectory}/github/ai-plugins";
  fireworksScript = "${aiPluginsDir}/fireworks-tech-graph/skills/fireworks-tech-graph/scripts/fireworks.py";

  # ============================================================================
  # Scoped Python Runtime & CLI Wrapper
  # ============================================================================
  # Keep cairosvg and pillow scoped to this wrapper rather than polluting the
  # global python3 environment (mirrors modules/apps/junos-mcp/default.nix).
  fireworksPython = pkgs.python3.withPackages (p: [
    p.cairosvg
    p.pillow
  ]);

  fireworksCli = pkgs.writeShellApplication {
    name = "fireworks-tech-graph";
    runtimeInputs = [
      fireworksPython
      pkgs.librsvg
    ];
    text = ''
      script="${fireworksScript}"
      if [[ ! -f "$script" ]]; then
        printf 'fireworks-tech-graph: missing script at %s\n' "$script" >&2
        printf 'Clone it with:\n  git clone https://github.com/yizhiyanhua-ai/fireworks-tech-graph.git %s/fireworks-tech-graph\n' "${aiPluginsDir}" >&2
        exit 1
      fi
      exec python3 "$script" "$@"
    '';
  };
in
{
  # ============================================================================
  # User Packages
  # ============================================================================
  config = lib.mkIf isSupported {
    home.packages = [
      pkgs.d2
      pkgs.librsvg
      fireworksCli
    ];
  };
}
