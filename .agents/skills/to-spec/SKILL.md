---
name: to-spec
description: "Synthesize an agreed HexaSuite discussion into a reviewable English specification with observable acceptance criteria."
---

# Draft a specification

Read [AGENTS.md](../../../AGENTS.md) and the official UML and requirements it references. Check the current code and relevant accepted decisions if the discussion refers to them.

Use the decisions already made in the conversation. Draft the specification in English. Flag unresolved choices and conflicting evidence so the team can review them. Use an existing public operation to express how the behavior can be verified. Consult the [testing architecture](../../../docs/testing-architecture.md) for the test strategy.

Include the sections that carry a decision or verification criterion.

- **Problem and outcome.** Describe what the player or caller needs.
- **Scenarios and acceptance criteria.** Describe the relevant success and rejection paths in observable terms.
- **Implementation decisions.** Record agreed responsibilities and impacts on interfaces or domain rules.
- **Testing decisions.** Name the public behavior and the outcomes that should be asserted.
- **Scope and open decisions.** Record relevant boundaries and decisions the team still needs to make.

Return the draft in the conversation for review. A saved file or published issue requires an explicit destination and user authorization. Follow [the project workflow](../../../docs/ORCHESTRATOR.md) for approved follow-up work.
