# frozen_string_literal: true

require 'securerandom'
require 'legion/extensions/agentic/integration/settings'
require 'legion/extensions/agentic/integration/phenomenal_binding/helpers/constants'

module Legion
  module Extensions
    module Agentic
      module Integration
        module PhenomenalBinding
          module Helpers
            class BindingUnit
              attr_reader :id, :stream_ids, :binding_type, :coherence, :attention_weight, :created_at

              def initialize(stream_ids:, binding_type:, coherence:,
                             attention_weight: Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:default_attention_weight], **)
                unless attention_weight.is_a?(Numeric) && attention_weight.real? && attention_weight.finite?
                  raise ArgumentError, 'attention_weight must be numeric'
                end

                @id              = ::SecureRandom.uuid
                @stream_ids      = stream_ids.dup
                @binding_type    = binding_type
                @coherence       = coherence.clamp(0.0, 1.0)
                @attention_weight = attention_weight.clamp(0.0, 1.0).to_f
                @created_at = Time.now.utc
              end

              def add_stream(stream_id:, **)
                @stream_ids << stream_id unless @stream_ids.include?(stream_id)
              end

              def remove_stream(stream_id:, **)
                @stream_ids.delete(stream_id)
              end

              def reinforce!
                boost = Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:binding_boost]
                raise ArgumentError, 'binding_boost must be between 0 and 1' unless (0..1).cover?(boost)

                @coherence = (@coherence + boost).clamp(0.0, 1.0)
              end

              def decay!
                decay = Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:binding_decay]
                raise ArgumentError, 'binding_decay must be between 0 and 1' unless (0..1).cover?(decay)

                @coherence = (@coherence - decay).clamp(0.0, 1.0)
              end

              def coherent?
                threshold = Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:coherence_threshold]
                raise ArgumentError, 'coherence_threshold must be between 0 and 1' unless (0..1).cover?(threshold)

                @coherence >= threshold
              end

              def coherence_label
                labels = Legion::Extensions::Agentic::Integration::PhenomenalBinding::Helpers::Constants::COHERENCE_LABELS
                labels.find { |range, _| range.cover?(@coherence) }&.last || :unbound
              end

              def stream_count
                @stream_ids.size
              end

              def to_h
                {
                  id:               @id,
                  stream_ids:       @stream_ids.dup,
                  binding_type:     @binding_type,
                  coherence:        @coherence.round(10),
                  attention_weight: @attention_weight.round(10),
                  coherent:         coherent?,
                  coherence_label:  coherence_label,
                  stream_count:     stream_count,
                  created_at:       @created_at
                }
              end
            end
          end
        end
      end
    end
  end
end
