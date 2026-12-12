# =========================================================================
# PROGRAMMING — cross-project foundations (fonts + dev-service env)
# =========================================================================
#
# Language toolchains (nodejs, python, hugo, tailwind) USED to live here and
# in dev-tools.nix. They have been moved to PER-PROJECT shells — see
# home/devshell.nix and templates/dev/. This keeps $HOME clean and lets each
# project pin its own versions.
#
# What remains here is genuinely cross-project:
#   • programming fonts — used by every editor/terminal
#   • dev-service env vars — Claude gateway key path
#
{ config, pkgs, ... }:

{
  # =========================================================================
  # 1. Programming Fonts
  # =========================================================================
  # The actual FONT FILES (jetbrains-mono, fira-code, noto, …) live in ONE
  # place: modules/fonts.nix (system layer). They used to ALSO be
  # listed here — the same drift the repo's one-source-of-truth rule forbids.
  # What remains: the user-level fontconfig enablement (HM font cache) and
  # the fc-* query tools.
  home.packages = with pkgs; [
    fontconfig
  ];
  fonts.fontconfig.enable = true;

  # =========================================================================
  # 2. Dev-service Environment Variables
  # =========================================================================
  home.sessionVariables = {
    # Point Claude Code at the un-tracked key file (see essentials.nix →
    # configure-claude activation script). Env fallback path, never a literal.
    ANTHROPIC_AUTH_TOKEN_FILE = "$HOME/.config/secrets/zai_key";
  };

  # Context7 (docs MCP, modules/apps/opencode.nix) raises its free-tier rate
  # limits with an API key. The MCP server reads CONTEXT7_API_KEY from its
  # inherited environment — and since sessionVariables values are baked into
  # the world-readable store, the KEY ITSELF must never go there: it lives in
  # ~/.config/secrets/context7_key (same convention as zai_key) and is read
  # at shell startup. opencode → npx → context7 all inherit it.
  #
  # Hugging Face Hub token (optional — for gated models or Hub pushes): same
  # out-of-tree secret pattern. Dropping a token into ~/.config/secrets/hf_token
  # (chmod 600) exports HF_TOKEN in new shells with no rebuild needed.
  programs.bash.initExtra = ''
    [ -f "$HOME/.config/secrets/context7_key" ] && \
      export CONTEXT7_API_KEY="$(cat "$HOME/.config/secrets/context7_key")"
    if [ -r "$HOME/.config/secrets/hf_token" ]; then
      export HF_TOKEN="$(tr -d '\n\r ' < "$HOME/.config/secrets/hf_token")"
    fi
  '';
}
