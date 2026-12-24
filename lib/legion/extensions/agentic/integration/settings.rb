# frozen_string_literal: true

require 'legion/settings'

module Legion
  module Extensions
    module Agentic
      module Integration
        # Nested runners and standalone helpers share the gem's settings scope.
        extend Legion::Settings::Helper

        # Executive's complete title, newline and body must fit in one item.
        # Operators may tighten these limits but cannot exceed them.
        ANSWER_CONTEXT_CEILINGS = { item_bytes: 4096, total_bytes: 8192, max_items: 7, max_rows: 64 }.freeze

        def self.default_settings(**)
          {
            answer_context:     ANSWER_CONTEXT_CEILINGS.dup,
            global_workspace:   { competition_interval_seconds: 2 },
            integration:        { decay_interval_seconds: 120 },
            map:                { decay_interval_seconds: 60 },
            synthesis:          { decay_interval_seconds: 300 },
            labyrinth:          {
              max_labyrinths: 20, max_nodes: 200, bidirectional: true,
              default_danger_level: 0.0, minotaur_danger_level: 0.9, danger_threshold: 0.5,
              complexity_weights: { dead_end: 0.3, junction: 0.2, minotaur_lair: 0.5 },
              thread_walker_interval_seconds: 600
            },
            phenomenal_binding: {
              max_streams: 100, max_bindings: 200, default_salience: 0.5, default_attention_weight: 0.5,
              coherence_threshold: 0.6, binding_decay: 0.03, binding_boost: 0.08,
              freshness_window_seconds: 30, decay_interval_seconds: 120
            }
          }
        end
      end
    end
  end
end

# GAIA can load the helper before the host discovers this extension.
Legion::Settings.get.load_module_settings(
  extensions: { agentic: { integration: Legion::Extensions::Agentic::Integration.default_settings } }
)
