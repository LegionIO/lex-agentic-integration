# frozen_string_literal: true

require 'legion/extensions/actors/every'
require 'legion/extensions/agentic/integration/settings'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Integration
          module Actor
            class Decay < Legion::Extensions::Actors::Every
              use_runner false
              check_subtask false
              def runner_class
                Legion::Extensions::Agentic::Integration::Integration::Runners::CognitiveIntegration
              end

              def runner_function
                'decay'
              end

              def time
                return @interval_seconds if @interval_seconds

                interval = settings[:decay_interval_seconds]
                unless interval.is_a?(Numeric) && interval.real? && interval.finite? && interval.positive?
                  raise ArgumentError, 'integration.decay_interval_seconds must be a positive finite number'
                end

                @interval_seconds = interval
                log.debug { "integration selected decay interval_seconds=#{interval}" }
                interval
              end
            end
          end
        end
      end
    end
  end
end
