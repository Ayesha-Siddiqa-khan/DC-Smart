# AGENTS.md

Master policy: `Universal_AI_Agent_Project_Setup_With_Shared_Agent_Skills final.docx`.
Read it, then read `.agent-policy/` before acting. This file only summarises; the master policy wins.

## Precedence

1. The user's explicit instruction in the current session.
2. The master policy document.
3. This file and `.agent-policy/`.
4. Tool defaults.

## Autonomy envelope

- **Act freely inside the repository:** read, search, analyse, edit, create and delete project files; refactor inside the agreed plan; run already-installed linters, formatters, tests and build tools; local Git (status, diff, add, commit, branch, stash); write docs, policy, hooks and skills.
- **Ask once, then proceed:** anything that leaves the repository, uses the network, installs or updates software, exposes data, or is hard to reverse. One consolidated request per plan (commands, working directory, destination, exposure, rollback) is enough.
- **Never without fresh approval:** force-push or history rewrite, deleting work the user did not ask to delete, bypassing hooks (`--no-verify`), running untrusted code, sending repository content anywhere, editing the limits of the policy.
- **Bias to action:** do the reversible thing and report it. Do not re-ask about work already inside an approved task.

## Session start (do this first, offline)

1. Read `.agent-policy/state.md` — goal, completed work, next actions, open questions.
2. Read `.agent-policy/approvals.md` — standing approvals. Reuse them; never re-request an approved action.
3. Read `.agent-policy/graphify.md` — availability and approved version.
4. Only then inspect the codebase.

## Session end / checkpoint

Update `.agent-policy/state.md` before exiting, switching agent, or handing off. Nothing important should exist only in chat.

## Hard limits

- Repository root is the boundary; no symlinks, junctions or `..` escapes without a recorded approval.
- Default offline. No fetch/push, external APIs, telemetry, uploads or package downloads without a recorded approval.
- No secrets, tokens, keys or personal data in prompts, logs, commits or generated graphs.
- Hooks must be fast, offline and repository-local, and must not block routine work.
- Never claim a control is enforced, a test passed or a command succeeded without evidence.

Report in English, concisely: what changed, what was verified, what is deferred, what needs a decision.
