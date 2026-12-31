# frozen_string_literal: true

require 'legion/logging'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Context
          module Runners
            module Context
              include Legion::Logging::Helper
              include Legion::Extensions::Helpers::Lex if Legion::Extensions.const_defined?(:Helpers, false) &&
                                                          Legion::Extensions::Helpers.const_defined?(:Lex, false)

              def create_context(name:, domain: :general, cues: [], **)
                frame = context_manager.create_frame(name: name, domain: domain, cues: cues)
                log.debug("[context] created frame=#{name} domain=#{domain} cues=#{cues.size}")
                { success: true, frame: frame.to_h }
              end

              def activate_context(frame_id:, **)
                result = context_manager.activate(frame_id)
                log.debug { "activate_context frame_id=#{frame_id} found=#{!result.nil?}" }
                return { success: false, reason: :not_found } unless result

                frame = result[:frame]
                log.debug("[context] activated frame=#{frame.name} cost=#{result[:switch_cost].round(3)}")
                { success: true, frame: frame.to_h, switch_cost: result[:switch_cost] }
              end

              def detect_context(input_cues:, **)
                matches = context_manager.detect_context(input_cues)
                log.debug("[context] detect: #{matches.size} candidates for #{input_cues.size} cues")
                {
                  success:    true,
                  candidates: matches.map { |m| { frame: m[:frame].to_h, relevance: m[:relevance] } },
                  count:      matches.size,
                  best:       matches.first && { name: matches.first[:frame].name, relevance: matches.first[:relevance] }
                }
              end

              def auto_switch(input_cues:, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                result = context_manager.auto_switch(input_cues)
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.debug { "auto_switch better_match=#{!result.nil?} duration_ms=#{elapsed}" }
                return { success: true, switched: false, reason: :no_better_match } unless result

                frame = result[:frame]
                log.info("[context] auto-switched to frame=#{frame.name} cost=#{result[:switch_cost].round(3)}")
                { success: true, switched: true, frame: frame.to_h, switch_cost: result[:switch_cost] }
              end

              def current_context(**)
                frame = context_manager.current_frame
                log.debug { "current_context active=#{!frame.nil?}" }
                return { success: true, frame: nil } unless frame

                { success: true, frame: frame.to_h }
              end

              def update_context(**)
                context_manager.decay_all
                log.debug("[context] tick: frames=#{context_manager.frames.size} active=#{context_manager.current_frame&.name}")
                { success: true, frame_count: context_manager.frames.size, active: context_manager.current_frame&.name }
              end

              def add_cue(frame_id:, cue:, **)
                frame = context_manager.find(frame_id)
                log.debug { "add_cue frame_id=#{frame_id} found=#{!frame.nil?}" }
                return { success: false, reason: :not_found } unless frame

                frame.add_cue(cue)
                { success: true, frame: frame.to_h }
              end

              def frames_in_domain(domain:, **)
                frames = context_manager.in_domain(domain)
                log.debug { "frames_in_domain domain=#{domain} count=#{frames.size}" }
                { success: true, frames: frames.map(&:to_h), count: frames.size }
              end

              def remove_context(frame_id:, **)
                log.debug { "remove_context frame_id=#{frame_id}" }
                context_manager.remove(frame_id)
                { success: true }
              end

              def context_stats(**)
                stats = context_manager.to_h
                log.debug { "context_stats frames=#{context_manager.frames.size}" }
                { success: true, stats: stats }
              end

              private

              def context_manager
                @context_manager ||= Legion::Extensions::Agentic::Integration::Context::Helpers::ContextManager.new
              end
            end
          end
        end
      end
    end
  end
end
