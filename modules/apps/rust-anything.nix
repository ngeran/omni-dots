# rust-anything — behavioral verification harness (record/replay/diff/fuzz/gate)
# for porting existing Python, Go, or JS/TS codebases to Rust.
#
# Consumed from its upstream flake (pinned to a release tag in flake.nix, using
# its own buildRustPackage + committed Cargo.lock), matching modules/apps/mddog.nix.
# OpenCode's matching skill bundle is wired directly from `${inputs.rust-anything}`
# in modules/apps/opencode.nix so CLI flags and skill docs stay version-locked.
#
# Never run `rust-anything setup --agent opencode`: `~/.config/opencode/opencode.json`
# is a read-only Home Manager symlink. Global MCP is intentionally omitted so the
# 30+ tool server only runs when explicitly enabled per project.
#
# Newer releases are tracked by home/artcraft/versions.json (`kind = "flake"`)
# and can be upgraded from the Quickshell SOFTWARE popup or `artcraft-upgrade`.
{ inputs, lib, pkgs, ... }:

let
  # ============================================================================
  # Platform & Upstream Package
  # ============================================================================
  # pkgs.system is deprecated; always use stdenv.hostPlatform.system.
  isSupported = pkgs.stdenv.hostPlatform.system == "x86_64-linux";
  rustAnythingBase = inputs.rust-anything.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # Upstream's v5.3.1 flake.nix filters `src` to [Cargo.toml Cargo.lock src skills],
  # omitting `docs/` and `CONTRIBUTING.md`, which src/explain.rs embeds via
  # `include_str!("../docs/inputs.md")`, `STATUS.md`, `types.md`, and
  # `../CONTRIBUTING.md`. Passing the full tagged flake source fixes compilation
  # without touching cargoDeps and stays safe across future tag bumps via
  # `artcraft-upgrade`. Drop this override once upstream includes those files.
  rustAnythingPkg = rustAnythingBase.overrideAttrs (_: {
    src = inputs.rust-anything;
  });
in
{
  # ============================================================================
  # User Packages
  # ============================================================================
  config = lib.mkIf isSupported {
    home.packages = [ rustAnythingPkg ];
  };
}
