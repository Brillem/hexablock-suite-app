# AI Usage

This document records how generative AI tools are used in this repository, as required by the course
guidelines (section 7). The team remains responsible for every line of code, whether or not it was
AI-assisted.

## Tools

| Tool | Model / version | Role in the workflow |
|------|-----------------|----------------------|
| Claude Code | Claude Opus 5.5 | Repository scaffolding, documentation templates and architecture diagram drafts |
| OpenAI Codex | GPT-6.2 Astra | Project coordination, agent configuration and AI usage review |
| Copilot SDK in VS Code | GPT-6 Luna | Developer tooling and repository workflow |
| Antigravity | Antigravity (Google DeepMind) | UML-to-code parity auditing, official draw.io class diagram updates, bug diagnosis, Flutter UI fixes, regression tests and AI usage documentation |

## Usage log

### 1. Repository scaffolding

- **Task:** Create the initial repository structure (README template, license, AI usage log, docs folder).
- **Tool:** Claude Code (Claude Opus 5.5).
- **Prompt (faithful paraphrase):** "Create the game application repository as described in the project
  statement and push it to my GitHub account. We will use Flutter for the app and Node + TypeScript for
  the backend."
- **Result:** Initial README with the mandatory sections as placeholders, MIT license, this file,
  `docs/EXTENSIBILITY.md` placeholder and pull request template.
- **Team modifications:** _TODO_
- **Lessons learned / limitations:** _TODO_

### 2. Clean Architecture layer diagram

- **Task:** Draft the Clean Architecture layer diagram for the game client.
- **Tool:** Claude Code (Claude Opus 5.5).
- **Prompt (faithful paraphrase):** "Start with the layer diagram. Keep generics in mind (for example, the
  geometry could change from hexagon to another shape and the logic must still work), the design
  patterns, and Clean Architecture. Give it to me in draw.io."
- **Result:** Draft of four nested layers with the generic engine in the domain, a coordinate type
  parameter `C` that makes the cell geometry swappable, and the GoF patterns tagged per component.
  Delivered as `docs/diagrams/clean-architecture.drawio` plus an SVG export.
- **Team modifications:** _TODO_
- **Lessons learned / limitations:** _TODO_

### 3. Layer diagram fixes and class diagram

- **Task:** Bring the layer diagram in line with section 4.2 (dependency arrows, layer color legend, ports and
  adapters) and draft the class diagram in draw.io.
- **Tool:** Claude Code (Claude Opus 5.5).
- **Prompt (faithful paraphrase):** "Fix it and make me the class diagram in draw.io that you offered. Also tell
  me how to view the .drawio file in the browser."
- **Result:** Layer diagram with dependency arrows, a layer legend and adapter → port links. Class diagram
  draft with six pages (geometry and board, engine, variability contracts, variants, use cases, adapters),
  UML template notation and `«bind»` relationships, exported to SVG with draw.io's own renderer.
- **Team modifications:** _TODO_
- **Lessons learned / limitations:** _TODO_

### 4. Configure project agents and the review workflow

- **Date / commit:** Setup on 2026-11-20. Approved commit message: `chore(agents): configure project roles and review workflow`.
- **Task:** Define how the team approves, implements, reviews and records work on the game core.
- **Tool:** OpenAI Codex (GPT-6.2 Astra).
- **Prompt (faithful paraphrase):** Set up agents for design and draw.io, implementation and unit tests, and review and AI usage logging. Discuss changes with me first. Follow the instructor's clarification on design patterns, use the official diagram I supplied and keep my teammate's earlier diagram.
- **Result:** Codex created `AGENTS.md` and three project profiles under `.codex/agents/`. The team reviews each delivery before the reviewer records it. The coordinator then proposes a commit message and agrees on a branch with the team.
- **Team decisions and revisions:** The team identified `../Solución HexaSuite.drawio` as the official editable source and kept `docs/diagrams/class-diagram.drawio` as a historical reference. The instructor requires SOLID, Strategy and Abstract Factory and treats the other patterns as optional. The user accepted the initial setup, then requested English for repository content and Spanish for conversations. Codex translated the agreements and profiles and renamed the three agents in English. The user accepted the English revision and approved the commit. On 2026-11-21, the user chose to commit this setup directly to local `main` because it precedes work on game logic. This decision applies to the initial agent configuration.
- **Verification and lessons:** The profiles passed TOML parsing. Git listed the shared instructions and all three profiles. The official diagram lives outside the client repository, so the team must review its edits separately from the Git diff.

### 5. Move the official diagram into the repository and restore the Flutter workspace

- **Date / commit:** 2026-11-22. `docs(architecture): add the official class diagram and record workspace setup`.
- **Task and tool:** OpenAI Codex helped move the editable diagram and diagnose two local environment issues reported during review.
- **Prompt (faithful English paraphrase of successive requests):** Move the official draw.io file into the repository's docs folder and update the agent instructions. VS Code is reporting an error on startup. Install the matching Flutter SDK. Another error remains in the Android project. Record the full task and commit it.
- **Diagram delivery:** Moved `../Solución HexaSuite.drawio` to `docs/Solución HexaSuite.drawio`. Updated `AGENTS.md` with the new path and changed `.codex/agents/designer.toml` to refer to those shared instructions. The teammate's earlier diagram remains at `docs/diagrams/class-diagram.drawio`. The XML parsed successfully and the SHA-256 digest matched the original.
- **Flutter diagnosis and resolution:** VS Code selected Flutter 3.35.1 with Dart 3.9.0. The project requires Dart `^3.13.7`. The user approved installing Flutter 3.47.9, the version pinned in CI, alongside the existing SDK. Codex verified the official archive checksum and configured a separate local VS Code workspace. With Dart 3.13.7, `flutter pub get --enforce-lockfile` succeeded.
- **Android diagnosis and resolution:** After dependency resolution succeeded, the user reported a remaining Gradle error. The Java extension log traced the line 19 diagnostic to an earlier failed installation of Android NDK 28.2.13676358. That version was already installed. Codex resynchronized the project and reloaded VS Code. Gradle completed `:app:help` and the editor showed zero errors and warnings.
- **Review and limitations:** The user accepted the result and requested this entry. A TLS failure during a Flutter tag lookup and restricted cache access complicated local verification. The SDK and editor workspace are machine-local. Verification covered dependency resolution, Gradle configuration and editor diagnostics. An APK build and device run were outside this check.

### 6. Review scoring, game results and player progress

- **Date / commit:** 2026-11-23. Reviewed through 2026-11-24. Commit pending.
- **Task and tool:** The team used OpenAI Codex to model scoring and progress in `docs/Solución HexaSuite.drawio` and to review the team's subsequent edits to identifiers, engine states and end-of-game results.
- **Prompt (faithful English paraphrase):** Show how a finished game becomes saved progress in each mode. Keep all four scoring policies and the relevant use cases on the main page. Use English for class names and members and Spanish for the notes. I want the engine to be the entry point for use cases: it delegates the outcome decision to the rules and result construction to the context. Review the changes I made and start the usage log.
- **Scoring and progress:** Each score policy calculates a move's score delta. At the end of a game, Lines and Merge use `ScoreResult` to record the final score, including zero. Sort uses `SortResult` to record a completed level on victory. Fit uses `FitResult` to record a star rating on victory. The progress strategy translates the result. `SaveProgressUseCase` writes an entry when the strategy produces one. Level loading and player progress lookup have separate repository ports.
- **Team decisions and edits:** The team placed `gameID: GameID` on `GameContext` and `levelID: LevelID` on the Fit and Sort contexts. The diagram identifies individual runs with `GameID` and lists the four modes in `HexaModes`. The team added five engine states. After resolution, the engine maps the three possible `GameOutcome` values (`PLAYING`, `VICTORY`, `DEFEAT`) to states. Pause and resume are engine operations. The intended contract allows use cases to request a final result through the engine only after victory or defeat.
- **AI output corrected during review:** An earlier edit removed `SortScorePolicy` and `FitScorePolicy`. The user caught this by comparing screenshots. Both policies are present again on the main page. At the user's request, Codex also moved the progress classes onto that page and revised the new explanatory notes in Spanish with the requested signature.
- **Open findings in the saved diagram:** (1) The context's parameterless `getEndGameResult()` has no visible source for the outcome required by `SortResult` and `FitResult`. The state interface also takes a move and rules without showing how it supplies the current context to the rules. (2) Saving accepts a run's `GameID` separately from the result, while the repository and progress lookup take a `string` named `gameId`. The contracts still need to distinguish recording one run from querying a player's history by mode. `LevelRated.levelId` is also a `string`, although `FitResult.levelId` is a `LevelID`. (3) The engine gained a fourth type parameter, `TResult`; the note listing its four variant bindings still shows three. The factory and history bounds also reference the earlier form of `GameContext`.
- **Verification and lesson:** Reviewed the official diagram against the previous commit and inspected its XML. The single page contains all four score policies, the progress use cases and the five concrete states linked to `StateEngine`. Tracing a Fit victory from the rule to a stored level rating exposed missing information at method boundaries that a list of classes alone would miss. This review covers the design. Runtime transitions and persistence still require implementation and tests.
- **Follow-up review, 2026-11-24:** The revised diagram uses `RunID` for a single attempt, carries `LevelID` through to `LevelRated`, and passes the context to each state when applying a move. The state interface now accepts the outcome when retrieving the result, but the context still has no parameter for that outcome, and the terminal states have no explicit path to the final context. Looking up player progress across attempts still requires a mode-level query. The level lookup takes both a run and a level identifier, although the level identifier already includes its mode. The generic type annotations noted above are still pending. These are UML findings awaiting team review.
- **Latest diagram review, 2026-11-24:** All five engine states now receive the outcome and the final context in `getEndGameResult`. The concrete contexts accept the outcome and declare their variant-specific result types. The progress use case and repository both query by player and mode. The progress repository returns `ProgressInfo`. The team chose to specify the return type of `LoadProgressUseCase.execute` later. The final diagram defines `ILevelRepository.load(levelId: LevelID): Level`, so the same level definition can be loaded across attempts. The team deferred the `changeScore` event contract to a separate commit.

### 7. Pass scoring events to `GameRules.changeScore`

- **Date / commit:** 2026-11-25. Commit pending.
- **Tool and task:** OpenAI Codex updated the scoring contract in `docs/Solución HexaSuite.drawio`.
- **Prompt (faithful English paraphrase):** Change the scoring method's signature in the diagram. Leave movement and its result for a separate discussion with the team.
- **Result:** Added `events: GameEvent[]` to `changeScore(context: TContext, events: GameEvent[]): TContext`. This gives the rules both inputs required by `IScorePolicy.calculateScoreDelta`.
- **Team decision:** The team approved the signature and deferred deciding which component produces each event and what `applyMovement` should return.
- **Verification:** The saved diagram parsed successfully. Comparing it with the previous version confirmed that the new parameter was the only UML change.

### 8. Build initial boards from levels or seeded generation

- **Date / commit:** 2026-11-25. `docs(architecture): model level and seeded board construction`.
- **Tool and prompt (faithful English paraphrase):** The team asked OpenAI Codex to adapt the board builder for saved level layouts and random initial boards of a given radius. Use independent UML shapes styled like the existing classes and explain what the seed can reproduce.
- **Design:** For a level, the factory supplies its shape and initial cell values. For generation, it selects the radius and calls `withGeneratedValues(source, seed)`. The mode-specific `IBoardValueSource` chooses initial values for cells within that shape. Reproducing the same layout requires the same cells, generator configuration and seed. Subsequent piece draws use their own source.
- **Team revision and review:** The initial revision introduced `TBoard`. Review found that the interface promised a specific board subtype while the implementation returned `IBoard<TCellValue>`. The team resolved this by removing `TBoard` and using the cell value type as the sole generic parameter. The saved diagram confirms that `IBuilder<TCellValue>` and `BoardBuilder<TCellValue>` both declare `build(): IBoard<TCellValue>`.
- **Verification:** The official draw.io XML parsed successfully. The builder and its interfaces are independent shapes on the main layer. Cell identifiers are unique and parent and connector references resolve. Reproducibility was reviewed at the design level.

### 9. Fuse Merge tiles inside the slide move

- **Date / commit:** 2026-11-26. `docs(architecture): fuse tiles inside the Merge slide move`.
- **Tool:** Claude Code (Claude Opus 5.5).
- **Prompt (faithful English paraphrase of successive requests):** Review the open pull request and my teammate's comments. For Merge, which step does the move perform and which does the resolution perform? Does it make sense for the move to fuse tiles? Apply what we agreed to the official diagram on a new branch.
- **Discussion:** The instructor clarified that a Merge move slides a single tile, not the whole board. Claude Code noted that a collision decides where the tile stops, so fusing in the resolution would require the context to remember which tile moved and in which direction. It also noted that the generic `SlideMovement<TCellValue, TContext>` cannot double an arbitrary cell value, and recommended a Merge-specific move.
- **Team decisions:** The move slides the tile and fuses it on collision with an equal tile, emitting `TilesMerged`. The resolution only spawns a new tile (2 or 4) and checks the end of the game. A fused tile cannot fuse again in the same move, so a move emits at most one `TilesMerged`. A move that changes nothing is invalid.
- **Diagram delivery:** Renamed `SlideMovement` to `MergeSlideMovement` bound to `number`, `MergeContext` and the new `SlideTile` move (`origin` and `direction`). Updated `MergeResolution`, `MergeFactory`, the generic bindings note and the move proposal note, and added a note explaining the decision. The edit changed the XML text in place to keep existing identifiers and connectors.
- **Verification:** The XML parsed successfully. The number of overlapping shapes stayed at seven, all pre-existing. The affected classes, the new dependency and the note were inspected in the draw.io viewer.
- **Open points:** The movement still returns `ResolutionResult`, and `GameRules.applyMovement` still discards the events. The team has not yet agreed on how movement and resolution events are combined.

### 10. Enforce scoped Conventional Commits

- **Date / commit:** 2026-11-27. `chore(ci): enforce scoped Conventional Commits`.
- **Task and tool:** Configure Commitlint and Husky to validate commit messages and require a scope.
- **Prompt (faithful paraphrase):** "Install and configure Commitlint and Husky to enforce Conventional Commits. Make the scope mandatory. Record the AI-assisted work, commit the changes and open a pull request following the repository's examples."
- **Result:** Added Commitlint's CLI and conventional configuration and Husky as development dependencies. The `commit-msg` hook rejects messages without a scope. The `prepare` script installs Husky for each clone. Updated the README with the Node.js 22.12+ prerequisite and hook setup, and ignored `node_modules`.
- **Team decisions and revisions:** The user asked that scope be mandatory. Scope values remain unrestricted; the conventional configuration supplies the allowed commit types. The installed Commitlint version requires Node.js 22.12 or newer, so the documented prerequisite was corrected from 20+ to 22.12+.
- **Verification:** `npm install --save-dev @commitlint/cli @commitlint/config-conventional husky` completed and reported zero vulnerabilities. `npm install --offline` completed and ran the Husky `prepare` script. The Git hook accepted `feat(engine): require commit scopes` and rejected `feat: require commit scopes`. `git diff --check` passed. Attempts to run `flutter analyze` and `flutter test --coverage` could not start because `flutter` is not available in the command environment.
- **Limitations:** Flutter analysis and tests remain unverified in this environment because the Flutter executable is unavailable.

