---
name: setup-matt-pocock-skills
description: "Verify the shared HexaSuite skills and explain how to invoke them in the current coding agent."
---

# Set up the HexaSuite skills

Use this check from the `hexablock-suite-app` repository root. Read [AGENTS.md](../../../AGENTS.md) for scope, [the orchestrator guide](../../../docs/ORCHESTRATOR.md) for role handoffs, and [CLAUDE.md](../../../CLAUDE.md) when using Claude Code.

1. Confirm the checkout has the shared skill folders under `.agents/skills/`. In Claude Code, also check the matching entry points under `.claude/skills/` and the root `CLAUDE.md` import of `AGENTS.md`.
2. Confirm the official diagram named in `AGENTS.md` and the [testing architecture](../../../docs/testing-architecture.md) are present. Report a missing tracked file or mismatched entry point with its path.
3. Show the relevant invocation from the table and explain how to open the agent from the repository root.

| Workflow | Codex | Claude Code |
|---|---|---|
| Check the project setup | `$setup-matt-pocock-skills` | `/setup-matt-pocock-skills` |
| Discuss a design decision | `$grill-with-docs` | `/grill-with-docs` |
| Draft a spec from agreed decisions | `$to-spec` | `/to-spec` |
| Implement approved behavior test-first | `$tdd` | `/tdd` |
| Review a diff | `$code-review` | `/code-review` |
| Diagnose a bug or regression | `$diagnosing-bugs` | `/diagnosing-bugs` |

Treat setup as a read-only check. Git configuration, issue trackers, labels, agent profiles, and project documentation continue to follow the team's existing workflow.
