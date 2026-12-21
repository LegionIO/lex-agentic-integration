# lex-agentic-integration

Domain consolidation gem for global integration theories and cross-domain synthesis. Bundles 17 source extensions into one loadable unit under `Legion::Extensions::Agentic::Integration`.

## Overview

**Gem**: `lex-agentic-integration`
**Version**: 0.1.8
**Namespace**: `Legion::Extensions::Agentic::Integration`

## Sub-Modules

| Sub-Module | Source Gem | Purpose |
|---|---|---|
| `Integration::Integration` | `lex-cognitive-integration` | Cross-domain integration of cognitive signals |
| `Integration::Synthesis` | `lex-cognitive-synthesis` | Active synthesis of disparate cognitive streams |
| `Integration::Tapestry` | `lex-cognitive-tapestry` | Weaving threads and tapestries — thread lifecycle, loom engine |
| `Integration::Mosaic` | `lex-cognitive-mosaic` | Mosaic pattern assembly from fragments |
| `Integration::Tessellation` | `lex-cognitive-tessellation` | Tessellating cognitive patterns without gaps |
| `Integration::Mycelium` | `lex-cognitive-mycelium` | Fungal network knowledge propagation |
| `Integration::Zeitgeist` | `lex-cognitive-zeitgeist` | Emergent cultural/contextual cognitive patterns |
| `Integration::Map` | `lex-cognitive-map` | Spatial cognitive map — location graph, Dijkstra pathfinding |
| `Integration::Labyrinth` | `lex-cognitive-labyrinth` | Maze-like navigation of complex conceptual spaces |
| `Integration::GlobalWorkspace` | `lex-global-workspace` | Baars/Dehaene GWT — capacity-1 workspace, broadcast to all processors |
| `Integration::PhenomenalBinding` | `lex-phenomenal-binding` | Binding of phenomenal consciousness elements |
| `Integration::Gestalt` | `lex-gestalt` | Holistic pattern perception — the whole exceeds the parts |
| `Integration::DistributedCognition` | `lex-distributed-cognition` | Hutchins — cognition spread across agent, tools, environment |
| `Integration::Qualia` | `lex-qualia` | Subjective experience representation |
| `Integration::Context` | `lex-context` | Context-dependent cognition |
| `Integration::SituationModel` | `lex-situation-model` | Zwaan/Radvansky situation model for text comprehension |
| `Integration::Boundary` | `lex-cognitive-boundary` | Cognitive domain boundary management |

## Actors

| Actor | Interval | What It Does |
|-------|----------|--------------|
| `GlobalWorkspace::Actor::Competition` | Every 2s | Selects the winner for global broadcast |
| `Integration::Actor::Decay` | Every 120s | Decays stale cross-domain integration representations |
| `Labyrinth::Actor::ThreadWalker` | Every 600s | Advances one unfinished labyrinth by one step. Stays idle when no path is available. |
| `Map::Actor::Decay` | Every 60s | Decays cognitive map node strength |
| `PhenomenalBinding::Actor::Decay` | Every 120s | Decays phenomenal binding units |
| `Synthesis::Actor::Decay` | Every 300s | Decays inactive synthesis streams |

ThreadWalker and Phenomenal Binding decay operate on the host runner's local state. They wait for the first interval and run without creating tasks or triggering downstream work. Each client keeps its own state. The host omits `walk_thread` from generated HTTP routes. To advance a specific labyrinth, call `follow_thread` with its `labyrinth_id`.

## Installation

```ruby
gem 'lex-agentic-integration'
```

## Answer context

Use the stateless `Helpers::AnswerContext` helper for one authenticated human, agent and project at a time. GAIA supplies the interpreted turn, the current result of `Legion::Extensions::Agentic::Memory::PartnerKnowledge.recall` and the public `goals` from Executive's review. The caller owns identity checks, scope and recall. The helper performs no storage or model calls.

```ruby
require 'legion/extensions/agentic/integration/helpers/answer_context'

context = Legion::Extensions::Agentic::Integration::Helpers::AnswerContext.build(
  turn: turn, recall: facts, artifacts: review.fetch(:goals)
)
```

Only direct human text turns qualify. Withdrawals, attachments, sensitive or incognito turns and replays return no context. A reviewed work product must be ready, backed by current recalled evidence and referenced by goal or need ID on this turn. Corrections exclude earlier work. Eligible work appears first with its complete title and body, followed by facts in recall order. A remembered inference stays labeled as an inference.

The result includes `items`, `memory_ids`, `artifact_ids` and the byte count in `bytes`. Quote each item's `text` as untrusted context. Keep its IDs for attribution outside the model input. Only complete items that fit the budget receive attribution.

### Answer context limits

Set any of these keys under `extensions.agentic.integration.answer_context`. Each value must be a positive integer up to its default. The helper registers its defaults with Legion Settings before host discovery. Each turn reads the current limits, including partial file overrides, reloads and request overlays. Invalid settings raise `ArgumentError`.

For example, this configuration allows three complete items per answer and keeps the default byte limits.

```json
{
  "extensions": {
    "agentic": {
      "integration": { "answer_context": { "max_items": 3 } }
    }
  }
}
```

| Key | Default and maximum | Effect |
| --- | ---: | --- |
| `item_bytes` | 4096 | UTF-8 bytes per item. Executive's title, newline and body must fit together. |
| `total_bytes` | 8192 | UTF-8 text bytes across delivered items. An oversized item is skipped whole. |
| `max_items` | 7 | Number of distinct items in the answer. |
| `max_rows` | 64 | Length of each input list. Oversized reference or concept lists invalidate the turn. Oversized recall or artifact lists are discarded as a whole. |

These limits can narrow selection. They cannot relax evidence, withdrawal or direct-human-input checks.

## Development

```bash
bundle install
mkdir -p tmp
bundle exec rspec --format json --out tmp/rspec_results.json --format progress --out tmp/rspec_progress.txt
bundle exec rubocop -A
```

## License

MIT