### 11. Model tray refills and movement results

- **Date / commit:** 2026-11-29. `docs(architecture): model tray refills and movement results`.
- **Task and tool:** The user asked OpenAI Codex to add tray operations to the Lines and Sort contexts and update the return type of `GameRules.applyMovement` in the official UML.
- **Team contribution:** The team's working diagram already defined the variant factories and `TurnStepResult<TContext>`, carrying the context and events from movement and resolution. The user requested a separate commit for that baseline.
- **Design decision:** Each variant's resolution decides when to replenish its tray and asks its piece source for the next pieces. The context owns the tray. Both contexts expose `isTrayEmpty(): boolean`. In Lines, `refillTray` accepts `Piece<Color>[]`; in Sort, it accepts `Piece<Stack>[]`. Both operations return `void`.
- **Original change:** Codex changed the success type of `GameRules.applyMovement` from `TContext` to `TurnStepResult<TContext>`.
- **Error and correction:** The user identified that Codex carried the movement step's return type across the wrong boundary. `Movement.applyMovement` must provide a `TurnStepResult<TContext>` on success so `GameRules.applyMovement` can use its context and events while coordinating movement and resolution. The corrected `GameRules.applyMovement` contract is `Either<Error, TContext>`. On success it returns the final context to the engine after completing the turn.
- **Verification:** Both draw.io files parsed as XML. Comparing all 237 cells against the team's baseline showed changes only to `LinesContext`, `SortContext` and `GameRules`. The review covered UML contracts.

### 12. Fix review findings in the variant factory diagram

- **Date / commits:** 2026-11-29. `docs(architecture): restore diagram cell ids` and `docs(architecture): fix variant factory contracts and names`.
- **Tool:** Claude Code (Claude Opus 5.5).
- **Prompt (faithful English paraphrase of successive requests):** Review pull request 8 and explain each finding. Fix all the problems, using the `I` prefix for interfaces, and approve and merge the pull request first if that is needed.
- **Review findings:** Claude Code compared the diagram on `main` with the pull request cell by cell. It reported that every cell id had been regenerated, that `IVariantFactory` created the context twice (`createInitialState` and `createGameContext`), that its bound still read `GameContext<TCellValue>`, several naming errors, an edge without a source, unconnected configuration classes, mixed `i`/`I` interface prefixes and a pull request description that covered only one commit.
- **Team decisions:** The user accepted removing `createGameContext()`, since `createInitialState` already returns the concrete `TContext`, which is a `GameContext`. The user chose the `I` prefix for every interface. The user authorized updating the description of pull request 8, approving it and merging it before the fixes.
- **Diagram delivery:** The first commit maps every cell back to its id before pull request 8 and removes a fixed offset of (90.4, 223.4) that had moved the whole canvas; cells added in that pull request keep their new ids. The second commit removes `createGameContext()` from `IVariantFactory` and the four factories, changes the bound to `GameContext<TCellValue, TResult, TContext>`, fixes `IProgressMode` to `IProgressModel<TResult>` with each factory's result type, renames `iLevel` and `iBoardShapeSpec` to `ILevel` and `IBoardShapeSpec`, replaces `Coord` with `Coordinate` and `BoardShapeSpec` with `IBoardShapeSpec`, connects `CustomBoardShape` to its interface and adds a dependency from each factory to its `TConfig`.
- **Verification:** The XML parsed with 242 unique ids and no dangling references. After restoring the ids, the diagram differed from its version before pull request 8 by 144 lines instead of 880, and the cell texts, styles and relationships matched the merged version. The factory frame was inspected in the draw.io viewer.
- **Open points:** `FitLevel` and `SortLevel` remain `<<interface>>` with private attributes; the team has not decided whether they are value objects. Four edges elsewhere in the diagram still lack a source or target, as before pull request 8.

### 13. Model game startup and authorization

- **Date / commit:** Work began on 2026-11-30 and was reviewed on 2026-12-01. Commit pending on `docs-modify`. Proposed message: `docs(architecture): finalize typed game startup design`.
- **Task and tools:** The team used OpenAI Codex to discuss and model application startup and authorization in `docs/Solución HexaSuite.drawio`. GPT-6.2 Astra supported the simplification discussion, GPT-6.2 Sol coordinated the UML revisions and verified the closing revision. GPT-6.1 Terra drafted the usage reviews. The designer profile specifies GPT-6.2 Astra, while the effective model of the designer execution is unconfirmed. The model used for the initial recovery discussion is also unconfirmed.
- **Prompt (faithful English paraphrase of successive requests):** Trace starting a Merge game, making the first move, leaving and continuing, and compare the flow with Fit. Consider rebuilding the engine from `SavedGameDto` and keeping a live instance. The flow has become complicated, so postpone recovery and focus on two `ICommandHandler` use cases, variant selection without an if/else chain, and a justification based on the assignment. Implement only the UML. Classify types and roles by layer using yellow for domain, purple for use cases, green for adapters and blue for infrastructure. Copy the `DOMINIO` style, use white connectors and 30 pt arrowheads, and bring the elements and authorization together in `DIAGRAMA COMPLETO`. Later requests removed two swimlanes while retaining their contents, refined the DTO representation and asked for clearer alternatives and types. Provide a commit message for the user to make their own commit.
- **Earlier design and review:** The prior diagram included `StartGameInput`, `PreparedGame`, `FindSavedGameUseCase`, `ResumeGameUseCase` and a session-memory snapshot adapter. The user had clarified that a player should be offered a choice when a saved game exists. The walkthrough of a Merge start, first move, exit and continuation compared reconstructing the engine from `SavedGameDto` with retaining a live instance, and considered the corresponding Fit flow. The user judged the flow too complex and deferred recovery while the team concentrated on startup and authorization.
- **Startup direction:** `StartRunUseCase` receives a mode and concrete free-play options through `StartRunCommand<TDetails>`. `StartLevelUseCase` loads a level by `LevelID` through `ILevelRepository`. Both cases construct `StartGameInput<Object>` from the data they obtain and pass it to the registered entry. A registry selects a generic `GameModule` with a factory and mapper for `TConfig`. A generic `GameEngine` supports the flow. The design retains `RunID`, both startup use cases implement `ICommandHandler`, and authorization applies where required. Recovery remains deferred. The user approved the proposal and requested the UML work.
- **Subsequent decisions:** The user proposed composition after reviewing the professor's generic context example and specified concrete DTOs that expose data. The user then asked how the alternatives were constructed, why the level repository returned `Object`, and where the startup types were resolved. The final UML puts shared level fields and concrete variant details in `LevelDto<TLevelDetails>` and exposes `LevelDto<Object>` through the shared repository port. Each registered entry validates the details once and passes a typed `StartGameInput<TDetails>` to `GameModule`. Concrete payload DTOs represent the cell and state alternatives. A cell uses `kind` and a snapshot uses the result's mode to identify the payload. At the user's request, two swimlanes were removed and their contents were retained.
- **AI output corrected during review:** Codex initially chose custom colors and then adjusted a dark palette. The user reported that the rendered tabs still differed from page 1. Codex copied page 1's box, note, connector and canvas styles to the five application tabs, preserving connector routing and using 30 pt markers. XML checks at that stage confirmed the copied styles, all 34 application connectors, and preservation of content and geometry during that style pass. The user accepted that result. Later, the user observed black connectors even with `strokeColor=#FFFFFF`. A draw.io check showed `rgb(18,18,18)` from theme adaptation. Codex changed the style to `light-dark` with white in both alternatives, and both the example and actual rendering were checked. In a later DTO revision, Codex added getters and a constructor. The user identified these as inconsistent with the preferred public-data representation, and they were removed from 13 DTOs. Codex also proposed a shared interface for the composed DTOs. The user questioned its necessity with the professor's example. The revision adopted concrete details DTOs and placed the operation in the module contract.
- **Verification and limitations:** Opened the final diagram in draw.io in dark mode and checked the rendered startup and DTO boxes and white strokes. XML validation confirmed 21 concrete DTOs with public data and no operations, the typed startup and level contracts, valid references, and 125 white connectors with 30 pt end markers. The existing domain page, startup handler realizations, and existing authorization relationship were preserved. The UML documents startup and authorization. Recovery and runtime behavior remain open.
- **Lesson:** Walking through a concrete player journey exposed complexity at the boundary between startup, the first move and recovery. The team narrowed the design to the two startup use cases and deferred the recovery decision. Reviewing the rendered diagram also showed that an XML color value alone did not establish the visible connector color under draw.io theme adaptation.

### 14. Model game moves, the active session and undo

- **Date / commit:** 2026-12-01. Commit pending on `docs-modify`. Proposed message is `docs(architecture): model game moves and undo`.
- **Task, tool and models:** The team used OpenAI Codex to model movement, Fit placement and removal, and undo in the editable UML. GPT-6.2 Sol coordinated the design and verification. The designer subagent drafted diagram revisions. Its repository profile specifies GPT-6.2 Astra, and the effective model for those runs remains unconfirmed. An AI usage reviewer drafted the final record. Its repository profile specifies GPT-6.1 Terra, and its effective execution model was unconfirmed.
- **Prompt (faithful English paraphrase):** Trace a move from the UI through `ApplyMoveUseCase`, the engine, its state, the movement and resolution rules, and scoring. Pass the piece ID and anchor for placement so the domain owns the actual shape. Return the final snapshot, implement the existing `ICommandHandler` contract, and keep the new boxes with authorization on `DIAGRAMA COMPLETO` using the agreed layer colors and white connectors. In the Fit review, keep the rules on one movement strategy, put rotation steps on placement, support removal by piece ID and undo as its own use case, and derive the tray without storing a duplicate collection of pieces.
- **Team decisions:** A successful start installs one in-memory application session that owns the same engine used for later moves. The user approved `StateEngine.canApplyMovement()` with a defined answer for every concrete state and requested entry 14 after the merge renumbered the startup record. The team initially chose a separate Fit rotation command. After reviewing its cost, the user chose to include rotation in placement so it counts as one move. The user accepted separate actions for removing a selected piece and restoring the previous turn through undo.
- **Movement result:** The use case gets the active session, which maps the data-only command details into a domain move. The engine checks whether the current state admits a move before entering `ResolvingState`. The rules apply movement and resolution, gather both sets of events, and apply the scoring delta once. The engine confirms the resulting context and evaluates the outcome. The session reuses the startup projection to return `Either<Error, GameSnapshotDto>` with the board and the values the UI needs.
- **Fit and undo result:** Each `FitMove` prepares a plan through polymorphism. `GameRules` keeps one `DragAndReplaceMovement` strategy. That strategy composes `IPieceRotation` with `Rotate` using the hex geometry or `NoRotate` for a mode that only accepts zero steps. `PlaceFitPieceDto` carries the piece ID, anchor and rotation steps. `FitContext` keeps a single catalog keyed by piece ID and derives the tray from board occupancy. Removing a selected piece clears its cells and preserves its orientation. The authorized `UndoMoveUseCase` is a separate `ICommandHandler`. It asks the active session to undo, the engine restores the previous confirmed context from `History`, and the session returns its snapshot.
- **AI output corrected during review:** Codex proposed an exhaustive subtype switch inside `DragAndReplaceMovement`. The user identified that every new Fit action would require modifying this shared strategy and rejected the proposal on Open/Closed Principle grounds. The revised UML delegates planning to each move through `FitMove.plan` and keeps plan application in the movement strategy.
- **Verification and limitations:** XML validation covered both pages, handler realizations, state guard values, layout, references, and all 141 fixed-white connectors with 30 pt end markers on the complete page. The placement and undo blocks were also reviewed in draw.io. These changes document UML contracts only. Typed mapper strategies were discussed and remain a proposal. The current movement mapper accepts `Object`. The source of elapsed time in Fit and recovery after closing a game remain open.
- **Lesson:** The Fit example of placing A and B, removing A, and undoing that removal clarified the two operations. Removal changes occupancy for the selected piece and leaves B placed. Undo restores the whole prior context with both pieces placed. Deriving the tray from the catalog and the board keeps availability consistent when restoring that context.

### 15. Remove RunID from the progress design

- **Date / commit:** 2026-12-02. Commit pending on `docs/remove-run-id`.
- **Task, tool and model:** The user asked Claude Code (Claude Opus 5.5) whether `RunID` was still needed after the backend progress contract was agreed, and then to remove it from `docs/Solución HexaSuite.drawio`.
- **Prompt (faithful English paraphrase):** The startup design does not match the backend contracts. Do you think `RunID` can still be removed? Remove it; I will tell my teammate afterwards.
- **Analysis:** `RunID` appeared only as a `GameContext` field, its own class with a note explaining that it distinguishes runs when saving Lines or Merge, and the `runId` parameter of `IProgressRepository.save` and `SaveProgressUseCase.execute`. No startup, move or undo element used it. The backend contract keeps one progress record per player and game and merges each entry by best result, which makes uploads idempotent and removes the need to tell runs apart.
- **Result:** Both pages drop the `runID` field, the `RunID` class, its note and the two composition connectors. `save` and `execute` now take `mode: HexaModes`, matching `load`. `playerId` remains pending a separate decision.
- **Verification and limitations:** A raw-XML script removed the six cells by id and preserved every other id. The file parses as XML, no `RunID` reference remains, and no connector points to a missing cell. The teammate who introduced `RunID` has not yet confirmed the removal.

### 16. Build the functional prototype on the domain entities branch

