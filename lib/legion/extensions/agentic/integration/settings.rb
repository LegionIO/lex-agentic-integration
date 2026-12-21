# frozen_string_literal: true

require 'legion/settings'

module Legion
  module Extensions
    module Agentic
      module Integration
        # Executive's complete title, newline and body must fit in one item.
        # Operators may tighten these limits but cannot exceed them.
        ANSWER_CONTEXT_CEILINGS = { item_bytes: 4096, total_bytes: 8192, max_items: 7, max_rows: 64 }.freeze

        def self.default_settings(**)
          { answer_context: ANSWER_CONTEXT_CEILINGS.dup }
        end
      end
    end
  end
end

# GAIA can load the helper before the host discovers this extension.
Legion::Settings.get.load_module_settings(
  extensions: { agentic: { integration: Legion::Extensions::Agentic::Integration.default_settings } }
)
