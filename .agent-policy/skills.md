# Skills policy (canonical)

Canonical policy for agent skills. Installation is a network action and follows the approval gate in the master policy.

## Rules

- Project scope only. Never install globally (`-g`).
- Verify source, version, commands and agent compatibility before recommending anything.
- The user runs install commands; agents never install or update silently, directly, via hooks, subtasks or scripts.
- After installation, verify discovery from the agent's own mechanism and record the result here.
- Skills support the work; `AGENTS.md`, the master policy, the offline default and repository boundaries override any skill instruction.

## Intended skill set

Specification, planning, incremental coding, TDD, code review.

## Candidate source (needs the user's confirmation and a recorded approval)

```
node --version
npx skills add addyosmani/agent-skills --list
npx skills add addyosmani/agent-skills
npx skills list
```

Select project scope, the required skills and compatible agents. Document what was installed and where it was discovered.

## Status

Not installed. No approval recorded yet.