- **Date / commits:** 2026-12-02, branch `feat/game-engine` on top of `feat/domain-entities` (b5532ce): bcc6b2d, 3322d30, 7a98f46, 03b9e94, cbcc0f6, 03f52e7, bc5accc, fb1f2a7, ca2b19d, b077a21, 1f18585.
- **Task, tool and models:** The user asked Claude Code (Claude Opus 5.5) whether a functional prototype was feasible, then to build it on the teammate's branch and fix what it found. The coordinator wrote the engine core, Hexa Lines, the application layer, the adapters and the use-case tests. With the user's permission it delegated Hexa Merge, Hexa Sort, Hexa Fit, the level files, the Flutter UI and the diagram update to parallel subagents (same model) with disjoint files. The coordinator re-ran every subagent's checks before committing.
- **Prompt (faithful English paraphrase of successive requests):** Review the repository and tell us whether we can build a functional prototype by completing the code. You are free to design the UI. Build on the teammate's branch and fix what you see. In the app repository only use cases get tests: follow the two testing classes and Robert Martin's philosophy. Delegate to subagents if efficient. Add what is needed to the diagram and record the work.
- **Review of the teammate's branch:** The foundation matched the UML. Fixes: `LinealIterator` skipped holes in custom boards (a line across a hole read as one line), `withGeneratedValues` erased values set with `setInitialValue`, and no `Either` type existed for rule failures.
- **Result:** A generic `GameEngine` with the five states and `History`, `GameRules` composing movement, resolution and score strategies, and the four variants built only through `IVariantFactory`. Fifteen Fit levels and six Sort levels follow the backend level contract; an exact-cover solver proved every Fit level solvable. The application layer implements the start, move, undo and progress use cases with the module registry, typed `GameModule` and `GameSession`, DTO mappers and a composition root. The UI draws every board with one `HexBoard` painter and talks only to the use cases.
- **Design additions to approve:** `TrayGameContext` shares the tray of Lines and Sort so one `DragMovement` serves both. `IElapsedTime` brings Fit's elapsed time into the domain without reading the clock. `GameSnapshotDto` gains `outcome` and `canUndo`. `GameModule` saves progress when a game ends. `ILevelRepository.load` is asynchronous. `RunID` was removed from the progress design.
- **Testing approach:** Seventeen use-case tests follow the course's test architecture: the test states the rule, `HexaSuiteTestApi` builds the scenario and runs the use cases, and `LevelFileMother` builds the data. The real game core runs behind the use cases; only the outer ports (level files, progress storage, clock, authorization) are replaced by in-memory fakes, so no mocks were needed. Domain code has no direct tests by team rule; subagents proved each variant with throwaway scripts outside the repository.
- **AI output corrected during review:** The first Lines factory cached piece sources in a map keyed by config objects without equality, which grew on every game; it now keeps only the current game's source. A mutation check showed that the engine's failure branch after validation is not reachable from the use cases, so no test pins it.
- **Verification and limitations:** `dart format --set-exit-if-changed lib test`, `flutter analyze` and `flutter test` (17 tests) pass. A temporary widget smoke test played all four variants at two phone sizes and was deleted. Raising the two-star threshold made the matching use-case test fail. Progress is stored only in memory, Fit time advances only when a move is made, and the UI has not been tried on a device.
- **Lesson:** Fixing the shared contracts first (engine, tray context, variant factory) let three variants be built in parallel without touching each other's files.

### 17. Model typed move handlers

- **Date / proposed commit:** 2026-12-09. Commit pending on `docs/typed-move-handlers`. Proposed message: `docs(architecture): model typed move handlers`.
- **Task and tools:** The team used OpenAI Codex to discuss and update the official UML. The coordinator used Codex based on GPT-6. The exact coordinator variant and the designer's inherited execution model were unconfirmed. The designer profile lists GPT-6.2 Astra. The AI usage reviewer was explicitly selected as GPT-6.1 Terra.
- **Prompt (faithful English paraphrase):** Why do the move and start commands use `Object`, and where do the casts occur? Discuss typed strategies and a registry that wires the handlers at startup. Update DIAGRAMA COMPLETO using the DOMINIO box style, the agreed layer colors, white connectors with 30 pt arrowheads, and an ICommandHandler realization. Record the work and prepare the files for a user-made commit.
- **Investigation and team decisions:** The review found an explicit `as TDetails` cast in the startup registry, a switch on the move DTO subtype in the Fit mapper, and a mode switch in the JSON repository. The `Object` used for output DTOs serves a distinct purpose. The team agreed to configure typed mapper Strategies and handlers for each supported action in a composition-root registry keyed by mode. A plain `Map<Type, V>` cannot infer a handler's DTO from its value, and Lines and Sort both use `PlacePieceDto`. When a game starts, the configured dependencies are bound to the shared variant session and supplied to the controller.
- **Design outcome:** The approved UML models `IMoveMapper<TDetails, TMove>`, one generic `ApplyMoveUseCase<TDetails, TMove>`, and a typed `IGameMoveSession<TMove>` concept. The generic handler remains an `ICommandHandler`, uses the same engine, and guards session identity. The change is confined to the `DIAGRAMA COMPLETO` page, retaining layer colors and white 30-point connections.
- **Review findings and lesson:** The old command signatures hid the concrete input type from the analyzer, so a command could type-check with a DTO for the wrong action. Supporting a new Fit action required extending the existing mapper's switch. Typed dependencies make the intended pairing explicit while retaining a shared move use case. The user approved the mode registry and the typed wiring before the UML edit.
- **Verification and limitations:** Validated both XML pages, the original DOMINIO page bytes, unique cell IDs, connector references, the ICommandHandler realization and all 170 fixed-white connectors with 30 pt end markers on DIAGRAMA COMPLETO. The edit also removed duplicated XML cells from the event cluster, retaining the first valid geometry for each ID. Startup and output redesign were discussed separately and are outside this change. No Dart implementation was included.

### 18. Implement core network, secure token storage, and SQLite local database

- **Date / commits:** 2026-12-10, branch `feat/core-network-storage`. Commits: `fix(levels): align sort levels 9 and 10 board radius with backend contract`, `feat(infrastructure): add core HTTP API client, secure token storage and SQLite local database`, and `docs(ai): record core network and local storage foundation in AI_USAGE.md`.
- **Task, tool and models:** The team formally opened the local persistence and networking scope in `AGENTS.md`. Antigravity (Google Deepmind) implemented the reusable infrastructure foundation and test suites using Gemini 4 Carbon (Medium) and completed verification, `AI_USAGE.md` logging, and PR closure using Gemini 4 Hydrogen (Low).
- **Prompt (faithful English paraphrase):** Build only the reusable infrastructure and pure-Dart ports for networking (`ApiConfig`, `IApiClient`, `HttpApiClient`), encrypted token storage (`ITokenStorage`, `SecureTokenStorage`), and versioned local SQLite storage (`LocalDatabase` with an Open/Closed `game_id` schema) for PR #1. Do not implement auth, progress, levels, or leaderboard use cases or UI yet. Follow the 3-level testing architecture (`given`/`when`/`then`) with `sqflite_common_ffi` in-memory integration tests.
- **Team decisions and result:** Added `http`, `sqflite`, `path`, and `flutter_secure_storage` in `pubspec.yaml` (`sqflite_common_ffi` in `dev_dependencies`). Created pure-Dart ports `ITokenStorage` and `IApiClient` (with `ApiResponse` and `ApiException` aligned to `{ "error": { "code", "message", "details" } }`) under `lib/application/ports/` without importing Flutter, HTTP, or SQLite packages. Implemented `ApiConfig` (reading `API_BASE_URL` via `String.fromEnvironment`, trailing-slash normalization, 15s default timeout), `HttpApiClient` (injectable `http.Client`, conditional `Bearer` injection, timeout/socket/HTTP error mapping with non-JSON fallback), `SecureTokenStorage` (`hexablock_jwt_token` key), and `LocalDatabase` (`version: 1`, `local_progress` and `cached_levels` keyed by open `game_id TEXT` without a closed `CHECK` constraint).
- **Testing approach:** Built 27 new tests under `test/infrastructure/` backed by reusable fakes (`InMemoryTokenStorage`, `FakeHttpClient`), Object Mothers (`ApiPayloadMother`, `LocalStorageMother`), and Testing APIs (`ApiConfigTestApi`, `HttpApiClientTestApi`, `SecureTokenStorageTestApi`, `LocalDatabaseTestApi`) using explicit `// Arrange` (`given...`), `// Act` (`when...`), and `// Assert` (`then...`), including a hypothetical fifth `game_id` (`hexa_blast`) to verify Open/Closed compliance.
- **Evidenced AI errors and corrections:** (1) Initial test files used `../../../_support/...` instead of `../../_support/...`; caught by the Dart compiler on the first TDD run and fixed immediately. (2) `flutter analyze` flagged 7 Dart 3.13 lints (`prefer_initializing_formals` and `use_null_aware_elements`) in the new code and test mother; all 7 were fixed before final verification.
- **Verification and limitations:** `dart format --output=none --set-exit-if-changed` passed on all 18 new files, `flutter analyze lib/domain lib/application lib/adapters lib/infrastructure test` reported `No issues found!`, and `flutter test` passed all `60` tests (33 existing application tests + 27 new infrastructure tests). `lib/domain/` and `HexaSuiteComposition` were untouched. End-to-end feature use cases and UI integration remain for subsequent PRs.

### 19. Integrate backend authentication, session persistence, and retro auth UI

- **Date / commits:** 2026-12-10, branch `feat/auth-integration` (stacked on `feat/core-network-storage`). Commits: `feat(auth): add auth use cases, authorization aspect and HTTP auth repository`, `feat(ui): wire auth composition and add retro login and register screen`, and `docs(ai): record auth integration and retro auth UI in AI_USAGE.md`.
- **Task, tool and models:** Antigravity (Google Deepmind) implemented the full authentication flow, retro UI, and test suites using Gemini 4 Neon (Medium), and completed the test-file split, `AI_USAGE.md` logging, and PR closure using Gemini 4 Hydrogen (Low).
- **Prompt (faithful English paraphrase):** Implement PR #2 (`feat/auth-integration`) stacked on `feat/core-network-storage`: pure-Dart auth DTOs, `IAuthRepository`, 4 auth use cases (`Register`, `Login`, `Logout`, `RestoreSession`), `AuthenticatedCommandAuthorization`, `AuthMapper` + `HttpAuthRepository` aligned 1:1 with `AuthResponseDto` in `openapi.yaml`, backward-compatible `HexaSuiteComposition` wiring, `AuthController`, EN/ES localizations, and a retro `AuthScreen` accessible from `HomeScreen`. Follow 3-level AAA (`given`/`when`/`then`) testing and split use-case tests into one file per use case.
- **Team decisions and result:** Verified `AuthResponseDto` (`{ "token": string, "user": { "id": string, "username": string } }`) in the sibling backend repository. Created pure-Dart `AuthCredentialsDto`, `AuthSessionDto`, `AuthFailure`, `IAuthRepository`, the 4 auth use cases, and `AuthenticatedCommandAuthorization` (preserving `_AllowUndo` and offline guest play). Implemented `AuthMapper` (JSON mapping, pure-Dart base64url JWT decoding with `exp` validation, and `ApiException` translation for `401`/`409`/`400`/`422`/connectivity) and `HttpAuthRepository`. Wired `HexaSuiteComposition` with an optional `IAuthRepository? auth` parameter, initialized `HttpAuthRepository` in `main.dart`, added `AuthController` + `AuthScope` with startup session restoration in `HexaSuiteApp`, and built `AuthScreen` + `HomeScreen` account chip using `FeltBackground`, `PixelPanel`, `PixelButton`, `RetroPalette`, and EN/ES `l10n`.
- **Testing approach:** Added 25 new 3-level AAA (`given`/`when`/`then`) tests across `register_use_case_test.dart`, `login_use_case_test.dart`, `logout_use_case_test.dart`, `restore_session_use_case_test.dart`, `authenticated_command_authorization_test.dart`, `http_auth_repository_test.dart`, and `auth_screen_test.dart`, backed by `InMemoryAuthRepository`, `AuthMother`, and dedicated Testing APIs.
- **Evidenced AI errors and corrections:** (1) `flutter analyze` flagged `prefer_initializing_formals` in `HttpAuthRepository` and deprecated `GlobalMaterialLocalizations`/`GlobalCupertinoLocalizations` imports in `AuthScreenTestApi`; both were fixed by switching to `this._clock` and `AppLocalizations.localizationsDelegates`. (2) Use-case tests were initially grouped in `auth_use_cases_test.dart` and were split into 4 individual files per user review.
- **Verification and limitations:** `flutter gen-l10n`, `dart format --output=none --set-exit-if-changed`, `flutter analyze test/application` (`No issues found!`), and `flutter test` (`85` tests passing: 60 previous + 25 new) all passed. `lib/domain/` was untouched. Live end-to-end calls against a running backend server remain for integration testing.

### 20. Fix AuthController analyzer warning for fold return inside try block

