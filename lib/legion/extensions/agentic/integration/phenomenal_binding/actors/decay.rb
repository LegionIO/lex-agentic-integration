# frozen_string_literal: true

require 'legion/extensions/actors/every'
require 'legion/extensions/agentic/integration/settings'

module Legion
  module Extensions
    module Agentic
      module Integration
        module PhenomenalBinding
          module Actor
            class Decay < Legion::Extensions::Actors::Every
              # Only this runner's in-memory bindings decay. No task chain is needed.
              use_runner false
              check_subtask false

              def time(**)
                return @interval_seconds if @interval_seconds

                interval = settings[:decay_interval_seconds]
                unless interval.is_a?(Numeric) && interval.real? && interval.finite? && interval.positive?
                  raise ArgumentError, 'phenomenal_binding.decay_interval_seconds must be a positive finite number'
                end

                @interval_seconds = interval
                log.debug { "phenomenal_binding decay_all interval_seconds=#{interval}" }
                interval
              end

              def runner_class
                Legion::Extensions::Agentic::Integration::PhenomenalBinding::Runners::PhenomenalBinding
              end

              def runner_function
                'decay_all'
              end
            end
          end
        end
      end
    end
  end
end
