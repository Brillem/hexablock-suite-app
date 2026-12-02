---
name: grill-with-docs
description: "Explore a HexaSuite design decision with the user, grounded in the official UML, requirements, and agreed game vocabulary."
---

# Discuss a design decision

1. Start with the player or caller outcome. Read [AGENTS.md](../../../AGENTS.md), the relevant part of [the orchestrator guide](../../../docs/ORCHESTRATOR.md), and the official UML and requirements referenced there. Use the code and accepted decisions in the usage log to check facts when needed.
2. Resolve decisions in dependency order. Look up facts that are available in the project. Ask the user one material question at a time and offer a recommended answer with a concrete reason. Surface any conflict between the requirements, UML, code, and the proposed behavior.
3. Stress-test the answer with a concrete scenario in the game's vocabulary. For example, trace what happens to the cells and the piece tray after a legal placement or after a placement on an occupied cell. Use the example to settle the behavior and an observable acceptance criterion.
4. Summarize agreed terms, behavior, and open decisions. Treat the session as discussion. Route any approved UML edit through the project's design workflow and use the existing sources identified in `AGENTS.md`.
