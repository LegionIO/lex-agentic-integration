# frozen_string_literal: true

require 'legion/logging'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Tapestry
          module Runners
            module CognitiveTapestry
              include Legion::Extensions::Helpers::Lex if Legion::Extensions.const_defined?(:Helpers, false) &&
                                                          Legion::Extensions::Helpers.const_defined?(:Lex, false)
              include Legion::Logging::Helper

              def spin_thread(thread_type:, domain:, content:,
                              strength: nil, color: nil, engine: nil, **)
                eng = resolve_engine(engine)
                t   = eng.spin_thread(
                  thread_type: thread_type,
                  domain:      domain,
                  content:     content,
                  strength:    strength,
                  color:       color
                )
                log.debug("[cognitive_tapestry] spin_thread: type=#{thread_type} domain=#{domain}")
                { success: true, thread: t.to_h }
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :spin_thread)
                { success: false, error: e.message }
              end

              def create_tapestry(name:, pattern:, capacity: 50, engine: nil, **)
                eng = resolve_engine(engine)
                tap = eng.create_tapestry(name: name, pattern: pattern, capacity: capacity)
                threads_arr = eng.all_threads
                log.debug("[cognitive_tapestry] create_tapestry: name=#{name} pattern=#{pattern}")
                { success: true, tapestry: tap.to_h(threads_arr) }
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :create_tapestry)
                { success: false, error: e.message }
              end

              def weave(thread_id:, tapestry_id:, engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = resolve_engine(engine)
                eng.weave(thread_id: thread_id, tapestry_id: tapestry_id)
                log.debug("[cognitive_tapestry] weave: thread_id=#{thread_id[0..7]} tapestry_id=#{tapestry_id[0..7]}")
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.info("thread woven tapestry=#{tapestry_id} duration_ms=#{elapsed}")
                { success: true }
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :weave)
                { success: false, error: e.message }
              end

              def list_tapestries(engine: nil, pattern: nil, fraying_only: false, **)
                eng         = resolve_engine(engine)
                threads_arr = eng.all_threads
                results     = eng.all_tapestries

                results = results.select { |tap| tap.pattern == pattern.to_sym } if pattern
                results = results.select { |tap| tap.fraying?(threads_arr) }     if fraying_only

                log.debug("[cognitive_tapestry] list_tapestries: count=#{results.size}")
                {
                  success:    true,
                  tapestries: results.map { |tap| tap.to_h(threads_arr) },
                  count:      results.size
                }
              end

              def loom_status(engine: nil, **)
                eng = resolve_engine(engine)
                log.debug('[cognitive_tapestry] loom_status')
                { success: true, report: eng.tapestry_report }
              end

              private

              def resolve_engine(engine)
                engine || default_engine
              end

              def default_engine
                @default_engine ||= Legion::Extensions::Agentic::Integration::Tapestry::Helpers::LoomEngine.new
              end
            end
          end
        end
      end
    end
  end
end
