# frozen_string_literal: true

module Legion
  module Extensions
    module Agentic
      module Integration
        module Labyrinth
          module Helpers
            # Explicit callers select a labyrinth. Only the timer chooses one.
            module Routes
              def skip_routes(**) = [:walk_thread]
            end
          end
        end
      end
    end
  end
end
