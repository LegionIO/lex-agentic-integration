# lex-agentic-integration

Domain consolidation gem for global integration theories and cross-domain synthesis. Bundles 17 source extensions into one loadable unit under `Legion::Extensions::Agentic::Integration`.

## Key Sub-Modules

| Sub-Module | Purpose |
|---|---|
| `Integration::Tapestry` | Weaving threads and tapestries — thread lifecycle, loom engine |
| `Integration::GlobalWorkspace` | Baars/Dehaene GWT — capacity-1 workspace, broadcast to all processors |
| `Integration::Gestalt` | Holistic pattern perception — the whole exceeds the parts |
| `Integration::DistributedCognition` | Hutchins — cognition spread across agent, tools, environment |
| `Integration::Map` | Spatial cognitive map — location graph, Dijkstra pathfinding |
| `Integration::SituationModel` | Zwaan/Radvansky situation model for text comprehension |

## Key Implementation Notes

- `Legion::Extensions::Agentic::Integration::Tapestry::Helpers::ThreadStrand` represents a thread on the loom.
- `Legion::Extensions::Agentic::Integration::Labyrinth::Actor::ThreadWalker` delegates to `walk_thread`. Explicit `follow_thread` calls require a labyrinth ID.
- `Legion::Extensions::Agentic::Integration::Helpers::AnswerContext.build` reads `extensions.agentic.integration.answer_context` through the native settings helper. The settings file registers defaults for GAIA before host discovery.
