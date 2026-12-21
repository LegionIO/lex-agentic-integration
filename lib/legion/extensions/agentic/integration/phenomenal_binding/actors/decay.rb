# frozen_string_literal: true

require 'legion/extensions/actors/every'

module Legion
  module Extensions
    module Agentic
      module Integration
        module PhenomenalBinding
          module Actor
            class Decay < Legion::Extensions::Actors::Every
              # Only this runner's in-memory bindings decay. No task chain is needed.
              time 120
              use_runner false
              check_subtask false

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
