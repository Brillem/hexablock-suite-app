---
name: tdd
description: "Use test-driven development for approved HexaSuite Dart changes when the user asks for test-first work or a failing regression test."
---

# Test-driven development

Before editing, read [AGENTS.md](../../../AGENTS.md), the [implementer profile](../../../.codex/agents/implementer.toml), and the [testing architecture](../../../docs/testing-architecture.md). Apply the implementer profile's approval boundary to proposed changes in domain or application code and the official UML.

1. Select one observable scenario at an existing public boundary that exercises the approved behavior. Use a known result from the agreed rule or a worked example as the expected value.
2. Write a failing test under the project architecture. Express Given / When / Then through the Testing API and Object Mothers, name it `should_[expected_result]_when_[condition]`, and prefer public state or results. Follow the testing architecture for doubles, assertions, and wider coverage.
3. Run the focused test and confirm it fails for the intended missing or incorrect behavior. An unrelated setup or compilation failure is a reason to fix the test setup and rerun.
4. Implement the smallest change that satisfies the scenario within the approved scope. Run the focused test again, then repeat for the next behavior. Keep changes to internals within the approved implementation and preserve existing domain and application contracts.
5. Run the applicable Dart/Flutter checks and report the behavior exercised, exact checks, results, and any limitation.
