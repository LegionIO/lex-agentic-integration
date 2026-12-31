# lex-agentic-integration

Domain consolidation gem for global integration theories and cross-domain synthesis. Bundles 17 source extensions into one loadable unit under `Legion::Extensions::Agentic::Integration`.

## Overview

**Gem**: `lex-agentic-integration`
**Version**: 0.1.11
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

| Actor | Default interval | What It Does |
|-------|----------|--------------|
| `GlobalWorkspace::Actor::Competition` | Every 2s | Expires broadcasts and decays or prunes workspace competitors |
| `Integration::Actor::Decay` | Every 120s | Decays stale cross-domain integration representations |
| `Labyrinth::Actor::ThreadWalker` | Every 600s | Advances one unfinished labyrinth by one step. Stays idle when no path is available. |
| `Map::Actor::Decay` | Every 60s | Decays cognitive map node strength |
| `PhenomenalBinding::Actor::Decay` | Every 120s | Decays phenomenal binding units |
| `Synthesis::Actor::Decay` | Every 300s | Decays inactive synthesis streams |

`GlobalWorkspace::Runners::GlobalWorkspace.run_competition` selects a broadcast winner when explicitly invoked. Its timer calls `update_global_workspace` to maintain workspace state.

ThreadWalker and Phenomenal Binding decay operate on the host runner's local state. They wait for the first interval and run without creating tasks or triggering downstream work. Each client keeps its own state. The host omits `walk_thread` from generated HTTP routes. To advance a specific labyrinth, call `follow_thread` with its `labyrinth_id`.

Set timer intervals under `extensions.agentic.integration`. Each actor retains its validated interval until restart, including after a settings reload. The host reads each interval when it starts the actor. Use a positive finite number of seconds. Fractional seconds are supported. Invalid values raise `ArgumentError` before scheduling.

| Key | Seconds |
| --- | ---: |
| `global_workspace.competition_interval_seconds` | 2 |
| `integration.decay_interval_seconds` | 120 |
| `labyrinth.thread_walker_interval_seconds` | 600 |
| `map.decay_interval_seconds` | 60 |
| `phenomenal_binding.decay_interval_seconds` | 120 |
| `synthesis.decay_interval_seconds` | 300 |

## Installation

```ruby
gem 'lex-agentic-integration'
```

## Logging

Legion Logging records the number of facts and work products selected for an answer, the byte count and elapsed time in `duration_ms`. Enable debug logging to inspect candidate counts, idle timer cycles and selection decisions. If an answer context warning reports an invalid list, check the input shapes and the configured `max_rows` limit. Runner argument errors use the native exception handler.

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

## Labyrinth and Phenomenal Binding settings

Set only the keys you want to change under `extensions.agentic.integration`. For example, this configuration creates one-way paths by default and pauses binding decay while keeping the timer active.

```json
{
  "extensions": {
    "agentic": {
      "integration": {
        "labyrinth": { "bidirectional": false },
        "phenomenal_binding": { "binding_decay": 0 }
      }
    }
  }
}
```

Explicit method arguments take precedence over creation defaults. Existing nodes, streams and bindings retain their assigned values. Operations read current limits, weights and thresholds. Timer intervals must be positive and take effect when the host starts the actor.

| Key under `labyrinth` | Default | Effect |
| --- | ---: | --- |
| `max_labyrinths` | 20 | Maximum labyrinths per engine. Zero prevents creation. |
| `max_nodes` | 200 | Maximum nodes per labyrinth. Lowering either limit keeps existing entries. |
| `bidirectional` | true | Connect both directions unless the caller specifies otherwise. |
| `default_danger_level` | 0.0 | Initial danger for ordinary nodes. |
| `minotaur_danger_level` | 0.9 | Initial danger for a lair. Entering a lair always counts as an encounter. |
| `danger_threshold` | 0.5 | Minimum danger for a warning on other nodes. |
| `complexity_weights.dead_end` | 0.3 | Contribution of a dead end to average complexity. |
| `complexity_weights.junction` | 0.2 | Contribution of a junction. |
| `complexity_weights.minotaur_lair` | 0.5 | Contribution of a lair. |
| `thread_walker_interval_seconds` | 600 | Seconds between attempts to advance one path. |

| Key under `phenomenal_binding` | Default | Effect |
| --- | ---: | --- |
| `max_streams` | 100 | Positive stream capacity. The next insertion evicts the oldest entries as needed. |
| `max_bindings` | 200 | Positive binding capacity with the same eviction rule. |
| `default_salience` | 0.5 | Initial stream salience and minimum for `salient?`. |
| `freshness_window_seconds` | 30 | Maximum stream age for `fresh?`. |
| `default_attention_weight` | 0.5 | Initial attention weight for selecting a unified experience. |
| `coherence_threshold` | 0.6 | Minimum coherence for selection and retention during pruning. |
| `binding_boost` | 0.08 | Coherence gained per reinforcement. |
| `binding_decay` | 0.03 | Coherence lost per decay. |
| `decay_interval_seconds` | 120 | Seconds between scheduled decay calls. |

Use scores, thresholds, weights and adjustments between zero and one. Labels describe fixed score bands.

## Development

```bash
bundle install
mkdir -p tmp
bundle exec rspec --format json --out tmp/rspec_results.json --format progress --out tmp/rspec_progress.txt
bundle exec rubocop -A
```

## License

MIT
