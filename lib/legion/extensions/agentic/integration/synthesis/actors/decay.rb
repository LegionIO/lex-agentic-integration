# frozen_string_literal: true

require 'legion/extensions/actors/every'
require 'legion/extensions/agentic/integration/settings'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Synthesis
          module Actor
            class Decay < Legion::Extensions::Actors::Every
              def runner_class
                Legion::Extensions::Agentic::Integration::Synthesis::Runners::CognitiveSynthesis
              end

              def runner_function
                log.debug { "synthesis selected decay_streams interval_seconds=#{time}" }
                'decay_streams'
              end

              def time
                interval = Legion::Extensions::Agentic::Integration.settings[:synthesis][:decay_interval_seconds]
                unless interval.is_a?(Numeric) && interval.real? && interval.finite? && interval.positive?
                  raise ArgumentError, 'synthesis.decay_interval_seconds must be a positive finite number'
                end

                interval
              end

              def run_now?
                false
              end

              def use_runner?
                false
              end

              def check_subtask?
                false
              end

              def generate_task?
                false
              end
            end
          end
        end
      end
    end
  end
end
