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
#
# A newer release shows up as an UPDATE row in the SOFTWARE bar popup (plugin
# nikos.artcraft; home/artcraft/versions.json, kind "flake" + input + updatable):
# UPDATE has artcraft-upgrade rewrite the tag in flake.nix, re-lock it, stage
# both and rebuild — the overrides below stay untouched, so review them by hand
# when a release adds a failing test that is NixOS-only (that is when a new
# `--skip=` belongs here, before the popup's rebuild can succeed).
{ inputs, pkgs, ... }:

let
  # pkgs.system is the deprecated alias (fires an evaluation warning every
  # rebuild) — stdenv.hostPlatform.system is the canonical spelling.
  mddogPkg = inputs.mddog.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # Upstream's flake runs `cargo test` (through v1.6.0 by itself; since v1.11.0
  # only because of the `doCheck = true` below), and one test shells out to `ps`
  # (viewer::link::tests::the_open_command_leads_its_own_process_group). The
  # Nix build sandbox has no procps, so the build dies in its test phase on
  # Linux — the documented `nix profile add github:qu8n/mddog` included (seen
  # at v1.5.0 and v1.6.0; upstream has no Nix CI). Compilation is fine; the
  # binary is not installed only because that one test fails. Putting `ps`
  # where the test looks keeps the rest of the suite running. Delete this
  # override once upstream runs `cargo test` again and includes procps in its
  # own check inputs (a duplicate entry is harmless).
  #
  # v1.6.0 adds a_pipe_path_sends_no_resume_report (tests/help.rs), which
  # spawns a hardcoded /bin/bash for a process substitution. NixOS has no
  # /bin/bash (only /bin/sh), so the spawn fails before the test asserts
  # anything — it cannot pass here at all. Skipped exactly the way upstream's
  # own checkFlags skip its macOS-only tests (--skip=<name>, with the reason).
  # When bumping: build first; if a new test fails for a NixOS-only reason, add
  # a skip with its reason here (or report it upstream).
  #
  # v1.11.0: upstream replaced its four macOS checkFlags skips with
  # `doCheck = false`, so its flake no longer runs `cargo test` at all and the
  # two overrides below would sit on the package untested. The suite is the
  # only gate this bump has on NixOS, so it stays on (user's call, 2026-12-05):
  # `doCheck = true` restores the check phase, with procps and the /bin/bash
  # skip needed again.
  mddog = mddogPkg.overrideAttrs (old: {
    doCheck = true;
    nativeCheckInputs = (old.nativeCheckInputs or [ ]) ++ [ pkgs.procps ];
    checkFlags = (old.checkFlags or [ ]) ++ [
      # Spawns a hardcoded /bin/bash, which NixOS does not have.
      "--skip=a_pipe_path_sends_no_resume_report"
    ];
  });
in
{
  home.packages = [ mddog ];
}
