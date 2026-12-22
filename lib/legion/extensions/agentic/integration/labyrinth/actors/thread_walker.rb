# frozen_string_literal: true

require 'legion/extensions/actors/every'
require 'legion/extensions/agentic/integration/settings'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Labyrinth
          module Actor
            class ThreadWalker < Legion::Extensions::Actors::Every
              # The walk advances local state only. It has no task or downstream chain.
              use_runner false
              check_subtask false

              def time(**)
                interval = Legion::Extensions::Agentic::Integration.settings[:labyrinth][:thread_walker_interval_seconds]
                unless interval.is_a?(Numeric) && interval.real? && interval.finite? && interval.positive?
                  log.warn("labyrinth walk_thread invalid interval_seconds=#{interval}")
                  raise ArgumentError, 'thread_walker_interval_seconds must be positive'
                end

                log.debug { "labyrinth walk_thread interval_seconds=#{interval}" }
                interval
              end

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
