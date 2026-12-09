---
name: security-basics
description: Keep secrets, unvalidated input and unvetted dependencies out of the change. Use when touching auth, config, env files, user input, network calls or dependencies, and before a commit that adds any of them.
---

# Security Basics

Models hardcode keys and skip validation unless someone checks. Be that check.

## Secrets

1. No key, token or password in code, config, examples, tests or logs.
2. Secrets come from the environment or the project's secret store — follow
   the project's convention for it.
3. A leaked key is rotated, not only deleted: git history keeps whatever was
   committed.

## Input

4. Validate at every trust boundary — CLI arguments, requests, files,
   environment variables.
5. Check type, range, length and path.
6. Queries and commands are parameterized. Never interpolate input into SQL
   or a shell string.

## Auth

7. The check sits on the server side of every route and job — a hidden button
   is not a check.
8. Default deny: no access unless a rule grants it.
9. Use the platform's password hashing and comparison helpers; never write
   your own.

## Dependencies

10. Add one only when the task needs it, and ask first.
11. Check source, maintenance and license; pin the version.

## Before committing

12. Scan the staged diff (`git diff --cached`) for key-shaped strings.
13. List the new dependencies in the report.
14. State which inputs are validated and which are not.
