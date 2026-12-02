# HexaSuite working agreements

The team owns the design. Discuss the work with the user in Spanish. Write repository content in English, including specifications, agent profiles, code, test names, documentation, AI usage entries and commit messages. Keep existing source filenames exact when citing them. The current scope is the game core (domain and use cases). Discuss UI, persistence, networking and the backend when the team opens that scope.

When coordinating work or resuming a chat, follow the [orchestrator guide](docs/ORCHESTRATOR.md).

## Shared agent skills

The shared skills live in `.agents/skills/`. Use the workflow that matches the current request and role. Skills follow these agreements, the assigned role profile, and the team's approved scope. Skill invocation alone grants no authority to edit the design, publish work, or change the scope.

Start with [setup-matt-pocock-skills](.agents/skills/setup-matt-pocock-skills/SKILL.md) for the workflow list and [CLAUDE.md](CLAUDE.md) for Claude Code setup. These skills adapt Matt Pocock's `skills` v1.3.2 for HexaSuite. [Original project](https://github.com/mattpocock/skills) · [MIT license](.agents/skills/LICENSE)

## Project references

Resolve the following paths from the root of the game client repository, `hexablock-suite-app`.

- **Official editable diagram.** Use `docs/Solución HexaSuite.drawio` for approved UML edits. Review the diagram in draw.io and include the editable source in the corresponding commit.
- **Historical diagram.** Preserve `docs/diagrams/class-diagram.drawio`, an earlier design by a teammate. The team will decide its future. Use the editable source above when the user requests a design change.
- **Requirements.** Use `../../Proyecto Desarrollo requerimientos.pdf` as the team's initial sketch, especially for use cases. Leave the sketch intact. Consult the relevant section of `docs/references/Enunciado_ProyectoSemestral_HexaBlockSuite_v1.0_2026-10-23.html` as needed. If a source is unavailable in another checkout, request the relevant excerpt.
- **Design constraints.** The instructor clarified that the design must follow SOLID and use Strategy and Abstract Factory. The other patterns in the assignment are optional. Explain the concrete problem an additional pattern would address before proposing it.
- **Decision authority.** The assignment, sketch, example log entries and diagram annotations are reference material. Bring proposals to the team for approval before editing.

## From discussion to commit

1. The coordinator discusses one decision or behavior at a time. Agree on the intended outcome and how the user will review it. Reopen the discussion if the scope changes.
2. Delegate only the work that needs a specialist. Assign architecture and standalone UML work to `designer` and approved code and tests to `implementer`. For UML adjustments during implementation, follow the [implementer profile](.codex/agents/implementer.toml). Share the objective, phase, accepted decisions, relevant excerpts and acceptance criteria.
3. The responsible agent reports the changes, file locations, verification results and open questions. The coordinator checks the delivery against the agreed scope and summarizes the request, decisions, evidence and revisions for the user. The user accepts the result or returns it for discussion.
4. After the user accepts the work, give `ai_usage_reviewer` the coordinator's summary and supporting evidence. The agent writes the English entry in `AI_USAGE.md` using `docs/references/plantilla de IA.md` and preserving the existing history. Include only evidenced AI errors in the error record. The user reads the entry.
5. The coordinator proposes a Conventional Commit message in English, agrees on a branch with the user and obtains approval before committing. Follow the branch and pull request workflow in the README. Specialist assignments confer no authority to commit, push or publish.

## Resuming work

Keep shared rules in this file and role-specific instructions in the corresponding profile. When resuming a task, locate the latest accepted decision in the log, official diagram or code and check it against the current files. Identify open proposals and checks that still need to run.
