# Global OpenCode Rules

## Workflow
- One task per session. Start a fresh session for a new task; PLAN.md carries
  state, not the chat history.
- Plan -> build -> review. Use the `plan` agent (Tab to switch) to write
  `PLAN.md`, then a fresh `build` session to execute only the requested steps.
- Each PLAN.md step must be small, independently verifiable, and include the
  command that proves it passed.
- After every step, run the project's check command. Tick the box only when it
  passes; fix failures before moving on.
- Run the `reviewer` subagent on the diff before committing.

## Rules
- Never invent APIs, NixOS options, CLI flags, or QML types. Verify in the repo,
  Context7, or upstream docs first; if you cannot confirm it, say so.
- Use the `explore` subagent for broad searches instead of reading whole
  directories into the main context.
- Prefer the smallest change that works and follow existing project patterns.
- Do not add dependencies or refactor unrelated code without asking.
- When creating or rewriting a file, deliver the complete file, not fragments.
- Never commit secrets. Secrets live in `~/.config/secrets/`.
- Do not run destructive commands (`rm -rf`, force-push, `nixos-rebuild switch`)
  without explicit approval.
- Keep a revert point: commit or stash before a significant AI change, and
  commit each verified step instead of one dump at the end. The commit is the
  user's unless they asked for commits.
- Never hardcode keys: secrets come from the environment or the project's
  secret store. Validate input where it enters (arguments, requests, files);
  check a dependency's source, maintenance and license before adding it.
- Stop when the same fix fails three times: return to the last good state,
  simplify the problem, or write that part by hand — never a fourth attempt.
- Use the git-checkpoint, security-basics and three-strikes skills for the
  procedures.
- Treat the approved `PLAN.md` as the spec: a `code-review` takes its
  acceptance criteria as the Spec axis and never asks for an issue tracker,
  and a test seam named in a step is confirmed — the `tdd` skill does not
  stop the build to ask again.
