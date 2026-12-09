---
name: git-checkpoint
description: Keep a clean revert point before and during AI changes. Use at the start of a task, before a multi-file or risky change, and when a change went wrong and must be undone.
---

# Git Checkpoint

Git is the safety net: every AI change starts from a committed state and ends
in commits small enough to revert one at a time.

## Before the first edit

1. Run `git status --short`.
2. Do not mix unrelated changes into the task. Ask the user to commit or stash
   them first, and wait.
3. Note the base commit (`git log --oneline -1`). That is the revert point;
   write it into the plan or the task note.

## While working

4. One logical change per commit.
5. Add files by path. Never `git add -A` or `git add .` unchecked — that is how
   secrets and caches get committed.
6. Commit after each verified step, not as one dump at the end — but only when
   the user asked for commits. Otherwise propose the message and the file list,
   and let them commit.
7. Never push unasked.

## When a change goes wrong

8. Step back to the revert point instead of patching forward: `git stash` sets
   uncommitted edits aside and keeps them; `git restore <paths>` drops them
   for good.
9. Whatever drops work for good — `git restore <paths>`, `git reset --hard`,
   `git clean`, force-push — needs the user's explicit approval, every time.

## Commit message

10. The message follows the project's convention. Where the `caveman-commit`
    skill is installed, use it instead of inventing a format.
