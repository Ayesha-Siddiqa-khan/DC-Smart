# Graphify policy (canonical)

One shared installation and one architecture map for every agent in this repository.
The master policy governs; this file records the local facts.

## Identity

- Official source: **unverified in this project.** Do not assume a similarly named package is the intended tool.
- Record the verified upstream URL here before any install or update.

## Local status

| Item | Value |
| ---- | ----- |
| CLI found | `%USERPROFILE%\.local\bin\graphify.exe` |
| Version | not recorded |
| Project integration | none (Git initialised, map absent) |
| Map location | `graphify-out/` (Git-ignored once Git exists) |
| Approved by | — |

## Session rule

Before Git operations or significant code changes, check this file, `AGENTS.md` and `approvals.md`, then verify availability, approved version and map freshness **offline**.
If Graphify is missing, stale or does not cover the content (for example documents or SQL), say so and fall back to repository-local search. Unrelated safe work continues.

## Investigation rule

Use the graph first for code, architecture and dependency questions when it is relevant and current, then verify every path, symbol and line number against the live source. Never present graph output as verified fact.

## Setup (user runs; agent prepares and waits)

```
uv tool install graphify
graphify install
/graphify   # agent command where supported; not a PowerShell command
```

After installation, record the verified version and hook behaviour here.

## Updates

Check state locally each session. Never contact GitHub or self-update. An approved update is recorded in `approvals.md`, then runs repeatably with local validation afterwards.

## Git hooks (blocked until this folder is a Git repository)

`graphify hook install` may run automatically only if verified to modify this repository alone, need no network and install nothing. Otherwise provide the command and wait.
