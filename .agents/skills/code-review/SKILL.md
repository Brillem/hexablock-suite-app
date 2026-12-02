---
name: code-review
description: "Review a requested HexaSuite change, branch, or PR against the repository standards and the approved behavior."
---

# Review a change

1. Identify the requested revision or working-tree diff. Read both staged and unstaged changes when the request covers current local work. For a branch review, use the requested base and compare from the merge base.
2. Read [AGENTS.md](../../../AGENTS.md) and locate the approved scope in the user's request, the official UML, or the accepted decision log. Consult the [implementer profile](../../../.codex/agents/implementer.toml) and the [testing architecture](../../../docs/testing-architecture.md) for implementation and test changes.
3. Review two questions. Does the change follow the project rules and layer boundaries? Does it deliver the agreed behavior and scope? Trace actual callers and observable outcomes for correctness findings. Treat design heuristics as prompts to look for concrete problems.
4. Report actionable findings with severity, file and line, and the scenario or requirement that makes the issue consequential. Flag a missing scope reference or unverified behavior explicitly. Review work is read-only and follows [the orchestrator guide](../../../docs/ORCHESTRATOR.md) for any approved follow-up.
