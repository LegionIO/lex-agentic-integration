# frozen_string_literal: true

module Legion
  module Extensions
    module Agentic
      module Integration
        # Defaults double as hard ceilings. Executive's title, newline and
        # body must fit in one complete 4,096-byte item.
        def self.default_settings(**)
          { answer_context: { item_bytes: 4096, total_bytes: 8192, max_items: 7, max_rows: 64 } }
        end
      end
    end
  end
end
