# frozen_string_literal: true

require 'legion/extensions/agentic/integration/settings'

module Legion
  module Extensions
    module Agentic
      module Integration
        module PhenomenalBinding
          module Runners
            module PhenomenalBinding
              include Legion::Extensions::Helpers::Lex

              ENGINE_INIT_LOCK = Mutex.new.freeze
              private_constant :ENGINE_INIT_LOCK

              def register_stream(stream_type:, content:,
                                  salience: Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:default_salience],
                                  domain: nil, **)
                stream = engine.register_stream(
                  stream_type: stream_type,
                  content:     content,
                  salience:    salience,
                  domain:      domain
                )
                if stream.nil?
                  log.debug("[phenomenal_binding] register_stream rejected: type=#{stream_type.inspect} " \
                            '(unknown stream_type)')
                  { status: :rejected, reason: :unknown_stream_type, stream_type: stream_type }
                else
                  log.debug("[phenomenal_binding] register_stream: type=#{stream_type} " \
                            "salience=#{stream.salience.round(2)} domain=#{domain}")
                  { status: :registered, stream: stream.to_h }
                end
              end

              def create_binding(stream_ids:, binding_type:,
                                 attention_weight: Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:default_attention_weight], **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                result = engine.create_binding(
                  stream_ids:       stream_ids,
                  binding_type:     binding_type,
                  attention_weight: attention_weight
                )
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                unless result
                  log.warn("create_binding rejected reason=unknown_binding_type type=#{binding_type} duration_ms=#{elapsed}")
                  return { success: false, status: :rejected, reason: :unknown_binding_type, binding_type: binding_type }
                end

                log.info("[phenomenal_binding] create_binding: type=#{binding_type} " \
                         "streams=#{result.stream_count} coherence=#{result.coherence.round(2)} duration_ms=#{elapsed}")
                { status: :bound, binding: result.to_h }
              end

              def reinforce_binding(binding_id:, **)
                result = engine.reinforce_binding(binding_id: binding_id)
                log.debug("[phenomenal_binding] reinforce_binding: id=#{binding_id} " \
                          "coherence=#{result[:coherence]&.round(2)}")
                result
              end

              def dissolve_binding(binding_id:, **)
                result = engine.dissolve_binding(binding_id: binding_id)
                log.debug("[phenomenal_binding] dissolve_binding: id=#{binding_id} status=#{result[:status]}")
                result
              end

              def unified_experience(**)
                experience = engine.unified_experience
                log.debug('[phenomenal_binding] unified_experience: ' \
                          "coherence=#{experience&.coherence&.round(2) || 'none'}")
                { unified_experience: experience&.to_h }
              end

              def fragmentation_index(**)
                index = engine.fragmentation_index
                log.debug("[phenomenal_binding] fragmentation_index=#{index.round(3)}")
                { fragmentation_index: index }
              end

              def binding_by_type(binding_type:, **)
                bindings = engine.binding_by_type(binding_type: binding_type)
                log.debug("[phenomenal_binding] binding_by_type: type=#{binding_type} count=#{bindings.size}")
                { binding_type: binding_type, bindings: bindings.map(&:to_h) }
              end

              def streams_for_binding(binding_id:, **)
                streams = engine.streams_for_binding(binding_id: binding_id)
                log.debug("[phenomenal_binding] streams_for_binding: id=#{binding_id} count=#{streams.size}")
                { binding_id: binding_id, streams: streams.map(&:to_h) }
              end

              def unbound_streams(**)
                streams = engine.unbound_streams
                log.debug("[phenomenal_binding] unbound_streams: count=#{streams.size}")
                { unbound_streams: streams.map(&:to_h) }
              end

              def decay_all(**)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                engine.decay_all
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.debug { "decay_all bindings decayed duration_ms=#{elapsed}" }
                { status: :decayed }
              end

              def prune_incoherent(**)
                engine.prune_incoherent
                log.debug('[phenomenal_binding] prune_incoherent: incoherent bindings removed')
                { status: :pruned }
              end

              def consciousness_report(**)
                report = engine.consciousness_report
                log.debug('[phenomenal_binding] consciousness_report: ' \
                          "fragmentation=#{report[:fragmentation_index].round(3)} " \
                          "bindings=#{report[:binding_count]}")
                report
              end

              def engine_stats(**)
                stats = engine.to_h
                log.debug { "engine_stats streams=#{stats[:stream_count]} bindings=#{stats[:binding_count]}" }
                stats
              end

              private

              def engine(**)
                @engine || ENGINE_INIT_LOCK.synchronize do
                  @engine ||= Legion::Extensions::Agentic::Integration::PhenomenalBinding::Helpers::BindingEngine.new
                end
              end
            end
          end
        end
      end
    end
  end
end
