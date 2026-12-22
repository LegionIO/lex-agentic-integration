# frozen_string_literal: true

module Legion
  module Extensions
    module Agentic
      module Integration
        module PhenomenalBinding
          module Helpers
            module Constants
              BINDING_TYPES = %i[perceptual conceptual temporal narrative emotional].freeze

              COHERENCE_LABELS = {
                (0.8..)     => :unified,
                (0.6...0.8) => :coherent,
                (0.4...0.6) => :fragmented,
                (0.2...0.4) => :dissociated,
                (..0.2)     => :unbound
              }.freeze

              STREAM_TYPES = %i[perception thought emotion memory intention prediction].freeze
            end
          end
        end
      end
    end
  end
end
