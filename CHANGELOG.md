# Changelog

## [0.1.11] - 2026-12-31

### Fixed
- Preserve the validated Labyrinth and Phenomenal Binding timer intervals through settings reloads, matching the other four local timers.
- Preserve the existing situation-pruning helper return value while reporting the number removed at its runner.
- Declare local timer policy through the native actor DSL and use fully qualified sibling helper references in the reviewed runners.

## [0.1.10] - 2026-12-26

### Fixed
- Capture each actor's validated interval at timer start, so settings reloads or invalid overrides cannot interrupt scheduled dispatch.
- Count situation models removed by pruning, not survivors, in `update_situation_models` logs and `pruned_count`.
- Load the full Legion Logging runtime for standalone clients and runner entry points that do not boot a hosted Lex.
- Use the fully qualified distributed cognition participant type in the registration diagnostic.

## [0.1.9] - 2026-12-22

### Added
- Configure Global Workspace competition and Integration, Map and Synthesis decay intervals through Legion Settings. Preserve the default 2, 120, 60 and 300 seconds respectively. Reject invalid intervals before scheduling.
- Report answer selection counts, byte usage and elapsed time through Legion Logging. Distinguish excluded turns from invalid input lists.
- Trace actor schedules and runner decisions across all 17 integration modules. Record completed work and timings separately from idle cycles.
- Report handled Mosaic, Mycelium and Tapestry argument errors through the native exception handler while preserving the return values.

## [0.1.8] - 2026-12-18

### Fixed
- Register answer limits with Legion Settings once, so partial configuration, reloads and per-request overrides use the same defaults before and after host discovery.
- Omit all recalled text and work on withdrawal and non-text turns, including direct calls to the answer helper.
- Let the hosted Phenomenal Binding runner retain its own engine so scheduled decay reaches registered bindings.
- Reject unknown binding types without trying to read a missing binding.
- Have ThreadWalker advance one unfinished labyrinth with an available path. An empty scheduler tick stays idle. Exclude `walk_thread` from generated HTTP routes. Explicit `follow_thread` calls still require an ID.
- Use the actor DSL for both local timers and report invalid labyrinth operations through the framework exception handler.

### Added
- Configure labyrinth capacities, connection direction, danger, complexity weights and the walker interval under `extensions.agentic.integration.labyrinth`.
- Configure stream and binding retention, salience, attention, freshness, coherence, reinforcement and decay under `extensions.agentic.integration.phenomenal_binding`. Reduced retention limits take effect on the next insertion.
- `Legion::Extensions::Agentic::Integration::Helpers::AnswerContext.build` combines current, relevant memories with reviewed work for a single conversation turn. Only ready artifacts backed by the recalled evidence can appear.
- Allow lower per-item, per-turn, item-count and input-row limits under `extensions.agentic.integration.answer_context`. Require `legion-settings` 1.4.5 or later for nested settings and standalone defaults.
- Preserve multilingual text as untrusted context, keep receipt references separate, and omit partial items at the per-item and per-turn byte limits.
- Exclude sensitive and internal turns, deleted facts and withdrawn work from answer context.

## [0.1.7] - 2026-06-01
### Fixed
- Nil dereference in `PhenomenalBinding::Runners::PhenomenalBinding#register_stream` — guard against `nil` return from `engine.register_stream` when stream_type is invalid; returns `{ status: :rejected, reason: :unknown_stream_type }` instead of crashing on `.salience`
- `Tapestry::Helpers::Tapestry#age!` and `#repair!` were no-op stubs that accepted params but did nothing — now `age!` frays thread strength via a `@decay_factor` (returned as a float) and `repair!` boosts it; `to_h` includes `decay_factor`
- `Tapestry::Helpers::Thread` class renamed to `ThreadStrand` to avoid shadowing Ruby's built-in `Thread` constant; all internal references updated
- Removed `extend self` from `Tapestry::Runners::CognitiveTapestry`, `Labyrinth::Runners::CognitiveLabyrinth`, `Mosaic::Runners::CognitiveMosaic`, and `Mycelium::Runners::CognitiveMycelium` — standardized to instance-module pattern (`include Lex` + private `engine`/`resolve_engine`) matching all other sub-module runners
- Standardized `include Legion::Extensions::Helpers::Lex` guard to use `const_defined?` double-check (matches project-wide pattern) in mosaic and mycelium runners
- Updated corresponding runner specs to use `runner_host = Object.new.tap { |o| o.extend(described_class) }` pattern instead of module-level calls

## [0.1.6] - 2026-04-22
### Fixed
- ThreadWalker actor now calls `follow_thread` (navigation) instead of `list_labyrinths` (read-only query)
- Added error logging to labyrinth runner rescue blocks
### Added
- 3 new decay actors: PhenomenalBinding::Decay (120s), CognitiveIntegration::Decay (120s), CognitiveSynthesis::Decay (300s)

## [0.1.5] - 2026-04-15
### Changed
- Set `mcp_tools?` and `mcp_tools_deferred?` to `false` — internal cognitive pipeline extension, not an LLM-callable tool

## [0.1.4] - 2026-03-30

### Changed
- update to rubocop-legion 0.1.7, resolve all offenses

## [0.1.3] - 2026-03-26

### Changed
- fix remote_invocable? to use class method for local dispatch

## [0.1.2] - 2026-03-22

### Changed
- Add 7 runtime sub-gem dependencies to gemspec (legion-cache, legion-crypt, legion-data, legion-json, legion-logging, legion-settings, legion-transport)
- Update spec_helper to use real sub-gem helpers (legion/logging, legion/settings, legion/cache/helper, legion/crypt/helper, legion/data/helper, legion/json/helper, legion/transport/helper) and properly compose Helpers::Lex with all helper modules

## [0.1.1] - 2026-03-18

### Changed
- Enforce STREAM_TYPES validation in PhenomenalBinding::BindingEngine#register_stream (returns nil for invalid types)
- Enforce BINDING_TYPES validation in PhenomenalBinding::BindingEngine#create_binding (returns nil for invalid types)

## [0.1.0] - 2026-03-18

### Added
- Initial release as domain consolidation gem
- Consolidated source extensions into unified domain gem under `Legion::Extensions::Agentic::<Domain>`
- All sub-modules loaded from single entry point
- Full spec suite with zero failures
- RuboCop compliance across all files