- **Date / commits:** 2026-12-10, branch `fix/auth-await-fold` (from `main`). Commits: `fix(auth): resolve unawaited Future warning in AuthController login and register` and `docs(ai): record AuthController analyzer fix in AI_USAGE.md`.
- **Task, tool and model:** Antigravity (Google Deepmind), using Gemini 4 Hydrogen (Low), fixed a CI `flutter analyze` warning introduced after merging `feat/auth-integration` (#36) into `main`.
- **Evidenced AI error and correction:** In `lib/ui/auth/auth_controller.dart`, `signIn` and `register` returned `result.fold(...)` directly inside an `async` `try` block. Because `signIn` and `register` return `Future<bool>`, Dart inferred `T = FutureOr<bool>` for `fold`, triggering `Returning a 'Future' without 'await' inside a try block`. Both callbacks are synchronous (`bool`), so assigning `final bool succeeded = result.fold<bool>(...); return succeeded;` resolved the inference without altering runtime behavior.
- **Verification:** `dart format --output=none --set-exit-if-changed lib/ui/auth/auth_controller.dart`, `flutter analyze lib/ui/auth/auth_controller.dart` (`No issues found!`), `flutter analyze` (0 warnings, 0 errors), and `flutter test` (`85` tests passing) all passed.

### 21. Implement local-first SQLite progress persistence and backend sync

- **Date / commits:** 2026-12-10, branch `feat/progress-local-sync` (stacked on `feat/auth-integration`, PR #36). Commits: `feat(progress): add local-first SQLite store, HTTP gateway, hybrid repository and sync use case`, `feat(ui): wire hybrid progress sync into composition, auth controller and auth screen`, and `docs(ai): record local-first progress persistence and sync in AI_USAGE.md`.
- **Task, tool and models:** Antigravity (Google Deepmind) implemented the Local-First + Store-and-Forward progress architecture, backend sync, and test suites using Gemini 4 Neon (High), and completed `AI_USAGE.md` logging and PR closure using Gemini 4 Hydrogen (Low).
- **Prompt (faithful English paraphrase):** Replace `InMemoryProgressRepository` at app startup with a Local-First SQLite + Store-and-Forward REST sync architecture behind `IProgressRepository` on `feat/progress-local-sync` (stacked on `feat/auth-integration`), aligned 1:1 with `openapi.yaml` (`GET /progress`, `GET /progress/{gameId}`, `POST /progress/{gameId}/entries`). Add `SyncProgressUseCase`, wire background sync into `AuthController`, and add a retro `SYNC NOW` button in `AuthScreen` with EN/ES localizations and 3-level AAA (`given`/`when`/`then`) tests.
- **Team decisions and result:** Verified `ProgressRecordDto`, `ProgressEntryDto`, `LevelProgressDto`, and `ProgressMapper` in the sibling backend repository. Created pure-Dart `sync_progress_dtos.dart`, `ILocalProgressStore`, `IProgressRemoteGateway`, and `SyncProgressUseCase` (skipping network for guests, batching up to 100 pending entries per `gameId`, marking `'synced'` on confirmation, and merging remote records without downgrading better local records). Implemented `ProgressStorageCodec`, transactional `SqliteProgressRepository` over `LocalDatabase` (from `feat/core-network-storage`, PR #35), `ProgressApiMapper`, `HttpProgressRemoteGateway`, and `HybridProgressRepository`. Wired `HexaSuiteComposition`, `main.dart`, `AuthController` background sync, and the `SYNC NOW` button in `AuthScreen` with EN/ES `l10n`.
- **Testing approach:** Added 15 new 3-level AAA (`given`/`when`/`then`) tests across `sync_progress_use_case_test.dart`, `sqlite_progress_repository_test.dart` (real in-memory `sqflite_common_ffi` including hypothetical fifth `gameId` `'blast'` for OCP), `http_progress_remote_gateway_test.dart`, and `hybrid_progress_repository_test.dart`, backed by `InMemoryLocalProgressStore`, `FakeProgressRemoteGateway`, `ProgressSyncMother`, and dedicated Testing APIs.
- **Evidenced AI errors and corrections:** No compiler or test errors occurred during implementation; `flutter analyze` confirmed zero issues in all new/modified files (only the pre-existing `package:flutter/material.dart` deprecation info in `auth_screen_test_api.dart`).
- **Verification and limitations:** `flutter gen-l10n`, `dart format --output=none --set-exit-if-changed` (25 files, 0 changed), `flutter analyze lib/domain lib/application lib/adapters lib/infrastructure test` (0 issues in new files), and `flutter test` (`100` tests passing: 85 previous + 15 new) all passed. `lib/domain/` was untouched. Live end-to-end sync against a running backend server remains for integration testing.

### 21. Implement offline-first SQLite level cache and remote level sync

- **Date / commits:** 2026-12-10, branch `feat/levels-remote-sync` (stacked on `feat/progress-local-sync`, PR #37). Commits: `feat(levels): add SQLite level cache, HTTP gateway, offline-first repository and sync use case`, `feat(ui): wire offline-first level sync into composition and level select screen`, and `docs(ai): record offline-first level cache and remote sync in AI_USAGE.md`.
- **Task, tool and models:** Antigravity (Google Deepmind) implemented the Offline-First level cache, incremental remote sync, and test suites using Gemini 4 Neon (High), and completed `AI_USAGE.md` logging and PR closure using Gemini 4 Hydrogen (Low).
- **Prompt (faithful English paraphrase):** Implement Offline-First level loading (bundled `assets/levels/` fallback + persistent SQLite `cached_levels` + incremental sync via public `GET /levels/{gameId}?updatedSince=...` and `GET /levels/{gameId}/{levelId}`) behind `ILevelRepository` on `feat/levels-remote-sync` (stacked on `feat/progress-local-sync`), aligned 1:1 with `StoredLevelResponseDto` in `openapi.yaml`, plus background and manual refresh in `LevelSelectScreen` with EN/ES localizations and 3-level AAA (`given`/`when`/`then`) tests.
- **Team decisions and result:** Verified `StoredLevelResponseDto` in the sibling backend repository. Created pure-Dart `level_sync_dtos.dart`, `ILocalLevelCache`, `ILevelRemoteGateway`, and `SyncLevelsUseCase` (querying `getLatestUpdatedAt`, fetching deltas via `updatedSince`, upserting into cache, and degrading cleanly on `ApiException`). Extracted DRY `JsonLevelRepository.parseLevelJson`, implemented `SqliteLevelCache` over `LocalDatabase` (from `feat/core-network-storage`, PR #35), `HttpLevelRemoteGateway` (`requiresAuth: false`), and `OfflineFirstLevelRepository` (merging bundled assets with cached levels ordered by `order ASC`). Wired `HexaSuiteComposition`, `main.dart`, and `LevelSelectScreen` background/manual refresh with EN/ES `l10n`.
- **Testing approach:** Added 13 new 3-level AAA (`given`/`when`/`then`) tests across `sync_levels_use_case_test.dart`, `sqlite_level_cache_test.dart` (real in-memory `sqflite_common_ffi` including hypothetical fifth `gameId` `'blast'` for OCP), `http_level_remote_gateway_test.dart`, and `offline_first_level_repository_test.dart`, backed by `InMemoryLocalLevelCache`, `FakeLevelRemoteGateway`, `LevelSyncMother`, and dedicated Testing APIs.
- **Evidenced AI errors and corrections:** No compiler or test errors occurred during implementation; `flutter analyze` confirmed zero issues in all new/modified files (only the pre-existing `package:flutter/material.dart` deprecation info in `auth_screen_test_api.dart`).
- **Verification and limitations:** `flutter gen-l10n`, `dart format --output=none --set-exit-if-changed` (22 files, 0 changed), `flutter analyze lib/domain lib/application lib/adapters lib/infrastructure test` (0 issues in new files), and `flutter test` (`113` tests passing: 100 previous + 13 new) all passed. `lib/domain/` was untouched. Live end-to-end sync against a running backend server remains for integration testing.

### 22. Integrate global remote leaderboard with AOP auth and retro UI

- **Date / commits:** 2026-12-10, branch `feat/leaderboard-integration` (stacked on `feat/levels-remote-sync`, PR #38). Commits: `feat(leaderboard): add leaderboard use case, mapper and HTTP repository`, `feat(ui): wire authorized leaderboard use case and add retro leaderboard screen`, and `docs(ai): record remote leaderboard integration and retro UI in AI_USAGE.md`.
- **Task, tool and models:** Antigravity (Google Deepmind) implemented the 100% remote global leaderboard integration, AOP authorization wiring, retro UI, and test suites using Gemini 4 Neon (Medium), and completed `AI_USAGE.md` logging and PR closure using Gemini 4 Hydrogen (Low).
- **Prompt (faithful English paraphrase):** Implement the 100% remote global leaderboard integration (`GET /leaderboard/{gameId}` with `requiresAuth: true`, no SQLite persistence / YAGNI) on `feat/leaderboard-integration` (stacked on `feat/levels-remote-sync`), protect `GetLeaderboardUseCase` with `AuthorizedCommandHandler` + `AuthenticatedCommandAuthorization`, and build a retro `LeaderboardScreen` accessible from `HomeScreen` with EN/ES localizations and 3-level AAA (`given`/`when`/`then`) tests.
- **Team decisions and result:** Verified `LeaderboardPageDto` and `LeaderboardItemDto` in the sibling backend repository. Created pure-Dart `leaderboard_dtos.dart`, `ILeaderboardRepository`, and `GetLeaderboardUseCase` (`ICommandHandler`) validating `levelId` (required `>= 1` for `fit`/`sort`, forbidden for `lines`/`merge`), `limit` (`1..100`), and `offset` (`>= 0`). Implemented `LeaderboardMapper` and `HttpLeaderboardRepository` (`requiresAuth: true`). Wired `AuthorizedCommandHandler` + `AuthenticatedCommandAuthorization<GetLeaderboardCommand>` in `HexaSuiteComposition` and `main.dart`, and built `LeaderboardScreen` + `HomeScreen` trophy button with EN/ES `l10n`. `LocalDatabase` and `lib/domain/` were untouched.
- **Testing approach:** Added 14 new 3-level AAA (`given`/`when`/`then`) tests across `get_leaderboard_use_case_test.dart` (7 tests including AOP auth), `http_leaderboard_repository_test.dart` (3 tests), and `leaderboard_screen_test.dart` (4 widget tests), backed by `InMemoryLeaderboardRepository`, `LeaderboardMother`, and dedicated Testing APIs.
- **Evidenced AI errors and corrections:** On the initial widget test run, `LeaderboardScreenTestApi.thenRowDisplaysStarIcons` failed because `find.byIcon(Icons.star_rounded)` expected a Material `Icon` widget, whereas `PixelIcon` renders custom 8x8 pixel bitmaps via `CustomPaint`. Caught by `flutter test` and fixed in `leaderboard_screen_test_api.dart` using `find.byWidgetPredicate((w) => w is PixelIcon && w.icon == Icons.star_rounded)`.
- **Verification and limitations:** `flutter gen-l10n`, `dart format --output=none --set-exit-if-changed` (17 files, 0 changed), `flutter analyze lib/domain lib/application lib/adapters lib/infrastructure test` (0 issues in new non-UI files), and `flutter test` (`127` tests passing: 113 previous + 14 new) all passed. `lib/domain/` and `local_database.dart` were untouched. Live end-to-end calls against a running backend server remain for integration testing.

### 23. Redesign the UI, add hand tutorials and resume saved games in every mode

- **Date / commits:** 2026-12-10, branch `feat/ui-tutorials`, PR #43 against `main`. It supersedes PR #42 (`feat/ui-redesign-preview`), whose redesign commits it contains, and merges `feat/local-save`. Commits in this stretch: `fix(levels): describe a level without starting it so its saved game survives`, `feat(ui): add hand tutorials and resume saved games in every mode`, and, from `feat/local-save`: `feat(tutorials): remember per-mode tutorial seen flag locally`, `refactor(tutorials): key seen tutorials by open tutorial id`, `feat(saved-games): store each mode's game in progress as a replay journal`, `feat(saved-games): record games and resume them in every mode`, `fix(saved-games): keep a finished game forgotten on checkpoint` and `fix(saved-games): stop recording after a failed resume`.
- **Task, tool and models:** Claude Code (desktop app), Claude Opus 5.5, coordinated the redesign, implemented the tutorials and the UI wiring for resume, and checked the screens on the iOS simulator. A separate Claude Code session implemented the saved-games ports, adapters and use cases on `feat/local-save`. That session's model is not recorded.
- **Prompt (faithful English paraphrase):** "Each tutorial should complete the intended event: Lines completes a line, Merge combines two tiles. Use the whole of level 1 for the Fit tutorial and use rotate right there. For that step, only place the hand over the rotate chip and remove the line, because it looks like a drag. Make game resume work in every mode." Follow-ups: the Sort tutorial lasts until a stack completes, finish the remaining resume UI, merge `feat/local-save`, and open one PR with everything against `main`.
- **Team decisions and result:**
  - **Tutorials, first play per mode, replayable from the pause menu:**
    - Lines guides placements until a line clears.
    - Merge points at a merge, or first at a slide that sets one up.
    - Sort level 1 guides placements beside matching stacks until a stack completes.
    - Fit level 1 is a full guided solve. The rotate step shows only the hand resting on the rotate button. Fit level 2 has no tutorial.
    - Seen tutorials are stored through `ITutorialProgressStore`.
  - **Resume:** a mode or the same level resumes its saved game automatically. The user did not ask for a Continue button. Restart starts fresh, the game is checkpointed on pause and when the app leaves the foreground, and Fit's clock continues from the saved seconds.
- **Testing approach:**
  - Planner tests in `tutorial_targets_test.dart` for line fill, merge slide, stack fill and Fit solution.
  - Controller and overlay tests for ending a tutorial only on its target event.
  - `game_controller_test.dart` covers resume, fresh restart, saved seconds and level mismatch.
  - `suite_tutorial_store_test.dart` covers the tutorial store.
  - An application test proves that describing a level keeps the saved game.
- **Evidenced AI errors and corrections:**
  1. **Wrong test expectation.** A `lineFill` test expected piece 1, but piece 0 also completed a line. `flutter test` caught it, and the test was fixed.
  2. **Misplaced ROTATE chip.** In tap mode the chip first sat over ROT R while the hand pressed ROT L, and later it covered the piece being rotated. Both were caught on the simulator. The chip was moved to sit just above the tapped button.
  3. **Level panel wiped the save.** The level panel started a level to count its pieces, which wiped the mode's saved game once starts were journaled. This was caught on the simulator when resume did nothing, and confirmed by reading `saved_games`. It was fixed with `DescribeLevelUseCase` and a regression test.
  4. **Finished game saved again.** Checkpointing after a game ended saved the finished game again. The Gentle AI review of the saved-games branch caught it, and it was fixed test-first in `fix(saved-games): keep a finished game forgotten on checkpoint`.
- **Verification and limitations:**
  - `flutter analyze` reported no issues, and `flutter test` passed 228 tests after the final merge.
  - On the iOS simulator, all four tutorials ran until their target event, and Fit level 3 resumed after the app was closed and reopened.
  - Lines, Merge and Sort resume are covered by tests only.
  - The game clock keeps counting while the pause menu stops the visible one, so a resumed Fit level can show more seconds than the screen showed. This behavior predates this work.
  - The saved-games review reported non-blocking notes: each move rewrites the whole journal, failed saves are not logged, and a transient read failure on resume discards the save.

### 24. Fix Android release INTERNET permission and session username restoration

- **Date / commits:** 2026-12-10, branch `fix/android-internet-and-session-restore` (from `main`). Commits: `fix(android): add INTERNET permission to main AndroidManifest for release builds`, `fix(auth): persist session username across app restarts when JWT omits username claim`, and `docs(ai): record Android INTERNET permission and session restore fix in AI_USAGE.md`.
- **Task, tool and model:** Antigravity (Google Deepmind), using Gemini 4 Neon (Low), resolved two real-device bugs found during `--release` APK smoke testing.
- **Evidenced bugs and root causes:** (1) `android/app/src/main/AndroidManifest.xml` lacked `<uses-permission android:name="android.permission.INTERNET" />`, blocking network calls in release APK builds (already added in the working tree). (2) On cold app restart, `HttpAuthRepository.restoreSession()` displayed `'player'` instead of the real username because the backend's `JwtTokenService.ts` signs only `sub`, `role`, and `exp` in the JWT payload (omitting `username`), while the client previously persisted only the raw JWT.
- **Changes and regression tests:** Added segregated pure-Dart port `ISessionMetadataStorage` in `i_token_storage.dart`, implemented it in `SecureTokenStorage` (`hexablock_session_username` key), updated `AuthMapper.sessionFromToken` to prioritize `persistedUsername`, and updated `HttpAuthRepository` to persist `username` on `login`/`register` and clear it on `logout()` or expired-token restoration. Added 4 new 3-level AAA regression tests covering cold restart with a backend-accurate JWT without `username`, logout cleanup, expired-token cleanup, and `SecureTokenStorage` username persistence.
- **Verification:** `dart format --output=none --set-exit-if-changed` (10 files, 0 changed), `flutter analyze` on all 10 touched files (`No issues found!`), full-repo `flutter analyze` (0 errors, 0 warnings, 0 linter infos beyond Flutter 3.47 `deprecated_member_use`), and `flutter test` (`134` tests passing) all passed. `lib/domain/` was untouched.

### 25. Resolve pull request merge conflicts and preserve AI usage entries

- **Date / branch / pull request:** 2026-12-11, `fix/android-internet-and-session-restore`, PR #41.
- **Task, tool and model:** Resolve the conflict with `main` while preserving all usage-log entries. GitHub Copilot; model not reported in this session.
- **Prompt (faithful English paraphrase):** "Resolve the merge conflicts in this pull request, keep every `AI_USAGE.md` entry, place this PR's entries just after the new entries from `main`, and add an entry describing this repair."
- **Result:** Merged `main` into the PR branch, retained the new tutorial and saved-games entry from `main` as task 23, placed this PR's Android and session-restoration entry immediately after it as task 24, and recorded this conflict repair as task 25.
- **Verification:** `git diff --cached --check` passed; no unmerged paths or conflict markers remain. `flutter analyze` and `flutter test` were not run because neither Flutter nor Dart is available in this environment.

### 26. Remove the adapter import from the level select screen

- **Date / commits:** 2026-12-11, branch `fix/ui-level-sync-adapter-import`, PR #47 against `main` (first opened as PR #44). Commits: `fix(levels): sync levels by mode so the level screen stops importing an adapter` and `docs(ai): record the level screen adapter import fix in AI_USAGE.md`.
- **Task, tool and model:** Claude Code (desktop app), Claude Opus 5.5, checked the code against the Clean Architecture dependency rule and fixed the one violation it found.
- **Prompt (faithful English paraphrase):** "What is still missing or needs review? For example, should we check whether the diagram violates Clean Architecture?" After the read-only check, the user approved fixing the violation in a separate PR.
- **Findings of the check:**
  - `lib/domain` and `lib/application` import no Flutter, storage, network, adapter or UI code.
  - `lib/ui/screens/level_select_screen.dart` imported `adapters/levels/level_json.dart` to turn a mode into the backend game id before syncing levels. This is the violation fixed here.
  - The UI also imports domain types. Simple values such as `HexaModes`, `LevelID` and `GameOutcome` were judged acceptable. `Stack` and `MergeResolution` remain open for the team.
  - The official diagram does not show the saved-games, tutorial, auth, leaderboard and level sync pieces. Updating it is left to the designer role and team approval.
- **Team decisions and result:**
  - `LevelGameIds` in the application layer now owns the mode-to-game-id names, and `LevelJson.gameIdOf` delegates to it.
  - `SyncLevelsUseCase.executeForMode(HexaModes)` syncs a mode's levels. `execute(String gameId)` is unchanged.
  - The level select screen calls `executeForMode`. No file in `lib/ui`, `lib/application` or `lib/domain` imports `lib/adapters`.
- **Testing approach:** A use case test, `should_sync_the_backend_game_id_of_a_level_mode`, checks that the Fit mode syncs the `fit` game id. Its RED run failed to compile because `executeForMode` did not exist.
- **Evidenced AI errors and corrections:** None recorded.
- **Verification and limitations:**
  - `flutter analyze` reported no issues, and `flutter test` passed 236 tests.
  - A `grep` for `/adapters/` in `lib/ui`, `lib/application` and `lib/domain` found no matches.
  - The diagram was not checked against the code.
### 27. Read Sort stack capacity and Merge spawn pace from snapshot DTOs

- **Date / commits:** 2026-12-11, branch `fix/ui-domain-internals`, PR #47 against `main` (first opened as PR #45). Commits: `refactor(ui): read stack capacity and spawn pace from snapshot DTOs instead of domain classes` and `docs(ai): record the snapshot DTO refactor in AI_USAGE.md`.
- **Task, tool and model:** Claude Code (desktop app), Claude Opus 5.5, removed the UI's last uses of inner domain classes found in the Clean Architecture check of entry 26.
- **Prompt (faithful English paraphrase):** "Fix the architecture issue." It refers to the UI importing `Stack` and `MergeResolution`.
- **Team decisions and result:**
  - `SortStateDetailsDto.stackCapacity` and `MergeStateDetailsDto.spawnEvery` carry the two rules, filled by the Sort and Merge mappers.
  - `TrayGameScreen` reads the stack capacity from the snapshot, so its `stackRoom` parameter was removed. `MergeScreen` counts moves to the next spawn from the snapshot.
  - The UI keeps importing simple domain values (`HexaModes`, `LevelID`, `GameOutcome`, `Either`, `GameError`, `ProgressEntry`), which the check judged acceptable.
- **Testing approach:** Two start tests check that a Sort level reports a stack capacity of 10 and that Merge reports a spawn every 2 moves. Their RED run failed to compile because the DTO fields did not exist.
- **Evidenced AI errors and corrections:** None recorded.
- **Verification and limitations:** `flutter analyze` reported no issues and `flutter test` passed 237 tests. On the iOS simulator the Merge "new tile in N moves" counter still showed the right count. The spawn pace in the DTO is the domain default, because the composition does not configure another value.
### 28. Stop the Fit clock while paused or in the background

- **Date / commits:** 2026-12-11, branch `fix/fit-clock-pause`, PR #47 against `main` (first opened as PR #46). Commits: `fix(fit): stop the game clock while paused or in the background` and `docs(ai): record the paused clock fix in AI_USAGE.md`.
- **Task, tool and model:** Claude Code (desktop app), Claude Opus 5.5, checked on the iOS simulator whether paused time was counted, verified resume in every mode and fixed the clock.
- **Prompt (faithful English paraphrase):** "Check the clock issue, I don't think it happens. Then check resume." After the evidence below, the user approved the fix.
- **Findings:**
  - The pause menu only stopped the clock drawn on screen. The game clock behind Fit's time score had no way to pause.
  - On the simulator, a Fit level paused at 0:26 for 20 seconds came back at 0:55 after the app was reopened.
  - Lines, Merge, Sort and Fit all resumed their saved game after the app was closed and reopened. Each one showed the same board, move count and score.
- **Team decisions and result:**
  - `ResumableElapsedTime` can `pause()` and `resume()`, and while paused it keeps reading the seconds reached at the pause.
  - The new `SetGamePausedUseCase` exposes the pause to the UI as `HexaSuiteComposition.setGamePaused`.
  - `GameScaffold` pauses the clock when the pause menu opens or the app leaves the foreground. It resumes the clock when the menu closes, or when the app returns with the menu closed.
- **Testing approach:**
  - `should_not_count_paused_seconds_on_the_fit_clock`: 3 seconds played, 15 seconds paused and 2 more played resume at 5 seconds.
  - `should_save_the_seconds_reached_before_the_pause_while_paused`.
  - Their RED run failed to compile because `setGamePaused` did not exist.
- **Evidenced AI errors and corrections:**
  1. **Invalid first check.** The first simulator check closed the app while the pause menu was still open. The game had been saved when the menu opened, so the paused seconds could not appear. This was noticed before drawing a conclusion. The check was repeated by resuming and pausing again before closing the app.
- **Verification and limitations:**
  - `flutter analyze` reported no issues, and `flutter test` passed 237 tests.
  - On the simulator, the same 20-second pause moved the resumed clock from 2:10 to 2:11.
  - Saved games recorded before this fix keep the seconds already added; starting the level again clears them.

### 29. Fix Hexa Sort mixed-stack cap, deterministic 3+ cascade and UI coherence

- **Date / commits:** 2026-12-11, branch `fix/hexa-sort-stack-cap-and-cascade`, PR against `main`. Planned commits: `fix(sort): apply 10-tile cap to top run and enforce deterministic cascade`, `fix(ui): prevent tall mixed-stack overflow and preserve lower layers during playback`, and `docs(ai): record the Hexa Sort cap and cascade fixes in AI_USAGE.md`.
- **Task, tool and model:** Antigravity (Gemini 4), diagnosed and fixed two Hexa Sort domain bugs using TDD, audited mappers and board rendering for height assumptions, and fixed vertical overflow and playback removal in the UI.
- **Prompt (faithful English paraphrase):** "Fix two domain bugs in Hexa Sort on `fix/hexa-sort-stack-cap-and-cascade`: (1) the 10-tile cap applies to total stack height instead of `topRunLength`, blocking mixed stacks and deleting lower layers; (2) in 3+ adjacent stacks, transfer to the largest matching neighbor with bounded transfer `min(source.topRunLength, needed)` and deterministic tie-breaking until full convergence. Also fix the `StackCompletedDto` playback issue in `tray_game_screen.dart`."
- **Team decisions and result:**
  - `lib/domain/cells/stack.dart`: `_validateRuns()` enforces `capacity` (10) per consecutive color run instead of total stack length; `isFull` checks `topRunLength >= capacity`; `remainingTopRunCapacity` exposes `capacity - topRunLength`; `addColor` rejects only when `top == color && isFull`; `removeCompletedTopRun()` removes only the top 10 tiles and preserves lower layers.
  - `lib/domain/variants/sort/sort_resolution.dart`: `_between` bounds transfers by `target.remainingTopRunCapacity`; `_nextTransfer` and `_isBetterTransfer` enforce a deterministic total order prioritizing `targetTopRunLength` descending, then recency, `targetLength`, `amount` and board order; `_completeStacks` clears only completed top runs, preserves exposed lower layers to re-enter the cascade, and clears the cell only when empty. Every applied transfer strictly reduces `(totalTiles, totalRuns)` lexicographically, guaranteeing termination without cycles.
  - `lib/ui/board/hex_board.dart`: `_BoardTransform.fit` plans `math.max(stackRoom, stacks[key] ?? 0)` so mixed stacks taller than 10 tiles never overflow the top of the board.
  - `lib/ui/screens/tray_game_screen.dart`: `_playTransfers` removes only `stackCapacity` (10) top chips on `StackCompletedDto`, keeping lower layers visible during subsequent cascade animations.
- **Testing approach:**
  - Domain TDD: 7 unit tests in `test/domain/cells/stack_test.dart` and 6 unit tests in `test/domain/variants/sort/sort_resolution_test.dart` (using `SortMother` and `SortResolutionTestApi`), covering mixed stacks above 10 tiles, secondary cascades, the `A(9)-B(5)-C(5)` bounded transfer scenario regardless of board order, and deterministic tie-breaking.
  - UI TDD: widget tests in `test/ui/board/hex_board_test.dart` (verifying a 14-chip mixed stack stays inside the board box) and `test/ui/tray_game_screen_test.dart` (verifying lower layers stay visible during `StackCompletedDto` playback).
- **Evidenced AI errors and corrections:** None recorded.
- **Verification and limitations:**
  - `dart format --output=none --set-exit-if-changed lib test` exited with code 0 (`Formatted 346 files (0 changed)`).
  - `flutter analyze` reported 0 errors, 0 warnings and 0 linter infos on all touched files (only `deprecated_member_use` infos for `package:flutter/material.dart` in Flutter 3.47+).
  - `flutter test --no-pub --coverage` passed all 255 tests.

### 30. Let the SQLite adapters reach the database through a port

- **Date / commits:** 2026-12-13, branch `fix/sqlite-adapter-port`, PR #49 against `main`. Commits: `fix(storage): let sqlite adapters reach the database through a port` and `docs(ai): record the sqlite adapter port in AI_USAGE.md`.
- **Task, tool and model:** Claude Code (desktop app), Claude Opus 5.5. While updating the Clean Architecture diagram, a delegated agent scanned the imports of `lib/` and found the only outward dependency between layers. The coordinator then fixed it.
- **Prompt (faithful English paraphrase):** "Tell me whether the new violation we found can be fixed." The user then approved the fix in a separate PR.
- **Findings:** `SqliteProgressRepository`, `SqliteSavedGameStore`, `SqliteTutorialStore` and `SqliteLevelCache` imported `infrastructure/storage/local_database.dart`, so adapters depended on the frameworks layer. They used only the open `database` and the table names.
- **Team decisions and result:**
  - `lib/adapters/storage/sqlite_database.dart` declares the port `ISqliteDatabase` and `SqliteTables`.
  - The four adapters depend on the port. `LocalDatabase` stays in infrastructure and implements it, so opening the file and the migrations remain driver details.
  - `LocalDatabase` keeps its table constants as aliases of `SqliteTables`, so no table, column or stored value changes.
  - The alternative of moving `LocalDatabase` into adapters was rejected because it would put the file opening in the wrong layer.
- **Testing approach:** `test/architecture/dependency_rule_test.dart` reads every import in `domain`, `application` and `adapters` and fails when one points to an outer layer. Its RED run listed exactly the four imports.
- **Evidenced AI errors and corrections:** None recorded.
- **Verification and limitations:** `flutter analyze` reported no issues and `flutter test` passed 258 tests. The rule test does not cover `ui`, which may import the composition root.
- **Teammate review:** a teammate noted that the rule test only read single-quoted `import` lines. It now also reads `export`, `part` and double-quoted directives; a directive split across lines before its URI is still missed.

### 31. Align the diagrams with main and complete the README

- **Date / commits:** 2026-12-13, branch `docs/diagrams-and-readme`, PR #50 against `main`. Commits: `docs(architecture): align diagrams with main and complete the README` and `docs(ai): record the diagrams and README work in AI_USAGE.md`.
- **Task, tool and model:** Claude Code (desktop app), Claude Opus 5.5. The coordinator reviewed a teammate's branch, ran four delegated writers in parallel (class diagram, layer diagram, extensibility diagram and guide, README), took the screenshots on the iOS simulator, exported every diagram with draw.io Desktop and reviewed the images. A fifth agent rerouted the class diagram edges.
- **Prompt (faithful English paraphrase):** "Tell me whether anything in Oscar's branch is worth keeping; the diagram, for example, since we must update it." Then: "Do the class diagram, also start the extensibility one and whatever else is missing, in parallel, and make the README look good." Then: "Install draw.io to export the images and check that every arrow and class shows correctly."
- **Findings on the teammate's branch (`feat/game-strategy-integration`):**
  - The typed-session refactor moved the type check instead of removing it, added about 400 net lines and one new UI → infrastructure import. The team did not take it.
  - Its UML audit fixed real mismatches between the diagram and the code, so the class diagram started from that version.
- **Team decisions and result:**
  - **Class diagram:** the classes of the rejected refactor and 13 false `ICommandHandler` realizations were removed. The diagram now matches `main`, including `LevelGameIds`, `GameController`, `FitMappers` and the Sort cap from #48. Teammates' review notes were kept.
  - **Layer diagram:** updated with storage, HTTP, auth, saved games, tutorials and the AOP decorators. It flags the adapters → `LocalDatabase` import, which #49 removes.
  - **Extensibility:** a new diagram with the generic engine at the center and the extension points highlighted, plus `docs/EXTENSIBILITY.md`, a step-by-step guide for a fifth variant that lists the registration points honestly.
  - **README:** rewritten to section 6.1 of the assignment, with the three diagrams and screenshots of the four variants.
- **Evidenced AI errors and corrections:**
  1. **Wrong handoff list.** The coordinator told the class diagram writer that `IGameModule`, `GameStartKind`, `AuthenticatedCommandAuthorization` and `SetGamePausedUseCase` were not on `main`. The writer checked `lib/`, found them and kept them.
  2. **Invisible edges.** The teammate's version drew 356 edges in fixed white for draw.io's dark mode, so they vanished in light mode and in exports. The export review caught it; the edges now use draw.io's default color.
  3. **Covered text.** In the extensibility diagram, template-parameter boxes covered the `IVariantFactory` stereotype, part of `GameModule`'s text and two subtitles. The rendered image showed it; the boxes were raised and the subtitles shortened.
  4. **Edges through boxes.** Rerouted edges without waypoints crossed 166 times over unrelated boxes. A checker on draw.io's SVG export measured it, and the rerouting brought it to 0.
  5. **Bad first export.** The first class diagram PNG was cut off and showed the wrong tab: draw.io truncates very large PNGs and its `-p` option counts pages from 1. The diagrams were exported through PDF with the right page.
- **Verification and limitations:**
  - Every `.drawio` file parses, with no dangling edges, and every class in the class diagram exists in `lib/`.
  - Every relative link and image in `README.md` and `docs/EXTENSIBILITY.md` resolves.
  - The images were reviewed visually. Some rerouted edges take long detours around the mapper area and could be tidied by hand in draw.io.
  - `docs/diagrams/clean-architecture.svg` is no longer referenced and was left in place.
- **Teammate review:** a teammate's review of PR #50 found three README claims that the code and the extensibility guide contradicted: a fifth variant needing only "one registration line", every request having a command handler, and controllers sitting in the frameworks layer without comment. The README now matches the code and documents the controller's coupling to Flutter as a known deviation. The review also proposed typing moves per session; the team deferred it because the stale-move risk was not reproduced.

### 32. Resolve PR #50 conflicts and preserve AI usage entries

- **Date / branch / pull request:** 2026-12-13, `docs/diagrams-and-readme`, PR #50.
- **Task, tool and model:** Resolve the merge conflict with `main` while preserving every `AI_USAGE.md` entry. GitHub Copilot; the model was automatically selected and is not reported in this session.
- **Prompt (faithful English paraphrase):** "Resolve the merge conflicts in this pull request, keep all `AI_USAGE.md` entries from both branches, place this branch's entry after all entries from `main`, and add an entry documenting this conflict repair."
- **Result:** Merged `main` into the PR branch, retained its new task 30 entry before the branch's task 31 entry, and added this task 32 entry. The non-conflicting SQLite adapter changes from `main` were retained.
- **Verification:** `git diff --cached --check` passed, and no conflict markers or unmerged paths remain. `flutter test test/architecture/dependency_rule_test.dart` could not run because Flutter is not installed (`flutter: command not found`); `flutter analyze` was not run.

### 33. Lower the Hexa Merge goal to 256, keep playing after it and store the best tile

- **Date / branch:** 2026-12-13, `claude/merge-endless-0d30a5` (local commits, not pushed). Backend counterpart: `feat/merge-best-tile` in `hexablock-suite-backend`.
- **Task, tool and model:** Lower the Merge goal tile to 256, let the run continue after the goal until the board locks, and persist the best tile locally and through the progress sync contract. Claude Code (Claude Opus 5.5).
- **Prompt (faithful English paraphrase):** "Lower the Merge goal tile to 256. Reaching it must not end the run: tell the player once and let them keep playing until the board locks. Model it with the existing engine states and without variant conditionals in the engine. Persist the best tile in SQLite and through the backend progress contract, show it where Merge's best is shown, write a failing test first for each rule, and do not push."
- **Result:** `MergeConfig.defaultTargetValue` is 256. `MergeResolution` emits a new `GoalReached` event once per run and keeps the outcome `playing`; once no slide is left, the run is a victory if `MergeContext.goalReached` is set and a defeat otherwise, so the generic `GameEngine` and its states are unchanged. `ScoreResult` and `ScoreEntry` carry an optional `bestTile` (null for Lines). `ProgressStorageCodec.bestOf` keeps the higher score and the higher best tile independently; `ProgressApiMapper` sends and reads `bestTile`, and older local payloads and backend records without it still load. The Merge screen shows a goal notice with KEEP PLAYING and the run's best tile in the end panel; the Home card shows the stored best tile.
- **Verification:** RED observed before each implementation step (domain goal rules, SQLite best-tile merge, API mapping, goal event mapping, default goal, goal panel and Home card). `flutter analyze` reported no issues and `flutter test` passed 278 tests. On the iOS simulator, a temporary uncommitted build with an 8 goal showed the notice after the merge and the run continued; the 256 default is covered by tests, not by playing to 256 on the simulator.
- **Follow-up (HUD):** At the user's request ("I want the first goal to be 256 and I only see the current best tile; after 256 add the best tile"), the Merge HUD now shows `Goal 256` until the run reaches it and `Best tile` afterwards (`lib/ui/game/merge_goal_stat.dart`, new `statGoal` string in English and Spanish). Three tests in `test/ui/game/merge_goal_stat_test.dart` failed before the change; `flutter analyze` reported no issues and `flutter test` passed 281 tests. On the simulator, a game saved before the change showed `Goal 2048`, because saved games keep their original goal.
- **Follow-up (best tile on leave):** At the user's request ("a Merge run rarely ends, so save the best tile every time you leave so it appears on Home"), `GameContext.getProgressSoFar` lets a variant report its result before the game ends; only `MergeContext` does. `SaveProgressSoFarUseCase` stores it through the active `IGameSession` when the player leaves the game screen or the app goes to the background. The game screen stores it before popping, because Home reloads progress as soon as the route starts to close. Two tests in `test/application/progress_use_cases_test.dart` (Merge stores its best on leave, Lines stores nothing) failed before the change; `flutter test` passed 283 tests. On the simulator, leaving a saved Merge run with a 512 tile showed `BEST TILE 512` on Home. A side effect: the run's score so far also becomes the stored best score, which syncs like any other Merge result.
- **Limitations:** Undoing the move that reached the goal also undoes the notice, so redoing that merge shows it again. Old saved games keep the goal they were started with. The official UML (`docs/Solución HexaSuite.drawio`) still describes the previous Merge victory rule and needs a team-approved update.

### 34. Add background music with the shared mute toggle

- **Date / commits:** 2026-12-13, branch `feat/background-music`. Commit: `feat(audio): add a background music loop silenced by the mute toggle`.
- **Task, tool and model:** Claude Code (desktop app), Claude Opus 5.5. An assignment review found that the app had sound effects but no background music. The coordinator synthesized an original loop, added the playback logic test-first and checked it on the iOS simulator.
- **Prompt (faithful English paraphrase):** "Do the sound part," after the review showed that the assignment asks for sound effects and background music with an option to mute them.
- **Team decisions and result:**
  - `tool/generate_music.py` synthesizes `assets/music/loop.wav` from code. The track is an 8-bar chiptune loop in A minor at 110 BPM, about 17 s long, using a pulse lead, triangle bass, an arpeggio and noise percussion. Because the track is generated, it carries no third-party license.
  - `BackgroundMusic` in `lib/ui/audio/background_music.dart` plays the loop only while the app is in the foreground and sound is on. It listens to the existing `SfxService.muted`, so the home screen's mute toggle silences effects and music together.
  - The `LoopingTrack` interface keeps `audioplayers` behind `AssetLoopingTrack`, so the rules can be tested with a fake track.
  - `SfxScope` starts the music and forwards app lifecycle changes, which pauses the music in the background and resumes it in the foreground.
- **Testing approach:** `test/ui/audio/background_music_test.dart` was written first (RED: the class did not exist). It has 5 tests: the loop plays when sound is on, stays silent when muted until unmuted, pauses and resumes with the toggle, pauses in the background, and stays paused when the app returns muted.
- **Evidenced AI errors and corrections:**
  - A debug build launched without `flutter run` showed only a white screen on the simulator.
  - The check was repeated with `flutter run`.
- **Verification and limitations:**
  - `flutter analyze` reported no issues and `flutter test` passed 263 tests.
  - On the iOS simulator the app started, and muting and unmuting logged no audio errors. Whether the music sounds right still has to be judged by ear.
  - The mute state is not persisted between launches, as before.

### 35. Publish the Android APK as a GitHub Release

- **Date / branch / pull request:** 2026-12-13, `ci/release-apk`.
- **Task, tool and model:** Add a release pipeline for the assignment's release deliverable. Claude Code, Claude Opus.
- **Prompt (faithful English paraphrase):** "Does it make sense to do the releases now? Yes, prepare it."
- **Result:** Added `.github/workflows/release.yml`. Pushing a `v*` tag checks that the tag matches the `pubspec.yaml` version and that the `API_BASE_URL` repository variable is an `https` URL, then analyzes, tests, builds the release APK against that backend and publishes `hexablock-suite-<tag>.apk` with its SHA-256 checksum as a GitHub Release. `README.md` gained a release badge and download and publishing instructions.
- **Team decisions:** Android only, because an iOS build needs Apple signing. The APK keeps Flutter's debug signing, which is enough for sideloading. The backend URL is a repository variable set by the team, not a value in the code.
- **Verification:** `actionlint` passed. The tag and URL checks were run locally on six combinations and failed or passed as expected. `flutter build apk --release --dart-define=API_BASE_URL=...` produced a 54 MB APK locally. The workflow itself runs only when the first tag is pushed.

### 36. Make the class diagram legible and close the README gaps

- **Date / branch / pull request:** 2026-12-13, `docs/legibility-and-readme-gaps`.
- **Task, tool and model:** Audit the README against the assignment, improve the legibility of the official class diagram and align the diagrams with task 30. Claude Code, Claude Opus.
- **Prompt (faithful English paraphrase):** "Check that the class diagram is legible, opening the images if necessary. Also review the assignment in parallel, because I know things are missing in the README."
- **Result:** `README.md` gained Features and Scoring sections, code for the SOLID principles and the Strategy and Abstract Factory patterns, and the save-and-resume and architecture test rows, plus a note that Pact contract tests are not implemented. In `docs/Solución HexaSuite.drawio`, pale green text became `#1B5E20`, review notes were moved off boxes and edges, overlapping edge labels were separated, parallel edges were spread apart, and `GameController` was enlarged so its members are no longer cut off. The storage section now shows the `ISqliteDatabase` port, `SqliteTables` and `LocalDatabase` implementing the port. The layer diagram lost its outward-import warning edge and shows `LocalDatabase ⇢ ISqliteDatabase`. All three PNGs were re-exported; the class diagram PNG went from 28.7 MB to 7.8 MB.
- **Team decisions:** The team still has to write the AI-assisted share and the team reflection in this file; the AI did not invent them.
- **Verification:** `xmllint --noout` passed. An edge-crossing checker reported 0 crossings on both pages, and a cell-by-cell comparison showed no change to ids, text, sources or targets apart from the storage update. Full-size crops of the edited areas were inspected. Some review notes moved far from their original place and should be checked by their authors.

### 37. Deal only Hexa Lines trays whose three pieces can all be played

- **Date / branch / pull request:** 2026-12-13, `fix/lines-survivable-tray`.
- **Task, tool and model:** Stop Hexa Lines from dealing a tray that ends the game before it can be played. Claude Code, Claude Opus.
- **Prompt (faithful English paraphrase):** "I lost with three pieces in the tray. Make sure the tray always leaves a move. Not only one piece: there must be at least one way to play all three, so you never lose to an impossible tray."
- **Result:** `LinesResolution` now checks each refill by simulating the three pieces in every order and position, clearing full lines between placements. If no order places all three, it draws another batch from the same seeded source, up to 100 batches, and otherwise keeps the batch that places the most pieces. Replaying a saved game deals the same trays because the redraws come from the seeded sequence.
- **Team decisions:** The guarantee is that a solution exists, not that the player finds it. Three single-cell pieces can always be played, because filling the last empty cell clears its lines.
- **Verification:** Four tests in `test/domain/variants/lines/lines_resolution_test.dart` on a board with isolated holes; the first failed against `main` before the change. `flutter analyze` reported no issues and all 262 tests passed. A simulation of 30 seeded games measured about 2.5 ms per refill on average and 43 ms at worst in debug mode.

### 38. Resolve PR #56 conflicts and preserve AI usage entries

- **Date / branch / pull request:** 2026-12-13, `feat/music-release-docs-lines`, PR #56 against `main`.
- **Task, tool and model:** Resolve the merge conflicts while preserving every `AI_USAGE.md` entry from both branches. GitHub Copilot; the model was automatically selected.
- **Prompt (faithful English paraphrase):** "Resolve the merge conflicts in this pull request, keep every `AI_USAGE.md` entry from both repository branches, place this branch's entries immediately after all entries from `main`, and add your own entry to record this conflict repair."
- **Result:** Kept main's Merge goal and best-tile entry before the PR branch's background music, APK release, diagram/README and playable-tray entries; retained all branch entries and renumbered them sequentially. The README changes and non-conflicting code from both branches were also retained.
- **Verification:** `git diff --cached --check` passed, and no conflict markers or unmerged paths remain. `flutter test` could not run because Flutter is not installed (`flutter: command not found`); `flutter analyze` was not run.

### 39. Audit and align the official class diagram with main

- **Date / branch / pull request:** 2026-12-13, `docs/align-class-diagram-with-main`.
- **Task, tool and model:** Audit the `DIAGRAMA COMPLETO` and `DOMINIO` tabs of `docs/Solución HexaSuite.drawio` against the current codebase on `main` (commit `156a46b`), update the diagram to close every detected gap after PR #54 and PR #56, remove obsolete draft/discussion notes, refine surviving architectural notes, and record this work in `AI_USAGE.md`. Antigravity (Google DeepMind; exact underlying model version is not exposed in this session).
- **Prompt (faithful English paraphrase):** "I am on `main`; check how aligned the `DIAGRAMA COMPLETO` diagram is with the entire application code. Fix items 1, 2, and 3, record the entry in `AI_USAGE.md` using the repository AI template, leave everything ready on a new branch for committing, and give me a commit message that meets the repository standard. Then review which notes in the diagram are useless vs useful, delete the obsolete notes (Group 1) and refine the outdated architectural notes (Group 2)."
- **Result:** Audited all 335 vertices and 342 edges of `DIAGRAMA COMPLETO` against `lib/domain`, `lib/application`, `lib/adapters`, `lib/infrastructure`, `AuthController` and `GameController`, and updated `docs/Solución HexaSuite.drawio` on both `DOMINIO` and `DIAGRAMA COMPLETO`:
  - **Merge endless mode and `bestTile` (PR #54):** Added `GoalReached` (`extends GameEvent`) on both tabs and `GoalReachedDto` (`extends GameEventDto`) on `DIAGRAMA COMPLETO`; updated `MergeContext` (`_goalReached`, `goalReached`, `bestTile`, `markGoalReached`), `MergeConfig` (`defaultTargetValue = 256`), `MergeOptionsDto`, `MergeStateDetailsDto` (`goalReached`), `ScoreResult` and `ScoreEntry` (`bestTile`), `ScoreProgress` note, and `MergeResolution` note; replaced obsolete `ProgressStorageCodec.compareExistingToIncoming` with `bestOf` and `sameRecord`.
  - **Hexa Lines playable tray refill (PR #56):** Updated `LinesResolution` with `maxRefillDraws = 100`, `placeableCount`, and its updated behavior note.
  - **Minor member and constant parity:** Added `GameController.loadError`, `LinesFactory.boardRadius`, `MergeFactory.boardRadius` and `initialTiles`, `StarLevelProgress.threeStarScore` and `twoStarScore`, `GetLeaderboardCommand` limit/offset constants, and `ApiException` error-code constants.
  - **Note cleanup and refinement:** Removed 28 obsolete/informal/contradictory review notes (`17` on `DOMINIO`, `11` on `DIAGRAMA COMPLETO`, including outdated review stickies, changelogs, manual test notes, and the contradictory memento-vs-move note). Refined the surviving notes on Memento/Prototype, `TMove`, `IGeometry`, Merge resolution/goal behavior, and authorization wiring to remove draft headings (`Corrección 6`, `Propuesta 2/3 aplicada`) and outdated references (`currentState`, `SlideMovement`), stripped `19` informal `- O` signatures, and simplified `Abstract Factory (implementado)` to `Abstract Factory`.
- **Team decisions and modifications:** Kept UI views, audio (`lib/ui/audio/`), and UI tutorial wrappers (`lib/ui/tutorial/`) outside the architecture class diagram, while keeping `GameController` and `AuthController` as the presentation-to-application bridge. Kept clean architectural notes and the Clean Architecture color legend while removing internal review chatter. Left the `_TODO_` team-owned fields in the Critical evaluation section untouched. No Dart source code was modified.
- **Verification and limitations:**
  - Parsed the updated `docs/Solución HexaSuite.drawio` as XML (`2` diagrams valid) and verified `0` disconnected edges across both tabs.
  - Re-ran automated inheritance, implementation, and public-member parity checks across `lib/domain`, `lib/application`, `lib/adapters`, `lib/infrastructure`, `AuthController`, and `GameController`: `0` obsolete methods remain (`compareExistingToIncoming` count is `0`), all new inheritance edges resolve cleanly, and only `LocalDatabase`'s intentionally summarized table-name constants remain elided.
  - Verified `0` remaining occurrences of removed draft/chat phrases (`Corrección`, `Propuesta`, `- O`, `TState`, `ResolutionContext`, `SlideMovement`, `currentState.clone()`, `lol`) across both tabs and `0` whitespace/conflict issues via `git diff --check`.
  - Ran bounding-box clearance checks for all newly added and resized cells (adjusting `MergeResolution`'s height to `258` so it keeps 10px clearance above `FitResolution`). Visual inspection in draw.io and re-exporting `docs/images/class-diagram.png` (if desired by the team) still need to be done manually in draw.io.
- **Lessons learned / limitations:** Checking `git diff` between the last diagram commit (`0b822d8`) and `HEAD` alongside a full XML-vs-code scan reliably catches post-merge drift (such as renamed codec methods, new domain events, and contradictory review notes) without relying on brittle single-pass heuristics.

### 40. Fix UI drag projection lag on fast drags and slot reuse

- **Date / branch / pull request:** 2026-12-13, `fix/ui-drag-projection-sync`.
- **Task, tool and model:** Diagnose and fix a UI bug where a dragged piece's board projection (`ghost`) and drop anchor lagged behind the visual dragged piece, causing valid placements on empty cells to be rejected; add regression widget tests and update the local Flutter SDK. Antigravity (Google DeepMind; exact underlying model version is not exposed in this session).
- **Prompt (faithful English paraphrase):** "Check a bug reported by a teammate where sometimes in the UI the piece projection on the board lags behind the piece's position, so dropping it on an empty spot fails because the projection says you are placing it elsewhere (occupied). Prepare the fix, add a new entry in `AI_USAGE.md`, and fix my local SDK issue too."
- **Result:**
  - **Root causes isolated and reproduced:**
    1. In `lib/ui/board/piece_preview.dart`, `Listener.onPointerDown` updated `_grabbed` via `setState` for the next frame while `Draggable.data` still carried the previous build's `HexPieceDrag(id, _grabbed)` and `feedback` (`Builder`) read the newly mutated `_grabbed` live. When a drag started before the rebuild frame committed (common on fast touch drags or 1 px mouse slop), the floating piece aligned the new cell under the pointer while `HexBoard._anchorFor` subtracted the stale cell, shifting both projection and drop by 1–4 hexes. Because tray slots reuse `PiecePreview` state across refills/rotations without resetting `_grabbed`, stale offsets also carried across pieces.
    2. In `lib/ui/board/hex_board.dart`, lifting placed pieces in Hexa Fit had the same `setState` race on `_grab` / `_still`, never cleared `_grab` on `onDragEnd`, and returned early before wrapping `Draggable` when `onTapCell` and `onSwipeCell` were null.
  - **Fix:** Added `HexPieceDrag.live` to read the piece id and held cell synchronously at drag time, updated `PiecePreview` to synchronize `_grabbed` without `setState`, freeze it while dragging, and reset it in `didUpdateWidget` when `dragData` or `components` change, and updated `HexBoard` to read `_grab` synchronously, ignore inactive drags in `DragTarget`, clear `_grab` on drag end/release, and keep `grabAt` active regardless of tap/swipe handlers.
  - **Regression tests:** Added four widget tests in `test/ui/board/hex_board_test.dart` (with `HexBoardTestApi` and `TileVisualMother`) covering fast tray drags before rebuild, slot reuse with a new piece, consecutive fast board-piece drags, and dragging from an empty cell. All four failed against the unfixed code and passed after the fix.
  - **Local SDK fix:** Configured Git on Windows to use `http.sslBackend=schannel` (resolving an OpenSSL CA certificate error) and upgraded the local Flutter SDK from `3.35.1` to `3.50.3` (`Dart 3.14.3`), unblocking `flutter pub get`, `flutter analyze`, and `flutter test`.
- **Team decisions and modifications:** Kept all changes inside `lib/ui/board/` and `test/`, leaving domain, application, and `docs/Solución HexaSuite.drawio` contracts untouched.
- **Evidenced AI errors and corrections:**
  1. Initial `TileVisualMother.radiusTwoBoard` used `const` with a collection `for` loop, failing test compilation; changed to `static final List<String>`.
  2. Initial `HexPieceDrag.live` named constructor triggered two `prefer_initializing_formals` lint infos in `flutter analyze`; simplified to initializing formals `const HexPieceDrag.live(this._readId, this._readGrabbed)`.
- **Verification:** `dart format --output=none --set-exit-if-changed lib test` passed (`0` changed across `363` files). `flutter analyze` on all five modified files reported zero warnings or errors (only pre-existing `package:flutter/material.dart` deprecation infos introduced after Flutter `3.47.0` on local `3.50.3`; CI runs `3.47.9`). All `294` tests passed in `flutter test`, including the `17` tests in `test/ui/board/hex_board_test.dart`.

### 41. Resolve PR #60 merge conflict and preserve AI usage history

- **Date / branch / pull request:** 2026-12-14, `fix/ui-drag-projection-sync`, PR #60.
- **Task, tool and model:** Resolve the merge conflict against `main` and preserve the AI usage history from both repository branches. GitHub Copilot; the underlying model is not exposed because this session is in Auto mode.
- **Prompt (faithful English paraphrase):** "Resolve the merge conflicts in this pull request; keep all AI_USAGE entries present on both repository branches, adding this branch's entry immediately after all entries on main, and add your own entry documenting this conflict-resolution work."
- **Result:** Resolved the conflict in `AI_USAGE.md`, keeping main's #39 unchanged and placing the PR branch's unique UI-fix entry immediately after it as #40, followed by this entry. The merge-tree found `AI_USAGE.md` to be the only conflicting file; all other changed PR files merge automatically.
- **Verification and limitations:** Checked `AI_USAGE.md` for remaining conflict markers and ran `git diff --check`; both checks passed. Flutter and Dart are not installed in this environment, so no tests or analysis were run.

### 42. Test the generic engine with a fake cell type

- **Date / branch / pull request:** 2026-12-13, `test/engine-fake-cell-type`.
- **Task, tool and model:** Add the engine test that the assignment requires in §3.6: run `GameEngine` with a test-double cell type to show that it depends on no concrete variant. Claude Code (desktop app), Claude Opus 5.5 (`claude-opus-5-5`).
- **Prompt (faithful English paraphrase):** "Can you add the engine test with a test cell type?" The request followed a study guide for the project defense that had flagged this test as missing: `GameEngine` was only tested through the Sort and Merge test APIs.
- **Result:**
  - `test/_support/fakes/fake_variant.dart`: a fake variant whose cell value, `FakeToken`, no production game uses. It provides `FakeContext`, the `PlaceToken` move, the `TokenPlaced` event, `FakeResult` and the three strategies `FakeMovement`, `FakeResolution` and `FakeScorePolicy`. A token goes on an empty slot and scores its charge. A full board wins, and a token of charge 10 loses. A token with no charge is written and then rejected, so a test can check that the engine drops partial changes. The file imports nothing from `lib/domain/variants`.
  - `test/_support/apis/game_engine_test_api.dart`: a Testing API with given/when/then steps.
  - `test/domain/engine/game_engine_test.dart`: 13 tests covering:
    - the full turn: validate, apply, resolve, score, count the move and evaluate the end;
    - invalid moves, and moves that fail while they are applied;
    - victory and defeat results, and rejected moves after the end;
    - undo and redo, including reopening a won game;
    - pause and resume;
    - deep copies returned by `currentContext`.
- **Team decisions and modifications:** The team accepted the result and asked for a pull request. Production code is unchanged.
- **Evidenced AI errors and corrections:** None observed.
- **Verification:**
  - `dart format --set-exit-if-changed lib test` passed.
  - `flutter analyze` reported no issues.
  - All 309 tests passed in `flutter test`.
  - As a mutation check, removing the `clone()` call that `GameEngine.applyMovement` makes before a turn made three of the new tests fail: partial changes, undo, and reopening a won game. The change was reverted afterwards.

### 43. Publish a web version on GitHub Pages with SQLite in the browser

- **Date / branch / pull request:** 2026-12-13, `feat/web-github-pages`.
- **Task, tool and model:** Let the instructor play on an iPhone by adding a web build hosted on GitHub Pages, with the local SQLite database working in the browser. Claude Code (desktop app), Claude Opus 5.5 (`claude-opus-5-5`).
- **Prompt (faithful English paraphrase):** "The instructor will play from his iPhone. Would a web release or a GitHub release work, so that SQLite works?" The user then asked for the web version to be prepared.
- **Result:**
  - Added the web platform: `web/`, `.metadata` and the analyzer exclude for `web/**`. The page title, description and colors match the app.
  - Added `sqflite_common_ffi_web`. `lib/main.dart` passes `databaseFactoryFfiWeb` to `LocalDatabase` when `kIsWeb`, so the same SQL runs as WebAssembly and is stored in IndexedDB. The generated `web/sqlite3.wasm` and `web/sqflite_sw.js` are ignored by Git and created by `dart run sqflite_common_ffi_web:setup`.
  - Added `.github/workflows/pages.yml`, which builds on every push to `main` with `--base-href /hexablock-suite-app/` and the `API_BASE_URL` repository variable, then deploys with the official Pages actions.
  - Documented playing in the browser, running the web version locally and publishing it in `README.md`.
- **Team decisions and modifications:** The team chose the web version over an iOS build, which would need a paid Apple Developer account. No domain, application or adapter code changed.
- **Evidenced AI errors and corrections:**
  1. Before checking the code, the AI said offline detection in `http_api_client.dart` would break on the web because it catches `SocketException`. Reading the file showed it already catches `http.ClientException`, which the web client throws. No change was needed.
  2. `flutter create --platforms web .` removed the Android and iOS entries from `.metadata`, added a counter `test/widget_test.dart` and upgraded packages in `pubspec.lock`. The AI restored the file entries, added only the web entry and deleted the generated test.
- **Verification:**
  - `dart format --set-exit-if-changed lib test` passed.
  - `flutter analyze` reported no issues.
  - All 309 tests passed in `flutter test`.
  - `flutter build web --release --base-href /hexablock-suite-app/` succeeded. A local server reproduced the Pages path, and the app was checked in a 375×812 mobile viewport:
    - the home screen loaded;
    - a Lines move was saved, and the game resumed with the same score after a full page reload, with the database present in IndexedDB as `sqflite_databases`;
    - the music asset loaded.
  - A CORS preflight to the deployed backend from the `https://brillem.github.io` origin returned `access-control-allow-origin: *`.
  - Not verified: Safari on a real iPhone, and the Pages deployment, which needs GitHub Pages enabled with GitHub Actions as its source.

### 44. Cut the per-frame cost that made the web version lag

- **Date / branch / pull request:** 2026-12-14, `fix/web-frame-cost`.
- **Task, tool and model:** Test the deployed GitHub Pages version and find why it lagged on an Android phone. Claude Code (desktop app), Claude Opus 5.5 (`claude-opus-5-5`).
- **Prompt (faithful English paraphrase):** "Test the GitHub Pages version, it is already deployed. On my Android phone it lags a bit."
- **Result:**
  - The deployed site loaded with no console errors at a 375×812 mobile viewport.
  - **Diagnosis:** the AI counted the browser frames that Flutter requested and captured their call stacks in a profile web build.
    - The idle Home screen kept requesting about 35 frames per second. The stack led to the `FramePositionUpdater` of `audioplayers` 6.8.1, which is the default for every `AudioPlayer`. While a track plays, it schedules a frame on every vsync to publish the playback position, which the game never reads.
    - On the Lines screen, the looping tutorial guide cost about 19 ms per frame. With no `RepaintBoundary`, every frame painted the board, the tray and the felt background again. The felt alone made about 9,500 `drawRect` calls each time.
  - **Fix:**
    - `lib/ui/audio/quiet_audio_player.dart` adds `createQuietAudioPlayer()`, which sets `positionUpdater` to null. `BackgroundMusic` and `SfxService` now use it.
    - `FeltBackground` puts the felt and its content on separate layers, and draws the dither in one `drawRawPoints` call.
    - `HexBoard` and the tutorial guide each paint on their own layer.
- **Team decisions and modifications:** The team accepted the change and asked for a pull request. Domain, application and adapter code are unchanged.
- **Evidenced AI errors and corrections:** None observed.
- **Verification:**
  - `dart format --set-exit-if-changed lib test` passed.
  - `flutter analyze` reported no issues.
  - All 309 tests passed in `flutter test`.
  - Before-and-after measurements used the same profile build at a mobile viewport on a Mac:
    - the idle Home screen went from about 104 frame requests in 3 s to 0;
    - the Lines tutorial went from about 19 ms to 1.2 ms per frame, with Flutter keeping up with every browser frame;
    - a drag and drop cost 3.5 ms per frame on average, with a maximum of 8.9 ms.
  - Screenshots showed that the tutorial hand still moved, a placed piece cleared a line, and the felt looked the same.
  - Not covered by an automated test: `AudioPlayer` needs its native plugin and throws `MissingPluginException` in unit tests, and the layer changes only affect rendering.
  - Not tested on a real Android phone.

### 45. Fix Flutter Web ghost preview appearing for the next piece after drop

- **Date / branch / pull request:** 2026-12-13, `fix/ui-web-ghost-preview`, PR #64.
- **Task, tool and model:** Diagnose and fix a Flutter Web-only UI bug where dropping a piece caused the ghost preview of the next tray piece to appear immediately on the dropped cell without user drag input, add mouse and touch regression widget tests, and bump the app version to `1.0.1+2` for the upcoming release. Antigravity (Google DeepMind; Gemini 4 Neon).
- **Prompt (faithful English paraphrase):** "Fix a Flutter Web-only bug where right after dropping a piece on the board, the ghost preview of the next piece appears on the same cell without dragging it. Keep changes strictly in Layer 4 (`lib/ui/`), do not touch `lib/domain/` or `lib/application/`, diagnose the root cause first, enforce clean drag-preview state, add mouse and touch AAA widget tests (`should_[result]_when_[condition]`), and verify CI parity (`dart format`, `flutter analyze`, `flutter test`). Then branch from `main`, bump `pubspec.yaml` to `1.0.1+2`, document the fix in `AI_USAGE.md`, create atomic Conventional Commits, and open a PR to `main`."
- **Result:**
  - **Root cause:** In `lib/ui/board/hex_board.dart`, `HexBoard` wrapped the board in `MouseRegion(onHover: ...)` even when `onDropCell != null`, feeding passive `PointerHoverEvent`s into the same `onHoverCell` callback used by `DragTarget`. On Flutter Web (`PointerDeviceKind.mouse`), the cursor remains parked over the dropped cell after `PointerUpEvent` and emits a hover event right after `DragTarget.onAcceptWithDetails` clears `_previewAt(null)`. Because `TrayGameScreen._selected` and `FitScreen._selected` fall back to `pieces.first` when `_selectedId == null` and both screens rendered `ghost` whenever `selected != null && hover != null` without requiring an active drag, the next piece's ghost immediately appeared on that cell.
  - **UI Layer 4 fix:**
    - `lib/ui/board/hex_board.dart`: Wrapped `MouseRegion` only when `widget.onHoverCell != null && widget.onDropCell == null`, and cleared `_previewAt(null)` in `onDraggableCanceled` and `onDragEnd` for board-grab drags.
    - `lib/ui/board/piece_preview.dart`: Keyed `Draggable<HexPieceDrag>` with `ValueKey(id)` to prevent state reuse across tray pieces, and exposed `onDragEnded` invoked via a single `_endDrag()` guard from `onDragCompleted`, `onDraggableCanceled`, and `onDragEnd`.
    - `lib/ui/screens/tray_game_screen.dart` (Hexa Lines and Hexa Sort) and `lib/ui/screens/fit_screen.dart` (Hexa Fit): Tracked active drag state (`_dragging` / `_draggingTray`), gated `ghost` rendering and `onHoverCell` updates on active drags (or `_lifted != null` in Fit), and cleared preview state unconditionally on drop, placement, grab end, and drag end/cancel.
  - **Regression widget tests (TDD):** Added mouse and touch regression tests in `test/ui/board/hex_board_test.dart` (`should_not_report_hover_cell_when_mouse_hovers_without_active_drag_over_drop_board`) and `test/ui/tray_game_screen_test.dart` (`should_not_render_next_piece_ghost_when_mouse_remains_over_cell_after_drop`, `should_render_ghost_only_during_active_drag_when_using_touch_pointer`) backed by `HexBoardTestApi` and `TrayGameScreenTestApi`. Both mouse tests failed on the unfixed code (`Expected: null, Actual: '0,0'` and non-empty `ghost`) and passed after the fix.
  - **Release prep:** Updated `pubspec.yaml` from `version: 1.0.0+1` to `version: 1.0.1+2`.
- **Team decisions and modifications:** Kept all production edits strictly inside `lib/ui/`, leaving `lib/domain/`, `lib/application/`, and `docs/Solución HexaSuite.drawio` untouched. Left pre-existing untracked/modified workspace files (`pubspec.lock`, `lib/l10n/app_localizations.dart`, `android/build/`) out of the commits.
- **Evidenced AI errors and corrections:**
  1. The first draft of `TrayGameScreenTestApi` pumped two frames instead of `pumpAndSettle()` after dropping a piece, leaving `GameSounds.onChange`'s 120 ms timer pending at test teardown; fixed by using `pumpAndSettle()`.
  2. When extending the mouse test to drag the second piece after hovering, `TrayGameScreenTestApi` created a second `PointerDeviceKind.mouse` gesture with the default device id instead of reusing the existing mouse pointer, triggering a `MouseTracker` assertion; fixed by reusing a single `_mouse` gesture via `_ensureMouse`.
- **Verification and limitations:**
  - `dart format --output=none --set-exit-if-changed lib test` passed (`Formatted 367 files (0 changed) in 1.33 seconds`).
  - `flutter analyze` reported `0` errors, `0` warnings, and `0` new lint infos (only 49 pre-existing `deprecated_member_use` infos for `package:flutter/material.dart` on the local Flutter SDK; CI runs `3.47.9`).
  - `flutter test` passed all `312` tests (`01:27 +312: All tests passed!`).
  - Manual browser verification on a live Flutter Web build was not run in that session; mouse hover and drop behavior was verified via `flutter_test` using `PointerDeviceKind.mouse`.

### 46. Preserve both AI usage histories when resolving PR #64 conflicts

- **Date / branch / pull request:** 2026-12-14, `fix/ui-web-ghost-preview`, PR #64.
- **Task, tool and model:** Resolve the conflicts in PR #64 while retaining all AI usage entries from both branches and documenting the resolution. GitHub Copilot (underlying model unknown because Auto mode selects the model).
- **Prompt (faithful English paraphrase):** "Resolve the conflicts in this PR. Keep all AI_USAGE entries from both branches, with the PR entry after all entries from `main`, and add an entry documenting this resolution."
- **Result:** `main` contains entry #44, “Cut the per-frame cost that made the web version lag”; the PR branch originally had its own entry #44, “Fix Flutter Web ghost preview appearing for the next piece after drop”. The remote PR branch advanced to merge commit `1006776` (“Merge branch 'main' into fix/ui-web-ghost-preview”), retaining `main`'s #44 but not the PR branch's original entry. The coordinator restored that original PR entry as #45 immediately after `main`'s #44, preserving both branches' history. This entry documents that resolution. Only `AI_USAGE.md` is being changed; the change is documentation-only.
- **Team decisions and modifications:** Preserve both branches' AI usage history, with the PR entry following all entries from `main`; retain entry #45 unchanged.
- **Evidenced AI errors:** None observed.
- **Verification and limitations:** `git diff --check` passed, and the entries appear in the intended order (#44 from `main`, the PR entry as #45, then this entry as #46). No tests were run because the change is documentation-only.

### 47. Design and install custom HexaBlock Suite launcher icons and prepare v1.0.2 release

- **Date / branch / pull request:** 2026-12-14, `feat/ui-app-icon`.
- **Task, tool and model:** Design a custom app icon matching the in-game retro casino felt and chunky hexagonal tile art (`RetroPalette`, `ChunkyTiles`, `MarqueeHeader`), install all Android (legacy + API 26 adaptive), iOS, and Web launcher icons, bump the app version for the next Android release (`1.0.2+3`), and verify the Android release APK build. Antigravity (Google DeepMind; image generation via the built-in Nano Banana `image-generator` subagent).
- **Prompt (faithful English paraphrase):** "Could you make me an app logo based on the game's UI and art so it stops showing the default Flutter icon? I like option 2; please set it as the game's logo and prepare/deploy the new Android version."
- **Result:**
  - Generated two 1:1 retro icon proposals from `RetroPalette`, `ChunkyTiles`, and `MarqueeHeader`; the user chose Option 2 (deep emerald casino felt grid with a 7-hex honeycomb rosette of chunky tiles and stacked gold center chip).
  - Saved the 1024×1024 master PNG in `assets/icon/app_icon.png` and generated all platform icons: Android legacy `mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png`, Android API 26 adaptive icon (`mipmap-anydpi-v26/ic_launcher.xml`, `values/ic_launcher_background.xml`, and safe-zone-padded `drawable-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher_foreground.png`), all 15 opaque iOS `AppIcon.appiconset` PNGs, and Web `favicon.png` + `web/icons/Icon-{192,512}` / `Icon-maskable-{192,512}.png`.
  - Bumped `pubspec.yaml` from `version: 1.0.1+2` to `version: 1.0.2+3` so tag `v1.0.2` aligns with `.github/workflows/release.yml`.
- **Team decisions and modifications:** Kept the change scoped to launcher assets, `pubspec.yaml` version bump, and this log entry without modifying domain, application, or UML contracts. Left commit, PR merge, and `v1.0.2` tag push to the user per repository workflow (`main` is protected and `.github/workflows/release.yml` injects the deployed `API_BASE_URL` secret/variable).
- **Evidenced AI errors:** None observed during icon generation or build verification.
- **Verification and limitations:** Visually inspected generated `mipmap-xxxhdpi/ic_launcher.png` and `drawable-xxxhdpi/ic_launcher_foreground.png` for edge seams and safe-zone centering, and validated both new Android XML files (`ic_launcher.xml`, `ic_launcher_background.xml`). All `312` tests passed in `flutter test`. Local `flutter build apk --release` failed during Gradle plugin resolution due to the local Windows JVM truststore (`PKIX path building failed` against `dl.google.com` / `repo.maven.apache.org`); the official release APK is built and published on `ubuntu-latest` by `.github/workflows/release.yml` once this branch is merged to `main` and tag `v1.0.2` is pushed.

### 48. Remove obsolete diagrams, unreferenced images, and orphaned UI widgets

- **Date / branch / pull request:** 2026-12-14, `chore/repo-cleanup`.
- **Task, tool and model:** Audit the repository against the semester project brief (`Enunciado_ProyectoSemestral_HexaBlockSuite_v1.0_2026-10-23.html`) and live code/documentation references, then delete outdated diagrams, unreferenced images, empty placeholders, and orphaned UI widgets without breaking any deliverable, link, or test. Antigravity (Google DeepMind).
- **Prompt (faithful English paraphrase):** "I noticed there is still outdated clutter in the repository that no longer makes sense today (such as `class-diagram` under `diagrams/`). Please delete everything outdated or that adds no value to what the project needs according to the project brief. Keep the Home screenshot and add it to the README."
- **Result:**
  - Removed 10 obsolete or unreferenced documentation files (~5.5 MB): `docs/diagrams/class-diagram.drawio`, `docs/diagrams/clean-architecture.svg`, `docs/diagrams/class/01-domain-geometry-board.svg` through `06-adapters.svg`, `docs/diagrams/.gitkeep`, and `docs/images/domain-diagram.png`.
  - Kept `docs/images/screenshots/home.png` and added it to the `Demo` screenshot table in `README.md` alongside the four game variants.
  - Removed 2 orphaned UI widget files left unused after the retro UI restyle (`1323d42`): `lib/ui/widgets/chip_counter.dart` and `lib/ui/widgets/pixel_panel.dart`.
  - Updated `AGENTS.md`, `docs/ORCHESTRATOR.md`, and `.codex/agents/designer.toml` to remove stale instructions referencing the deleted historical diagram `docs/diagrams/class-diagram.drawio`.
- **Team decisions and modifications:** Preserved every required deliverable (`docs/Solución HexaSuite.drawio`, `docs/images/class-diagram.png`, `docs/diagrams/clean-architecture.drawio`, `docs/images/clean-architecture.png`, `docs/diagrams/extensibility.drawio`, `docs/images/extensibility.png`, `docs/EXTENSIBILITY.md`, `docs/testing-architecture.md`, the Home and four variant screenshots, `README.md`, `AI_USAGE.md`), domain classes referenced by the official UML (`NoRotate`, `FitPieceFactory`), `tool/generate_music.py`, and the team's AI workflow configuration (`.agents/`, `.claude/`, `.codex/`, `AGENTS.md`, `CLAUDE.md`, `docs/ORCHESTRATOR.md`, `docs/references/`). Left commit and PR creation to the user per repository workflow.
- **Evidenced AI errors:** None observed.
- **Verification and limitations:** Automated markdown link/image audit across `README.md`, `docs/EXTENSIBILITY.md`, `docs/testing-architecture.md`, `docs/ORCHESTRATOR.md`, `AGENTS.md`, and `CLAUDE.md` reported `0` broken links; `dart format --output=none --set-exit-if-changed lib test` passed (`0` changed); `flutter analyze` reported `0` errors and `0` warnings (only local Flutter `3.50.3` deprecation infos for `package:flutter/material.dart`, which do not appear on CI's Flutter `3.47.9`); all `312` tests passed in `flutter test`; `git diff --check` passed.

### 49. Remove all explanatory notes from the official UML class diagram while preserving the layer color legend

- **Date / branch / pull request:** 2026-12-14, `chore/repo-cleanup`.
- **Task, tool and model:** Remove every explanatory note (`shape=note`) across all pages of `docs/Solución HexaSuite.drawio` while preserving the four Clean Architecture color/layer legend boxes (`Entities`, `Use cases`, `Interface adapters`, `Infrastructure and frameworks`) and all UML classes, connectors, and layout. Antigravity (Google DeepMind).
- **Prompt (faithful English paraphrase):** "In `Solución HexaSuite`, remove all notes that explain anything, except the color legend and the layer they represent. Give me the commit message and update `AI_USAGE.md`."
- **Result:**
  - Removed all `42` `shape=note` explanatory cells from `docs/Solución HexaSuite.drawio` (`12` on page `DOMINIO` and `30` on page `DIAGRAMA COMPLETO`; `126` XML lines deleted, `0` unrelated lines modified).
  - Preserved all four layer color-legend boxes (`complete-start-legend-domain`, `complete-start-legend-application`, `complete-start-legend-adapter`, `complete-start-legend-infrastructure`), all UML classes, interfaces, relationships, and existing layout.
- **Team decisions and modifications:** Kept the four layer legend boxes intact on `DIAGRAMA COMPLETO` per the user's explicit instruction and did not modify any UML class card or relationship. Left `docs/images/class-diagram.png` untouched until the user re-exports the updated diagram from draw.io if desired, and left committing and pushing to the user.
- **Evidenced AI errors:** None observed.
- **Verification and limitations:** Re-parsed `docs/Solución HexaSuite.drawio` as XML after editing and verified `0` remaining `shape=note` cells on both pages (`DOMINIO`: `226` cells, `DIAGRAMA COMPLETO`: `635` cells), `4` layer legend cells preserved, and `0` dangling connector edges (`source`/`target` integrity check). `git diff --check` passed. Visual rendering in draw.io and re-exporting `docs/images/class-diagram.png` were not run locally.

## Critical evaluation

- **Approximate share of AI-assisted code:** _TODO_
- **Incorrect or suboptimal AI output and how it was caught:** In task 6, the team compared successive diagrams and identified two missing scoring policies. Reviewing the editable source confirmed that the revised page contained all four.
- **Impact on productivity and code quality:** _TODO_
