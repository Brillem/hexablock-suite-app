@AGENTS.md

## Using the shared skills in Claude Code

Start `claude` from the root of `hexablock-suite-app`. The checked-in entry points under `.claude/skills/` load the shared skills in `.agents/skills/` on Windows, macOS, and Linux. Enter a command at the start of your message, for example `/setup-matt-pocock-skills` to check the current checkout or `/grill-with-docs` to discuss a design decision. The setup command lists all available workflows.

Make workflow changes in the shared skill. When changing its name, description, or invocation policy, update the corresponding Claude entry point and Codex metadata together.

## Project roles

Use the project roles when the [orchestrator workflow](docs/ORCHESTRATOR.md) calls for them. The Claude profiles load the same role instructions as the Codex profiles. In Claude, the `ai_usage_reviewer` role is named `ai-usage-reviewer`. For approved implementation work handled directly in the main conversation, read the [implementer profile](.codex/agents/implementer.toml) before editing.

[Claude Code skills](https://code.claude.com/docs/en/skills) · [Project instructions](https://code.claude.com/docs/en/memory) · [Project subagents](https://code.claude.com/docs/en/sub-agents)
