# frozen_string_literal: true

require 'legion/extensions/actors/every'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Labyrinth
          module Actor
            class ThreadWalker < Legion::Extensions::Actors::Every
              # The walk advances local state only. It has no task or downstream chain.
              time 600
              use_runner false
              check_subtask false

              def runner_class
                Legion::Extensions::Agentic::Integration::Labyrinth::Runners::CognitiveLabyrinth
              end

              def runner_function
                'walk_thread'
              end
            end
          end
        end
      end
    end
  end
end
