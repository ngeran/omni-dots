# modules/apps/opencode.nix
# OpenCode — open-source AI coding agent for the terminal (opencode.ai).
# Default model = the z.ai coding plan (glm-5.4) via its Anthropic-compatible
# gateway, authenticated from ~/.config/secrets/zai_key — the ONE location
# every Z.ai key reference points at (Claude Code's configure-claude activation
# script in modules/apps/essentials.nix reads the same file). The LOCAL Ollama
# ladder (modules/ollama.nix, qwen2.5:14b variants on the 5080) stays declared
# for offline / private sessions; switch to it with /models.
#
# The agent pipeline (plan -> build -> explore/reviewer), prompt, skill and
# command files live under configs/opencode/ and are deployed next to this
# config. This module is Home-Manager level (user CLI), mirroring claude.nix.
#
# Global plugins: TokenEconomizer (microsoft/TokenEconomizer) is loaded from a
# clone under ~/github/ai-plugins, not vendored here — see the link at the end.
{ config, pkgs, lib, inputs, ... }:

let
  isSupported = pkgs.stdenv.hostPlatform.system == "x86_64-linux";

  # opencode comes from UPSTREAM (anomalyco/opencode — sst/opencode until the
  # repo moved — pinned to the v2.6.6 tag in flake.nix) since 2026-12-06: the
  # 26.11 channel still ships 2.3.0 and nixos-unstable 2.5.1 (2026-12-20).
  # We call the tag's own nix/node_modules.nix + nix/opencode.nix against OUR
  # nixpkgs instead of taking the flake's `packages` output: the same two
  # files, but `rev` and the node_modules hash stay pinned in THIS tree
  # rather than following upstream's flake.nix. (The output was first
  # bypassed on 2026-12-06 because the v2.4.5 tag's pinned hash did not
  # reproduce and an observed one was used; from v2.6.6 on, upstream's
  # pinned hash reproduces, so the hash below is the tag's nix/hashes.json
  # value for x86_64-linux.) The tag builds headless (--skip-web-ui): no
  # embedded Web UI; TUI, CLI and `serve` as an API are unaffected.
  # History: the release-26.05 pin shipped 1.15.10, which silently failed
  # every Z.ai call (turns look hung — the error only lands in the log, not
  # the UI), and the z.ai coding-plan gateway gates on client version
  # ("OpenCode 1.18.0 or newer"; auth itself passes — see
  # ~/.local/share/opencode/log). 2.6.6 is well past it.
  node_modules = pkgs.callPackage "${inputs.opencode}/nix/node_modules.nix" {
    rev = "bd15a6c2"; # the v2.6.6 tag commit — upstream's version suffix
    hash = "sha256-sEpEq1jjM71fbwWG5+zAj7if8V97k7hrPAZiTOAGBcA="; # the tag's nix/hashes.json, nodeModules.x86_64-linux
  };
  opencodePkg = pkgs.callPackage "${inputs.opencode}/nix/opencode.nix" {
    inherit node_modules;
  };

  # Clones of AI/agent GitHub repos live OUTSIDE this flake (the user's
  # convention), so they can be updated with `git pull` without a rebuild.
  aiPluginsDir = "${config.home.homeDirectory}/github/ai-plugins";

  # Ollama's OpenAI-compatible endpoint. 127.0.0.1, not "localhost" — ollama
  # binds 127.0.0.1:11434 only, and on this box `localhost` may resolve to
  # ::1 first, which would refuse the connection.
  ollamaBase = "http://127.0.0.1:11434/v1";

  # Safe fast-forward updater for rolling-main repos under ~/github/ai-plugins
  # (TokenEconomizer, awesome-design-md, fireworks-tech-graph). Skips dirty
  # repos rather than resetting or stashing user work, and exits non-zero if
  # any pull fails.
  aiPluginsUpdate = pkgs.writeShellApplication {
    name = "ai-plugins-update";
    runtimeInputs = [
      pkgs.git
      pkgs.coreutils
      pkgs.gnused
    ];
    text = ''
      plugins_dir="${aiPluginsDir}"
      if [[ ! -d "$plugins_dir" ]]; then
        printf 'ai-plugins-update: directory not found: %s\n' "$plugins_dir" >&2
        exit 1
      fi

      shopt -s nullglob
      failed=0
      checked=0

      for repo in "$plugins_dir"/*; do
        [[ -e "$repo/.git" ]] || continue
        name="$(basename "$repo")"
        checked=$((checked + 1))

        if [[ -n "$(git -C "$repo" status --porcelain)" ]]; then
          printf '[skip] %s (working tree has uncommitted changes)\n' "$name"
          continue
        fi

        before="$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || true)"
        if [[ -z "$before" ]]; then
          printf '[skip] %s (no commits on HEAD)\n' "$name"
          continue
        fi

        if ! git -C "$repo" pull --ff-only --quiet; then
          printf '[fail] %s (git pull --ff-only failed)\n' "$name" >&2
          failed=1
          continue
        fi

        after="$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || true)"
        if [[ -z "$after" || "$before" == "$after" ]]; then
          printf '[ok]   %s (%s, up to date)\n' "$name" "''${after:-$before}"
        else
          printf '[upd]  %s (%s -> %s)\n' "$name" "$before" "$after"
          git -C "$repo" log --oneline "$before..$after" | sed 's/^/         /'
        fi
      done

      if [[ "$checked" -eq 0 ]]; then
        printf 'ai-plugins-update: no git repositories found in %s\n' "$plugins_dir"
      fi

      exit "$failed"
    '';
  };
in
{
  config = lib.mkIf isSupported {
    # 1. Install the CLI (upstream flake, pinned to a tag — see the let block),
    #    plus node — the MCP servers below are npm-distributed and launch
    #    through npx by absolute store path (no PATH dependence) — and the
    #    rolling-main updater for ~/github/ai-plugins.
    home.packages = [
      opencodePkg
      pkgs.nodejs
      aiPluginsUpdate
    ];

    # 2. Shell alias, mirroring `c`/`cc` for claude.
    home.shellAliases = {
      oc = "opencode";
    };

    # 4. Z.ai API key for the gateway provider below (section 3). Same
    #    convention as CONTEXT7_API_KEY in modules/apps/programming.nix:
    #    sessionVariables values are baked into the world-readable store, so
    #    the key itself is read from ~/.config/secrets/zai_key at shell
    #    startup and only lives in the process env. Dedicated var name on
    #    purpose — ANTHROPIC_AUTH_TOKEN is deliberately NOT exported (Claude
    #    Code's settings.json is its sole source; see essentials.nix →
    #    configure-claude). The nvidia_key, llm_gateway_key and strata_api_key
    #    lines follow the same pattern (NVIDIA_NIM_API_KEY for nvidia-nemotron,
    #    GATEWAY_KEY for providers.gateway, LOCAL_STRATA_API_KEY for the
    #    unmanaged providers.strata), each guarded by its file. strata_api_key
    #    is written by home/strata.nix (applyStrataAccess) once Strata binds
    #    more than loopback, so it does not exist before that. The name stays
    #    outside STRATA_* on purpose: that namespace is Strata's own (its
    #    server reads STRATA_API_KEY).
    programs.bash.initExtra = ''
      [ -f "$HOME/.config/secrets/zai_key" ] && \
        export ZAI_API_KEY="$(tr -d '\n\r ' < "$HOME/.config/secrets/zai_key")"
      [ -f "$HOME/.config/secrets/nvidia_key" ] && \
        export NVIDIA_NIM_API_KEY="$(tr -d '\n\r ' < "$HOME/.config/secrets/nvidia_key")"
      [ -f "$HOME/.config/secrets/llm_gateway_key" ] && \
        export GATEWAY_KEY="$(tr -d '\n\r ' < "$HOME/.config/secrets/llm_gateway_key")"
      [ -f "$HOME/.config/secrets/strata_api_key" ] && \
        export LOCAL_STRATA_API_KEY="$(tr -d '\n\r ' < "$HOME/.config/secrets/strata_api_key")"
    '';

    # 3. Config — deployed as a SINGLE FILE so ~/.config/opencode/ stays a
    # real writable directory (opencode writes AGENTS.md etc. next to it;
    # auth/state live in ~/.local/share/opencode). Same per-file pattern as
    # the hypr configs in home/dotfiles.nix.
    # ($schema needs quoting — $ isn't legal in a bare Nix identifier.)
    xdg.configFile."opencode/opencode.json".text = builtins.toJSON {
      "$schema" = "https://opencode.ai/config.json";

      # Nix owns the binary — never let it self-update underneath the profile.
      update = "disable";

      # Default agent model: the strong cloud tier — GLM-5.4, released
      # 2026-11-23 and verified live on this gateway 2026-11-24 (probe in
      # the providers.zai-gateway.models comment below). GLM-5.3 stays
      # declared below as the known-good /models fallback while 5.4 is days
      # old. Local Ollama also remains selectable per-session (see
      # providers.ollama below) for offline work; its 14B variants are
      # deliberately not the default — the cloud gateway is dramatically
      # faster and has a 1M context.
      model = "zai-gateway/glm-5.4";

      # Dynamic context pruning (DCP): replaces stale tool output with
      # summaries so long sessions stay cheap. Pinned — the binary version is
      # owned by this flake, so don't let the plugin float on @latest.
      plugins = [ "@tarquinen/opencode-dcp@3.2.1" ];

      # opencode's own coarse compaction. `prune` is deprecated; DCP handles
      # the fine-grained pruning. `auto` keeps the safety net for very long
      # sessions.
      compaction.auto = true;

      # Cap tool output so one huge log/build dump cannot eat the context
      # window. Full output is still written to disk by opencode.
      tool_output = {
        max_lines = 600;
        max_bytes = 32768;
      };

      # ── Permissions (native V2 ordered list) ─────────────────────────────
      # Evaluated in order, LAST matching rule wins. Broad catch-alls go first,
      # read-only allowlist next, explicit ask/deny guards last so nothing
      # accidentally widens past them.
      permissions = [
        { action = "edit"; resource = "*"; effect = "ask"; }
        { action = "webfetch"; resource = "*"; effect = "ask"; }
        { action = "websearch"; resource = "*"; effect = "ask"; }

        # MCP tool schemas are only sent when the tools are enabled, so
        # Context7 is off everywhere except the plan/build agents below.
        { action = "context7_*"; resource = "*"; effect = "deny"; }

        # Shell: ask by default, allow safe read-only / check commands.
        { action = "shell"; resource = "*"; effect = "ask"; }
        { action = "shell"; resource = "git status *"; effect = "allow"; }
        { action = "shell"; resource = "git diff *"; effect = "allow"; }
        { action = "shell"; resource = "git log *"; effect = "allow"; }
        { action = "shell"; resource = "git show *"; effect = "allow"; }
        { action = "shell"; resource = "git -C * status *"; effect = "allow"; }
        { action = "shell"; resource = "git -C * diff *"; effect = "allow"; }
        { action = "shell"; resource = "git -C * log *"; effect = "allow"; }
        { action = "shell"; resource = "git -C * show *"; effect = "allow"; }
        { action = "shell"; resource = "ls*"; effect = "allow"; }
        { action = "shell"; resource = "rg *"; effect = "allow"; }
        { action = "shell"; resource = "just check*"; effect = "allow"; }
        { action = "shell"; resource = "just test*"; effect = "allow"; }
        { action = "shell"; resource = "nix flake check*"; effect = "allow"; }
        { action = "shell"; resource = "nixos-rebuild dry-build*"; effect = "allow"; }

        # Explicit guards last (override any broader pattern above).
        { action = "shell"; resource = "git push *"; effect = "ask"; }
        { action = "shell"; resource = "git -C * push *"; effect = "ask"; }
        { action = "shell"; resource = "git -C * commit *"; effect = "ask"; }
        { action = "shell"; resource = "git -C * reset *"; effect = "ask"; }
        { action = "shell"; resource = "git -C * clean *"; effect = "ask"; }
        { action = "shell"; resource = "git -C * checkout *"; effect = "ask"; }
        { action = "shell"; resource = "git -C * restore *"; effect = "ask"; }
        { action = "shell"; resource = "git -C * rebase *"; effect = "ask"; }
        { action = "shell"; resource = "git -C * merge *"; effect = "ask"; }
        { action = "shell"; resource = "rm *"; effect = "ask"; }
        { action = "shell"; resource = "nixos-rebuild switch*"; effect = "deny"; }
      ];

      # ── Agent pipeline: plan -> build -> review ──────────────────────────
      # plan writes ONLY PLAN.md; build executes it; explore/reviewer are
      # read-only subagents in their own contexts, so 40-file searches cost
      # the main context a paragraph instead of the whole tree.
      agents = {
        plan = {
          model = "zai-gateway/glm-5.4";
          description = "Read-only planner: explores, then writes PLAN.md only.";
          system = "{file:./prompts/plan.txt}";
          steps = 24;
          permissions = [
            { action = "edit"; resource = "*"; effect = "deny"; }
            { action = "edit"; resource = "PLAN.md"; effect = "allow"; }
            { action = "edit"; resource = "**/PLAN.md"; effect = "allow"; }
            { action = "shell"; resource = "*"; effect = "deny"; }
            { action = "shell"; resource = "git status *"; effect = "allow"; }
            { action = "shell"; resource = "git diff *"; effect = "allow"; }
            { action = "shell"; resource = "git log *"; effect = "allow"; }
            { action = "shell"; resource = "git show *"; effect = "allow"; }
            { action = "shell"; resource = "git -C * status *"; effect = "allow"; }
            { action = "shell"; resource = "git -C * diff *"; effect = "allow"; }
            { action = "shell"; resource = "git -C * log *"; effect = "allow"; }
            { action = "shell"; resource = "git -C * show *"; effect = "allow"; }
            { action = "shell"; resource = "rg *"; effect = "allow"; }
            { action = "shell"; resource = "ls*"; effect = "allow"; }
            { action = "shell"; resource = "git -C * push *"; effect = "deny"; }
            { action = "shell"; resource = "git -C * commit *"; effect = "deny"; }
            { action = "shell"; resource = "git -C * reset *"; effect = "deny"; }
            { action = "shell"; resource = "git -C * clean *"; effect = "deny"; }
            { action = "shell"; resource = "git -C * checkout *"; effect = "deny"; }
            { action = "shell"; resource = "git -C * restore *"; effect = "deny"; }
            { action = "shell"; resource = "git -C * rebase *"; effect = "deny"; }
            { action = "shell"; resource = "git -C * merge *"; effect = "deny"; }
            { action = "webfetch"; resource = "*"; effect = "allow"; }
            { action = "context7_*"; resource = "*"; effect = "allow"; }
          ];
        };

        build = {
          model = "zai-gateway/glm-5.4";
          description = "Builder: executes PLAN.md in small, verified steps.";
          system = "{file:./prompts/build.txt}";
          permissions = [
            { action = "context7_*"; resource = "*"; effect = "allow"; }
          ];
        };

        explore = {
          model = "zai-gateway/glm-5.3-flash";
          steps = 16;
          # Read-only codebase search subagent does not need the global
          # <available_skills> catalog (~1.5k+ tokens per subagent spawn).
          permissions = [
            { action = "skill"; resource = "*"; effect = "deny"; }
          ];
        };

        # Native V2 replacement for V1 `small_model`: session title generation
        # goes to the fast/cheap sibling instead of burning GLM-5.4 tokens.
        title = {
          model = "zai-gateway/glm-5.3-flash";
        };
      };

      # ── Providers (native V2) ────────────────────────────────────────────
      providers = {
        ollama = {
          # OpenAI-compatible provider — the documented way to wire any /v1
          # endpoint (Ollama serves one natively).
          package = "@opencode/ai/providers/openai-compatible";
          name = "Ollama (local)";
          settings = {
            baseURL = ollamaBase;
          };

          # Local coders, selectable per-session via /models:
          #   14b — mechanical edits (fits fully in VRAM, fast rounds)
          models = {
            "qwen2.5:14b" = {
              name = "Qwen2.5 14B (local, base)";
              capabilities.tools = true;
              limit.context = 32768;
              limit.output = 8192;
            };
            # Anti-loop variant: same weights + temperature 0.6 +
            # repeat_penalty 1.15 baked in via Modelfile
            # (ollama-model-variants.service in modules/ollama.nix keeps it
            # existing; probed: structured tool_calls survive the params).
            "qwen2.5:14b-agent" = {
              name = "Qwen2.5 14B (local, anti-loop agent)";
              capabilities.tools = true;
              limit.context = 32768;
              limit.output = 8192;
            };
            # Lightweight Qwen2.5-1.5B-Instruct (Q4_K_M ~986 MB) — fast local
            # baseline and comparison point for fine-tuned variants.
            "qwen2.5:1.5b" = {
              name = "Qwen2.5 1.5B (local, base)";
              capabilities.tools = true;
              limit.context = 32768;
              limit.output = 8192;
            };
            "qwen2.5:1.5b-agent" = {
              name = "Qwen2.5 1.5B (local, anti-loop agent)";
              capabilities.tools = true;
              limit.context = 32768;
              limit.output = 8192;
            };
            # Fine-tuned 1.5B: LoRA on network-engineering chats, merged and
            # imported as a GGUF — NOT pulled from a registry and NOT a
            # Modelfile variant of this module. It is built and registered by
            # the workspace at /mnt/INLAND-500GB/tune-models/qwen2.5_1.5b
            # (`just ollama-import` there), so it only exists once that has
            # run. tools = true because its chat template is the stock one
            # (tools section included); the tune itself was too small to
            # change tool-calling behaviour either way.
            "qwen2.5-1.5b-ngeran" = {
              name = "Qwen2.5 1.5B (local, network fine-tune)";
              capabilities.tools = true;
              limit.context = 32768;
              limit.output = 8192;
            };
          }; # models
        }; # providers.ollama

        # ── llm-gateway: the user's local proxy ────────────────────────────
        # ~/github/ngeran/llm-gateway (its own repo) puts the local Strata
        # instance and the cloud providers behind one OpenAI-compatible /v1
        # on port 24681 (8080 is Strata's) and maps nicknames to real
        # models. LAN-facing since 2026-12-26: the port is opened in
        # hosts/desktop/default.nix. The model IDs below are those NICKNAMES,
        # declared by hand:
        # keep them in step with the gateway's config.toml — a renamed
        # nickname misses here until this module follows.
        #
        # Auth is a visitor pass (gw-…) minted with `llm-gateway new-key`:
        # its hash goes under [[keys]] in the gateway's config.toml, the
        # pass into ~/.config/secrets/llm_gateway_key (initExtra above
        # exports it as GATEWAY_KEY — a non-catalog var name, like
        # NVIDIA_NIM_API_KEY). Until the file exists the models stay listed
        # but cannot authenticate. OpenAI door only: a nickname the gateway
        # serves just on its Anthropic door belongs in `gateway-anthropic`
        # below.
        gateway = {
          package = "@opencode/ai/providers/openai-compatible";
          name = "llm-gateway (local)";
          settings = {
            baseURL = "http://127.0.0.1:24681/v1";
            apiKey = "{env:GATEWAY_KEY}";
          };
          models = {
            # The local Strata Qwen on its own, with what the direct Strata
            # provider declared: images and reasoning in, and a fast (no
            # thinking) / deep (thinking) pair. The gateway rewrites only the
            # `model` field and passes the body on untouched, so the variant
            # bodies reach Strata as they are (same pattern as the `review`
            # variant on the free DeepSeek model further down).
            "local-qwen" = {
              name = "Local Qwen (via llm-gateway)";
              capabilities = {
                tools = true;
                input = [ "text" "image" ];
                reasoning.supported = true;
              };
              limit.context = 131072;
              limit.output = 16384;
              variants = [
                {
                  id = "fast";
                  body = {
                    chat_template_kwargs = {
                      enable_thinking = false;
                    };
                  };
                }
                {
                  id = "deep";
                  body = {
                    chat_template_kwargs = {
                      enable_thinking = true;
                    };
                  };
                }
              ];
            };
            # The gateway's fallback chain — which real models it tries is
            # its config.toml's business. Context = the chain's smallest
            # (Strata's 128K); output = the local Strata declaration's cap.
            "smart" = {
              name = "Smart (via llm-gateway)";
              capabilities.tools = true;
              limit.context = 131072;
              limit.output = 16384;
            };
            # Nemotron through NVIDIA NIM, behind the gateway: the same wire
            # and limits as the direct nvidia-nemotron provider below (NVIDIA
            # logs free-tier prompts and answers there too). Each name is a
            # nickname of the gateway's config.toml, not NVIDIA's model id.
            "nemotron-3.5-lightning" = {
              name = "Nemotron 3.5 Lightning (via llm-gateway)";
              capabilities.tools = true;
              limit.context = 262144;
              limit.output = 32768;
            };
            "nemotron-3.5-super-vl" = {
              name = "Nemotron 3.5 Super VL (via llm-gateway)";
              capabilities.tools = true;
              limit.context = 1048576;
              limit.output = 8192;
            };
            "nemotron-3-ultra" = {
              name = "Nemotron 3 Ultra (via llm-gateway)";
              capabilities.tools = true;
              limit.context = 1000000;
              limit.output = 32768;
            };
            # OpenRouter through the gateway: its key sits in the gateway's own
            # encrypted vault, so nothing here names it.
            "or-free" = {
              name = "OpenRouter Free (via llm-gateway)";
              capabilities.tools = true;
              limit.context = 200000;
              limit.output = 16384;
            };
            "or-sonnet" = {
              name = "Claude Sonnet 5 on OpenRouter (via llm-gateway)";
              capabilities.tools = true;
              limit.context = 1000000;
              limit.output = 64000;
            };
          }; # models
        }; # providers.gateway

        # ── llm-gateway, Anthropic door ─────────────────────────────────────
        # The same gateway and visitor pass as `gateway` above, through the
        # door that speaks Anthropic's /v1/messages. A nickname is served
        # only through a door whose format one of its providers speaks, so
        # Z.ai's GLM models sit here: the gateway adds the Z.ai key upstream
        # and passes every anthropic-* header through unchanged — the 1M
        # context opt-in below reaches Z.ai exactly as it does on
        # `zai-gateway` further down, the model IDs are the same plain ones
        # (no "[1m]" suffix; see the note there). The gateway reads the pass
        # from the SDK's x-api-key and never forwards it.
        gateway-anthropic = {
          package = "@opencode/ai/providers/anthropic";
          name = "llm-gateway (local, Anthropic door)";
          settings = {
            # "/v1" included: the Anthropic provider appends only "/messages".
            baseURL = "http://127.0.0.1:24681/v1";
            apiKey = "{env:GATEWAY_KEY}";
          };
          headers = {
            anthropic-beta = "context-1m-2025-08-07";
          };
          models = {
            # Same limits as zai-gateway's glm-5.4: published 1M context,
            # 128K output.
            "glm-5.4" = {
              name = "GLM 5.4 (via llm-gateway)";
              capabilities.tools = true;
              limit.context = 1000000;
              limit.output = 131072;
            };
            "glm-5.3-flash" = {
              name = "GLM 5.3 Flash (via llm-gateway)";
              capabilities.tools = true;
              limit.context = 1000000;
              limit.output = 65536;
            };
            # The same OpenRouter model through OpenRouter's Anthropic-compatible
            # door (the gateway's second OpenRouter provider).
            "claude-or-sonnet" = {
              name = "Claude Sonnet 5 on OpenRouter (via llm-gateway, Anthropic door)";
              capabilities.tools = true;
              limit.context = 1000000;
              limit.output = 64000;
            };
          }; # models
        }; # providers.gateway-anthropic

        # ── z.ai coding plan via the Anthropic-compatible gateway ──────────
        # Same endpoint Claude Code uses (essentials.nix → configure-claude),
        # same key file (~/.config/secrets/zai_key — see initExtra above).
        #
        # TWO wire-format traps, both verified by capturing opencode's actual
        # outbound request (local echo server + curl replays, 2026-11-04):
        #
        # 1. baseURL MUST include "/v1". Claude Code appends "/v1/messages"
        #    to ANTHROPIC_BASE_URL itself, but the Anthropic provider defaults
        #    to "https://api.anthropic.com/v1" and appends ONLY "/messages".
        #    Without the /v1 here, opencode hits .../api/anthropic/messages,
        #    the gateway answers {"code":500,"msg":"404 NOT_FOUND"} with no
        #    SSE events → empty stream (step-finish reason="unknown", 0
        #    tokens) → opencode's agent loop steps forever with zero errors
        #    (observed: 462+ silent steps ≈ "select Z.ai and nothing happens").
        #
        # 2. MODEL IDs MUST NOT carry the "[1m]" suffix (was
        #    glm-5.3-flash[1m] / glm-5.3[1m]). "[1m]" is a Claude Code-side
        #    convention — CC strips it and sends `anthropic-beta: context-1m`
        #    on the wire. opencode passes the ID verbatim and the gateway
        #    1211-rejects it ("Unknown Model"). Plain IDs + the beta header
        #    below reproduce exactly what Claude Code sends.
        zai-gateway = {
          package = "@opencode/ai/providers/anthropic";
          name = "Z.ai (coding plan gateway)";
          settings = {
            baseURL = "https://api.z.ai/api/anthropic/v1";

            # {env:VAR} is substituted from the process environment at startup
            # (empty string if unset — bash initExtra above exports it). NEVER
            # inline the literal here: this file lands in the world-readable
            # nix store, and zai_key must stay the single source.
            apiKey = "{env:ZAI_API_KEY}";
          };

          # Explicit Bearer on top of the SDK's x-api-key: z.ai documents
          # ANTHROPIC_AUTH_TOKEN (Authorization: Bearer) auth for this
          # endpoint (that's what Claude Code sends). The anthropic-beta
          # header is the 1M-context opt-in — the wire equivalent of CC's
          # "[1m]" suffix (see the model-ID note above).
          headers = {
            authorization = "Bearer {env:ZAI_API_KEY}";
            anthropic-beta = "context-1m-2025-08-07";
          };

          models = {
            # Haiku-tier slot in the z.ai routing (fast, cheap) — also
            # agents.title / explore / reviewer. Stays on 5.3: there is no
            # glm-5.4-flash yet (gateway /v1/models lists none, and a
            # 2026-11-24 probe of "glm-5.4-flash" got 1211 Unknown Model).
            "glm-5.3-flash" = {
              name = "GLM 5.3 Flash";
              capabilities.tools = true;
              limit.context = 1000000;
              limit.output = 65536;
            };
            # Sonnet/Opus-tier slot (deep work). Kept selectable via
            # /models as the known-good fallback while glm-5.4 (below) is
            # brand new.
            "glm-5.3" = {
              name = "GLM 5.3";
              capabilities.tools = true;
              limit.context = 1000000;
              limit.output = 65536;
            };
            # Current flagship (2026-11-23) and the default above. First
            # "loop transformer" model — 28 layers run twice per token,
            # buying 2T-3T-class coding quality at 750B scale, and it costs
            # ~1.5x FEWER coding-plan credits per token than 5.3 (z.ai
            # multipliers 4.6/1.1/16 vs 6.9/1.7/24 for input/cache/output).
            # Verified live against THIS gateway 2026-11-24: /v1/models
            # lists glm-5.4 and a probe completion returned model=glm-5.4.
            # Published limits: 1M context, 128K output — same context-1m
            # beta header above as 5.3. Plain ID, no "[1m]" suffix (see the
            # model-ID note above).
            "glm-5.4" = {
              name = "GLM 5.4";
              capabilities.tools = true;
              limit.context = 1000000;
              limit.output = 131072;
            };
          }; # models
        }; # providers.zai-gateway

        # NVIDIA NIM free developer tier — distinct ID (`nvidia-nemotron`, not
        # catalog `nvidia`) AND distinct env var (`NVIDIA_NIM_API_KEY`, not
        # catalog `NVIDIA_API_KEY`) so OpenCode does not auto-enable the 18
        # built-in catalog `nvidia/*` models alongside the curated Nemotron
        # coding models. Note: NVIDIA logs free-tier I/O; do not use on private repos.
        nvidia-nemotron = {
          package = "@opencode/ai/providers/openai-compatible";
          name = "NVIDIA NIM (free tier)";
          settings = {
            baseURL = "https://integrate.api.nvidia.com/v1";
            apiKey = "{env:NVIDIA_NIM_API_KEY}";
          };
          models = {
            "nvidia/nemotron-3.5-lightning-30b-a3b" = {
              name = "Nemotron 3.5 Lightning 30B A3B";
              capabilities.tools = true;
              limit.context = 262144;
              limit.output = 32768; # API cap is 32768 (models.dev lists 262144)
            };
            "nvidia/nemotron-3.5-super-vl-120b-a12b" = {
              name = "Nemotron 3.5 Super VL 120B A12B";
              capabilities.tools = true;
              limit.context = 1048576;
              limit.output = 8192;
            };
            "nvidia/nemotron-3-ultra-550b-a55b" = {
              name = "Nemotron 3 Ultra 550B A55B";
              capabilities.tools = true;
              limit.context = 1000000;
              limit.output = 32768; # API cap is 32768 (models.dev lists 65536)
            };
          }; # models
        }; # providers.nvidia-nemotron

        # Overlay a non-thinking review variant on the built-in free DeepSeek
        # model (preserves the catalog's built-in low/high/max variants).
        opencode = {
          models = {
            "deepseek-v4.1-flash-free" = {
              variants = [
                {
                  id = "review";
                  body = {
                    thinking = {
                      type = "disabled";
                    };
                    temperature = 0.2;
                  };
                }
              ];
            };
          };
        }; # providers.opencode
      }; # providers

      # ── MCP servers (native V2: mcp.servers) ─────────────────────────────
      # (local = opencode spawns the command; first call npx-downloads the
      # package into ~/.npm — a few seconds once, cached after)
      #
      # POSITION MATTERS (fixed 2026-09-15): this block used to sit INSIDE
      # provider.ollama. opencode's schema defines `mcp` only at the TOP level
      # of settings, and provider entries accept no extra keys — so the servers
      # were silently never registered. Keep it a sibling of `providers`, never
      # a child.
      #
      # REMOVED 2026-11-22: an "anti-loop" server (`@opencode/anti-loop-mcp`)
      # pointed at a package that does not exist on npm (404 on every npx) —
      # it failed with status=failed in every session since it was added
      # (see ~/.local/share/opencode/log). Loop protection for the local
      # 14b-agent stays in modules/ollama.nix (Modelfile decoding params).
      mcp.servers = {
        # context7: current library docs (FastAPI, Tailwind, PyEZ…) injected
        # into prompts — attacks stale-training-data hallucinations.
        context7 = {
          type = "local";
          command = [ "${pkgs.nodejs}/bin/npx" "-y" "@upstash/context7-mcp" ];
          disabled = false;
        };

        # sequential-thinking: disabled globally — GLM-5.4 and Qwen4 reason
        # natively, so spawning this npx server every session only added tool
        # schema tokens and startup latency. Re-enable per project if needed.
        "sequential-thinking" = {
          type = "local";
          command = [ "${pkgs.nodejs}/bin/npx" "-y" "@modelcontextprotocol/server-sequential-thinking" ];
          disabled = true;
        };

        # junos: read-only live lab state from modules/apps/junos-mcp.
        # Disabled globally to avoid spawning Python + sending 6 Junos schemas
        # in non-network repos. Opt in per network repo via .opencode/opencode.json
        # with the full server block (OpenCode replaces server entries per document).
        junos = {
          type = "local";
          command = [ "junos-mcp" ];
          disabled = true;
        };
      }; # mcp.servers — TOP-LEVEL on purpose; see the note above
    };

    # ── Agent pipeline files ───────────────────────────────────────────────
    # Deployed PER-FILE (not as a whole-dir source) so ~/.config/opencode
    # stays a real, writable directory — opencode writes auth/state and some
    # runtime files next to the config. Sources live in configs/opencode/.
    #
    # Prompt paths in opencode.json are relative to the config file, hence
    # ./prompts/plan.txt -> ~/.config/opencode/prompts/plan.txt.
    xdg.configFile."opencode/AGENTS.md".source =
      ../../configs/opencode/AGENTS.md;
    # LLM-readable configuration reference deployed to BOTH ~/.opencode and
    # ~/.config/opencode (per-file so both directories stay writable).
    home.file.".opencode/CONFIGURATION.md".source =
      ../../configs/opencode/CONFIGURATION.md;
    xdg.configFile."opencode/CONFIGURATION.md".source =
      ../../configs/opencode/CONFIGURATION.md;
    # Copy-ready local-only project template for private repos (enforces local
    # strata/ollama providers via policy and pins every agent off cloud).
    xdg.configFile."opencode/local-only.opencode.json".source =
      ../../configs/opencode/local-only.opencode.json;
    xdg.configFile."opencode/prompts/plan.txt".source =
      ../../configs/opencode/prompts/plan.txt;
    xdg.configFile."opencode/prompts/build.txt".source =
      ../../configs/opencode/prompts/build.txt;
    xdg.configFile."opencode/agents/reviewer.md".source =
      ../../configs/opencode/agents/reviewer.md;
    xdg.configFile."opencode/commands/plan.md".source =
      ../../configs/opencode/commands/plan.md;
    xdg.configFile."opencode/commands/ship.md".source =
      ../../configs/opencode/commands/ship.md;
    # Hand-maintained skills, served from the agent-skills repo (flake input).
    # File-level on purpose: the live dir stays a real dir, as before the move.
    xdg.configFile."opencode/skills/nixos/SKILL.md".source =
      "${inputs.agent-skills}/skills/nixos/SKILL.md";
    xdg.configFile."opencode/skills/astro/SKILL.md".source =
      "${inputs.agent-skills}/skills/astro/SKILL.md";
    xdg.configFile."opencode/skills/quickshell/SKILL.md".source =
      "${inputs.agent-skills}/skills/quickshell/SKILL.md";
    xdg.configFile."opencode/skills/python/SKILL.md".source =
      "${inputs.agent-skills}/skills/python/SKILL.md";
    xdg.configFile."opencode/skills/design-catalog/SKILL.md".source =
      "${inputs.agent-skills}/skills/design-catalog/SKILL.md";
    xdg.configFile."opencode/skills/diagrams/SKILL.md".source =
      "${inputs.agent-skills}/skills/diagrams/SKILL.md";

    # Version-locked skill from the same flake input that builds the binary
    # (modules/apps/rust-anything.nix), so CLI flags and skill docs stay in sync.
    xdg.configFile."opencode/skills/rust-anything".source =
      "${inputs.rust-anything}/skills/rust-anything";

    # Rolling-main skill checkout in ~/github/ai-plugins; updated via
    # `ai-plugins-update` with no rebuild (matching TokenEconomizer below).
    xdg.configFile."opencode/skills/fireworks-tech-graph".source =
      config.lib.file.mkOutOfStoreSymlink
        "${aiPluginsDir}/fireworks-tech-graph/skills/fireworks-tech-graph";

    # ── Global plugin: TokenEconomizer ─────────────────────────────────────
    # Microsoft Research's cost-control plugin (micro-skills / loop guard).
    # opencode loads every file in ~/.config/opencode/plugins/ globally, so a
    # link here applies to every project, not just this flake.
    #
    # mkOutOfStoreSymlink is REQUIRED, not a style choice: the plugin resolves
    # scripts/ and lib/ relative to its own real path (import.meta.url →
    # plugin/opencode/..), so a copy into the nix store would break it. The
    # out-of-store link also means `git pull` in the clone updates the running
    # plugin with no rebuild. Dangling if the clone is missing — re-clone with:
    #   git clone https://github.com/microsoft/TokenEconomizer.git \
    #     ~/github/ai-plugins/TokenEconomizer
    xdg.configFile."opencode/plugins/tokeneconomizer.ts".source =
      config.lib.file.mkOutOfStoreSymlink
        "${aiPluginsDir}/TokenEconomizer/plugin/opencode/tokeneconomizer.ts";
  };
}
