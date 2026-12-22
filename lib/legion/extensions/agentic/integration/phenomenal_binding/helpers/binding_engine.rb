# frozen_string_literal: true

require 'legion/extensions/agentic/integration/settings'
require 'legion/extensions/agentic/integration/phenomenal_binding/helpers/constants'
require 'legion/extensions/agentic/integration/phenomenal_binding/helpers/stream'
require 'legion/extensions/agentic/integration/phenomenal_binding/helpers/binding_unit'

module Legion
  module Extensions
    module Agentic
      module Integration
        module PhenomenalBinding
          module Helpers
            class BindingEngine
              def initialize(**)
                @streams  = {}
                @bindings = {}
              end

              def register_stream(stream_type:, content:, salience: Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:default_salience],
                                  domain: nil, **)
                return nil unless Legion::Extensions::Agentic::Integration::PhenomenalBinding::Helpers::Constants::STREAM_TYPES.include?(stream_type)

                limit = Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:max_streams]
                raise ArgumentError, 'max_streams must be a positive integer' unless limit.is_a?(Integer) && limit.positive?

                stream = Legion::Extensions::Agentic::Integration::PhenomenalBinding::Helpers::Stream.new(
                  stream_type: stream_type,
                  content:     content,
                  salience:    salience,
                  domain:      domain
                )
                (@streams.size - limit + 1).times { @streams.shift }
                @streams[stream.id] = stream
                stream
              end

              def create_binding(stream_ids:, binding_type:,
                                 attention_weight: Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:default_attention_weight], **)
                return nil unless Legion::Extensions::Agentic::Integration::PhenomenalBinding::Helpers::Constants::BINDING_TYPES.include?(binding_type)

                limit = Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:max_bindings]
                raise ArgumentError, 'max_bindings must be a positive integer' unless limit.is_a?(Integer) && limit.positive?

                valid_ids   = stream_ids.select { |id| @streams.key?(id) }
                coherence   = compute_initial_coherence(valid_ids)
                binding     = Legion::Extensions::Agentic::Integration::PhenomenalBinding::Helpers::BindingUnit.new(
                  stream_ids:       valid_ids,
                  binding_type:     binding_type,
                  coherence:        coherence,
                  attention_weight: attention_weight
                )
                (@bindings.size - limit + 1).times { @bindings.shift }
                @bindings[binding.id] = binding
                binding
              end

              def reinforce_binding(binding_id:, **)
                binding = @bindings[binding_id]
                return { status: :not_found, binding_id: binding_id } unless binding

                binding.reinforce!
                { status: :reinforced, binding_id: binding_id, coherence: binding.coherence }
              end

              def dissolve_binding(binding_id:, **)
                return { status: :not_found, binding_id: binding_id } unless @bindings.key?(binding_id)

                @bindings.delete(binding_id)
                { status: :dissolved, binding_id: binding_id }
              end

              def unified_experience
                coherent = @bindings.values.select(&:coherent?)
                return nil if coherent.empty?

                coherent.max_by { |b| b.coherence * b.attention_weight }
              end

              def fragmentation_index
                total = @streams.size
                return 0.0 if total.zero?

                (unbound_streams.size.to_f / total).round(10)
              end

              def binding_by_type(binding_type:, **)
                @bindings.values.select { |b| b.binding_type == binding_type }
              end

              def streams_for_binding(binding_id:, **)
                binding = @bindings[binding_id]
                return [] unless binding

                binding.stream_ids.filter_map { |id| @streams[id] }
              end

              def unbound_streams
                bound_ids = @bindings.values.flat_map(&:stream_ids).to_set
                @streams.values.reject { |s| bound_ids.include?(s.id) }
              end

              def decay_all
                @bindings.each_value(&:decay!)
              end

              def prune_incoherent
                @bindings.delete_if { |_, b| !b.coherent? }
              end

              def consciousness_report
                experience = unified_experience
                distribution = coherence_distribution

                {
                  unified_experience:     experience&.to_h,
                  fragmentation_index:    fragmentation_index,
                  coherence_distribution: distribution,
                  stream_count:           @streams.size,
                  binding_count:          @bindings.size,
                  unbound_count:          unbound_streams.size
                }
              end

              def to_h
                {
                  stream_count:  @streams.size,
                  binding_count: @bindings.size,
                  unbound_count: unbound_streams.size,
                  fragmentation: fragmentation_index
                }
              end

              private

              def compute_initial_coherence(stream_ids)
                return 0.0 if stream_ids.empty?

                saliences = stream_ids.filter_map { |id| @streams[id]&.salience }
                return 0.0 if saliences.empty?

                (saliences.sum / saliences.size).round(10)
              end

              def coherence_distribution
                Legion::Extensions::Agentic::Integration::PhenomenalBinding::Helpers::Constants::COHERENCE_LABELS.to_h do |_range, label|
                  count = @bindings.values.count { |b| b.coherence_label == label }
                  [label, count]
                end
              end
            end
          end
        end
      end
    end
  end
end
