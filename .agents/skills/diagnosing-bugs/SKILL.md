---
name: diagnosing-bugs
description: "Reproduce and isolate a HexaSuite Dart failure, game-rule bug, or performance regression when a user asks for diagnosis."
---

# Diagnose a bug

1. Read [AGENTS.md](../../../AGENTS.md), the relevant model, and current code. Identify the exact player or caller symptom and the agreed result. Keep secrets and player data out of examples and shared logs.
2. Build the smallest reliable feedback loop that exercises the symptom through the existing contract. Prefer a focused local command or test and a small board, fixed seed, or controlled piece sequence when helpful. For non-deterministic failures, record the setup and failure rate. For performance, establish a comparable baseline.
3. Confirm the observed behavior, minimize the case, and rank plausible causes. Give each cause a prediction and change one variable per probe. If reproduction is blocked, report what was attempted and which evidence is missing.
4. Report the verified cause or clearly label remaining hypotheses. For an authorized implementation, follow the [implementer profile](../../../.codex/agents/implementer.toml) and read the [testing architecture](../../../docs/testing-architecture.md) before writing any regression test. Verify the fix against the minimized case and the original symptom, then remove temporary instrumentation.
