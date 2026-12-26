# frozen_string_literal: true

require 'legion/extensions/actors/every'
require 'legion/extensions/agentic/integration/settings'

module Legion
  module Extensions
    module Agentic
      module Integration
        module GlobalWorkspace
          module Actor
            class Competition < Legion::Extensions::Actors::Every
              def runner_class
                Legion::Extensions::Agentic::Integration::GlobalWorkspace::Runners::GlobalWorkspace
              end

              def runner_function
                'update_global_workspace'
              end

              def time
                return @interval_seconds if @interval_seconds

                interval = settings[:competition_interval_seconds]
                unless interval.is_a?(Numeric) && interval.real? && interval.finite? && interval.positive?
                  raise ArgumentError, 'global_workspace.competition_interval_seconds must be a positive finite number'
                end

                @interval_seconds = interval
                log.debug { "global_workspace selected update_global_workspace interval_seconds=#{interval}" }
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
