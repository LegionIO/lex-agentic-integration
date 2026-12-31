# frozen_string_literal: true

require 'legion/logging/helper'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Integration
          module Runners
            module CognitiveIntegration
              include Legion::Logging::Helper
              include Legion::Extensions::Helpers::Lex if defined?(Legion::Extensions::Helpers::Lex)

              def add_signal(modality:, content:, confidence: 0.5, salience: 0.5, engine: nil, **)
                eng = engine || default_engine
                signal = eng.add_signal(modality: modality, content: content,
                                        confidence: confidence, salience: salience)
                log.debug { "add_signal modality=#{modality} confidence=#{confidence} salience=#{salience}" }
                { success: true, signal: signal.to_h }
              end

              def remove_signal(signal_id:, engine: nil, **)
                eng = engine || default_engine
                signal = eng.remove_signal(signal_id: signal_id)
                log.debug { "remove_signal id=#{signal_id} removed=#{!signal.nil?}" }
                return { success: false, error: 'signal not found' } unless signal

                { success: true, removed: signal.to_h }
              end

              def integrate(signal_ids:, engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = engine || default_engine
                rep = eng.integrate(signal_ids: signal_ids)
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                unless rep
                  log.debug { "#{__method__} skipped reason=insufficient_signals duration_ms=#{elapsed}" }
                  return { success: false, error: 'insufficient signals for binding' }
                end

                log.info("#{__method__} bound signals=#{rep.signal_ids.size} coherence=#{rep.coherence} duration_ms=#{elapsed}")

                { success: true, representation: rep.to_h }
              end

              def integrate_by_modalities(modalities:, engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = engine || default_engine
                rep = eng.integrate_by_modalities(modalities: modalities)
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                unless rep
                  log.debug { "#{__method__} skipped reason=insufficient_signals duration_ms=#{elapsed}" }
                  return { success: false, error: 'insufficient matching signals' }
                end

                log.info("#{__method__} bound signals=#{rep.signal_ids.size} coherence=#{rep.coherence} duration_ms=#{elapsed}")

                { success: true, representation: rep.to_h }
              end

              def integrate_all_salient(engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = engine || default_engine
                rep = eng.integrate_all_salient
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                unless rep
                  log.debug { "#{__method__} skipped reason=insufficient_signals duration_ms=#{elapsed}" }
                  return { success: false, error: 'insufficient salient signals' }
                end

                log.info("#{__method__} bound signals=#{rep.signal_ids.size} coherence=#{rep.coherence} duration_ms=#{elapsed}")

                { success: true, representation: rep.to_h }
              end

              def reinforce(representation_id:, engine: nil, **)
                eng = engine || default_engine
                rep = eng.reinforce(representation_id: representation_id)
                log.debug { "reinforce representation=#{representation_id} strength=#{rep&.binding_strength}" }
                return { success: false, error: 'representation not found' } unless rep

                { success: true, representation: rep.to_h }
              end

              def disrupt(representation_id:, amount: nil, engine: nil, **)
                eng = engine || default_engine
                amt = amount || Legion::Extensions::Agentic::Integration::Integration::Helpers::Constants::CONFLICT_PENALTY
                rep = eng.disrupt(representation_id: representation_id, amount: amt)
                log.debug { "disrupt representation=#{representation_id} strength=#{rep&.binding_strength}" }
                return { success: false, error: 'representation not found' } unless rep

                { success: true, representation: rep.to_h }
              end

              def decay(engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = engine || default_engine
                result = eng.decay_all!
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.debug { "decay representations_remaining=#{result[:representations_remaining]} duration_ms=#{elapsed}" }
                { success: true, **result }
              end

              def signals_by_modality(modality:, engine: nil, **)
                eng = engine || default_engine
                signals = eng.signals_by_modality(modality: modality).map(&:to_h)
                log.debug { "signals_by_modality modality=#{modality} count=#{signals.size}" }
                { success: true, signals: signals }
              end

              def coherent_representations(engine: nil, **)
                eng = engine || default_engine
                representations = eng.coherent_representations.map(&:to_h)
                log.debug { "coherent_representations count=#{representations.size}" }
                { success: true, representations: representations }
              end

              def integration_report(engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = engine || default_engine
                report = eng.integration_report
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.debug { "integration_report coherent=#{report[:coherent_count]} fragmented=#{report[:fragmented_count]} duration_ms=#{elapsed}" }
                { success: true, report: report }
              end

              def status(engine: nil, **)
                eng = engine || default_engine
                summary = eng.to_h
                log.debug { "integration status signals=#{summary[:total_signals]} representations=#{summary[:total_representations]}" }
                { success: true, **summary }
              end

              private

              def default_engine
                @default_engine ||= Legion::Extensions::Agentic::Integration::Integration::Helpers::IntegrationEngine.new
              end
            end
          end
        end
      end
    end
  end
end
