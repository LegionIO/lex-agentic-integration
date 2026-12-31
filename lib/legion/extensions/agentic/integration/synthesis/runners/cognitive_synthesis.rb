# frozen_string_literal: true

module Legion
  module Extensions
    module Agentic
      module Integration
        module Synthesis
          module Runners
            module CognitiveSynthesis
              include Legion::Extensions::Helpers::Lex if Legion::Extensions.const_defined?(:Helpers, false) &&
                                                          Legion::Extensions::Helpers.const_defined?(:Lex, false)

              def add_stream(stream_type:, content:, weight: Legion::Extensions::Agentic::Integration::Synthesis::Helpers::Constants::DEFAULT_WEIGHT,
                             confidence: Legion::Extensions::Agentic::Integration::Synthesis::Helpers::Constants::DEFAULT_WEIGHT, engine: nil, **)
                target = engine || synthesis_engine
                result = target.add_stream(stream_type: stream_type, content: content,
                                           weight: weight, confidence: confidence)
                log.debug("[cognitive_synthesis] runner add_stream type=#{stream_type}")
                result
              end

              def remove_stream(stream_id:, engine: nil, **)
                target = engine || synthesis_engine
                log.debug("[cognitive_synthesis] runner remove_stream id=#{stream_id[0..7]}")
                target.remove_stream(stream_id: stream_id)
              end

              def synthesize(engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                target = engine || synthesis_engine
                log.debug('[cognitive_synthesis] runner synthesize')
                result = target.synthesize!
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.debug { "synthesize success=#{result[:success]} reason=#{result[:error]} duration_ms=#{elapsed}" }
                result
              end

              def decay_streams(engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                target = engine || synthesis_engine
                log.debug('[cognitive_synthesis] runner decay_streams')
                result = target.decay_all!
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                if result[:streams_removed].positive?
                  log.info("decay_streams removed=#{result[:streams_removed]} remaining=#{result[:streams_remaining]} duration_ms=#{elapsed}")
                else
                  log.debug { "decay_streams removed=0 duration_ms=#{elapsed}" }
                end
                result
              end

              def check_conflict(stream_id_a:, stream_id_b:, engine: nil, **)
                target = engine || synthesis_engine
                log.debug("[cognitive_synthesis] runner check_conflict #{stream_id_a[0..7]}<>#{stream_id_b[0..7]}")
                target.stream_conflict?(stream_id_a: stream_id_a, stream_id_b: stream_id_b)
              end

              def dominant_stream(engine: nil, **)
                target = engine || synthesis_engine
                log.debug('[cognitive_synthesis] runner dominant_stream')
                target.dominant_stream
              end

              def synthesis_history(limit: 10, engine: nil, **)
                target = engine || synthesis_engine
                log.debug("[cognitive_synthesis] runner synthesis_history limit=#{limit}")
                target.synthesis_history(limit: limit)
              end

              def average_coherence(window: 10, engine: nil, **)
                target = engine || synthesis_engine
                log.debug("[cognitive_synthesis] runner average_coherence window=#{window}")
                target.average_coherence(window: window)
              end

              def status(engine: nil, **)
                target = engine || synthesis_engine
                stats  = target.to_h
                log.debug("[cognitive_synthesis] runner status streams=#{stats[:stream_count]}")
                { success: true }.merge(stats)
              end

              private

              def synthesis_engine
                @synthesis_engine ||= Legion::Extensions::Agentic::Integration::Synthesis::Helpers::SynthesisEngine.new
              end
            end
          end
        end
      end
    end
  end
end
