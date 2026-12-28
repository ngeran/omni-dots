# =========================================================================
# AI TOOLS: hf — the Hugging Face Hub CLI (huggingface_hub)
# =========================================================================
# What it is: `hf download <repo>` (the `huggingface-cli download` of older
# releases) fetches models, datasets and spaces from the Hub into the HF cache
# — the layout transformers, unsloth and Unsloth Studio all read by default.
# Also `hf auth`, `hf upload`, `hf repo` …
#
# Why nixpkgs and not `pip install -U huggingface_hub` (the Hub's own "Method
# 1"): this is NixOS — no global pip, no site-packages to write to. The CLI is
# a system package like uv or jq here, and the project shells keep their own
# Python. python3Packages.huggingface-hub is the attribute (there is no
# top-level `huggingface-hub`); the derivation ships bin/hf, and its closure
# pulls in hf-xet (the chunked, deduplicating downloader — most model repos
# are xet-backed).
#
# Where downloads go: HF_HOME, a session variable set in
# modules/apps/programming.nix (the same module that exports HF_TOKEN) — on
# this machine /mnt/INLAND-500GB/hugging_face, so `hf download Qwen/Qwen3-8B`
# with no flags lands on the big disk and Studio's picker finds it.
#
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    python3Packages.huggingface-hub
  ];
}
