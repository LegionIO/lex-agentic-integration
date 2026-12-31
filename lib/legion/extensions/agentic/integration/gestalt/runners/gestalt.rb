# frozen_string_literal: true

module Legion
  module Extensions
    module Agentic
      module Integration
        module Gestalt
          module Runners
            module Gestalt
              include Legion::Extensions::Helpers::Lex

              def store
                @store ||= Legion::Extensions::Agentic::Integration::Gestalt::Helpers::PatternStore.new
              end

              def learn_pattern(name:, elements:, domain: :general, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                pattern = store.add(name: name, elements: elements, domain: domain)
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.info("[gestalt] learned pattern=#{name} domain=#{domain} size=#{elements.size} duration_ms=#{elapsed}")
                { success: true, pattern: pattern.to_h }
              end

              def complete_pattern(fragment:, domain: nil, **)
                completions = store.complete(fragment, domain: domain)
                log.debug("[gestalt] complete: #{completions.size} candidates for #{fragment.size} elements")
                {
                  success:     true,
                  completions: completions,
                  count:       completions.size,
                  best:        completions.first
                }
              end

              def confirm_completion(pattern_id:, correct: true, **)
                result = if correct
                           store.reinforce(pattern_id)
                         else
                           store.penalize(pattern_id)
                         end
                log.debug { "confirm_completion missing pattern=#{pattern_id}" } unless result
                return { success: false, reason: :not_found } unless result

                log.debug("[gestalt] #{correct ? 'reinforced' : 'penalized'} pattern=#{pattern_id}")
                { success: true, pattern: result.to_h }
              end

              def group_items(items:, principle: :proximity, **)
                groups = case principle
                         when :proximity
                           store.group_by_proximity(items)
                         when :similarity
                           store.group_by_similarity(items)
                         else
                           [items]
                         end
                log.debug { "group_items principle=#{principle} groups=#{groups.size}" }
                { success: true, groups: groups, group_count: groups.size, principle: principle }
              end

              def update_gestalt(**)
                store.decay_all
                log.debug("[gestalt] tick: patterns=#{store.size}")
                { success: true, pattern_count: store.size }
              end

              def patterns_in_domain(domain:, **)
                patterns = store.in_domain(domain)
                log.debug { "patterns_in_domain domain=#{domain} count=#{patterns.size}" }
                { success: true, patterns: patterns.map(&:to_h), count: patterns.size }
              end

              def remove_pattern(id:, **)
                log.debug { "remove_pattern id=#{id}" }
                store.remove(id)
                { success: true }
              end

              def gestalt_stats(**)
                log.debug { "gestalt_stats patterns=#{store.size}" }
                { success: true, stats: store.to_h }
              end
            end
          end
        end
      end
    end
  end
end
