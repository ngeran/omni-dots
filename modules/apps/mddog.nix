# mddog (qu8n) — Markdown viewer that renders the real page in the terminal:
# Rust, drawing through the kitty graphics protocol — real fonts and heading
# sizes, images, math and Mermaid — with live reload, a file list (Ctrl-p), a
# table of contents and search. Read-only: `e` hands the file to the editor.
#
# Built from the UPSTREAM flake (github:qu8n/mddog, pinned to a release tag in
# flake.nix) which ships its own buildRustPackage using the committed Cargo.lock
# — we consume its `default` package rather than re-deriving cargo hashes, so
# upstream dep changes are picked up when the tag moves, not on every rebuild.
#
# Ghostty supports the protocol. tmux and zellij do not pass its images, and
# mddog refuses to start inside them — `glow` (essentials.nix) is the fallback
# there. Config, when wanted, is ~/.config/mddog/config.toml; left unmanaged on
# purpose (the defaults are in use).
{ inputs, pkgs, ... }:

let
  # pkgs.system is the deprecated alias (fires an evaluation warning every
  # rebuild) — stdenv.hostPlatform.system is the canonical spelling.
  mddogPkg = inputs.mddog.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # Upstream's flake runs `cargo test`, and one test shells out to `ps`
  # (viewer::link::tests::the_open_command_leads_its_own_process_group). The
  # Nix build sandbox has no procps, so the build dies in its test phase on
  # Linux — the documented `nix profile add github:qu8n/mddog` included (seen
  # at v1.5.0 and v1.6.0; upstream has no Nix CI). Compilation is fine; the
  # binary is not installed only because that one test fails. Putting `ps`
  # where the test looks keeps the rest of the suite running. Delete this
  # override once upstream adds procps to its own check inputs (a duplicate
  # entry is harmless).
  mddog = mddogPkg.overrideAttrs (old: {
    nativeCheckInputs = (old.nativeCheckInputs or [ ]) ++ [ pkgs.procps ];
  });
in
{
  home.packages = [ mddog ];
}
