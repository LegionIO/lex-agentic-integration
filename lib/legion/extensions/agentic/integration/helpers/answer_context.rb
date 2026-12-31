# frozen_string_literal: true

require 'legion/logging/helper'
require 'legion/extensions/agentic/integration/settings'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Helpers
          # GAIA supplies scoped records. Only current facts and verified work
          # can contribute text, and only selected items earn receipt IDs.
          module AnswerContext
            extend Legion::Settings::Helper
            extend Legion::Logging::Helper

            FACT_KINDS = %w[preference interest need opportunity].freeze
            WORK_KINDS = %w[need opportunity].freeze
            RETIRED = %w[correct forget reject resolved cancelled unhelpful].freeze
            EXCLUDED = %i[quoted forwarded document attachment attachments incognito sensitive internal withdrawal
                          replay replayed tool_call_id tool_result generated system_generated].freeze

            module_function

            def build(turn:, recall:, artifacts:, **)
              started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
              integration = settings
              raise ArgumentError, 'agentic.integration must be a hash' unless integration.is_a?(Hash)

              limits = integration[:answer_context].dup
              validate_limits!(limits: limits)
              unless direct_turn?(turn: turn)
                log.debug('answer_context skipped reason=excluded_turn')
                return pack(candidates: [], limits: limits)
              end

              references = turn.fetch(:relevant_ids, [])
              concepts = turn.fetch(:concepts, [])
              unless bounded?(values: references, limits: limits) && bounded?(values: concepts, limits: limits)
                log.warn("answer_context rejected invalid turn rows max_rows=#{limits[:max_rows]}")
                return pack(candidates: [], limits: limits)
              end

              retired = concepts.filter_map do |item|
                item[:ref] if item.is_a?(Hash) && RETIRED.include?(item[:action].to_s)
              end
              references = references.select { |id| identifier?(value: id) }.uniq - retired
              facts = unique_rows(rows: recall, limits: limits).filter_map do |row|
                fact_item(row: row, limits: limits) unless retired.include?(row[:id])
              end
              work = ready_items(artifacts: artifacts, facts: facts, references: references, retired: retired, limits: limits)
              log.debug { "answer_context candidates facts=#{facts.size} work=#{work.size} retired=#{retired.size}" }
              result = pack(candidates: work + facts, limits: limits)
              elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
              if result[:items].empty?
                log.debug { "answer_context empty duration_ms=#{elapsed}" }
              else
                log.info("answer_context selected facts=#{result[:memory_ids].size} work=#{result[:artifact_ids].size} " \
                         "bytes=#{result[:bytes]} duration_ms=#{elapsed}")
              end
              result
            end

            def validate_limits!(limits:)
              raise ArgumentError, 'answer_context must be a hash' unless limits.is_a?(Hash)

              Legion::Extensions::Agentic::Integration::ANSWER_CONTEXT_CEILINGS.each do |key, ceiling|
                value = limits[key]
                next if value.is_a?(Integer) && value.between?(1, ceiling)

                raise ArgumentError, "answer_context.#{key} must be an integer between 1 and #{ceiling}"
              end
            end

            def ready_items(artifacts:, facts:, references:, retired:, limits:)
              active = facts.to_h { |item| [item[:id], item] }

              work = unique_rows(rows: artifacts, limits: limits).filter_map do |goal|
                next if retired.include?(goal[:id]) || active.key?(goal[:id])

                fact = active[goal[:need_id]]
                next unless fact && (references.include?(goal[:id]) || references.include?(fact[:id]))
                next unless WORK_KINDS.include?(fact[:memory_kind])

                artifact_item(goal: goal, fact: fact, limits: limits)
              end
              work.sort_by do |item|
                [references.index(item[:goal_id]) || references.index(item[:fact_id]), item[:goal_id]]
              end
            end

            def direct_turn?(turn:)
              turn.is_a?(Hash) && %w[user human].include?(turn.fetch(:role, :user).to_s) &&
                turn.fetch(:source_type, :human_direct).to_s == 'human_direct' &&
                turn.fetch(:content_type, :text).to_s == 'text' && turn.values_at(*EXCLUDED).none?
            end

            def bounded?(values:, limits:)
              values.is_a?(Array) && values.length <= limits[:max_rows]
            end

            # A duplicate may be a second copy of a delivery, or it may be a
            # conflicting revision. Never choose a revision by its input position.
            def unique_rows(rows:, limits:)
              unless bounded?(values: rows, limits: limits)
                log.warn("answer_context discarded invalid candidate list max_rows=#{limits[:max_rows]}")
                return []
              end

              rows.select { |row| row.is_a?(Hash) && identifier?(value: row[:id]) }
                  .group_by { |row| row[:id] }.values.filter_map { |copies| copies.first if copies.uniq.one? }
            end

            def identifier?(value:)
              value.is_a?(String) && value.bytesize == 64 && value.ascii_only? && value.match?(/\A[0-9a-f]{64}\z/)
            end

            def evidence?(ids:)
              ids.is_a?(Array) && ids.size.between?(1, 6) && ids.all? { |id| identifier?(value: id) } && ids.uniq == ids
            end

            def text?(value:, limits:)
              value.is_a?(String) && value.bytesize.between?(1, limits[:item_bytes]) && value.valid_encoding? &&
                (value.encoding == Encoding::UTF_8 || value.ascii_only?) && value.match?(/[^[:space:]]/) &&
                !value.match?(/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/)
            end

            def fact_item(row:, limits:)
              return unless FACT_KINDS.include?(row[:kind]) && %w[standing project].include?(row[:scope])
              return unless %w[explicit inferred].include?(row[:source]) && evidence?(ids: row[:evidence_ids])
              return if row.values_at(:reason, :revoked, :superseded, :deleted, :vetoed).any?
              return unless text?(value: row[:topic], limits: limits) && text?(value: row[:value], limits: limits)

              label = row[:source] == 'inferred' ? 'Inferred' : 'Reported'
              text = "#{label} #{row[:kind]} · #{row[:topic]}\n#{row[:value]}"
              return if text.bytesize > limits[:item_bytes]

              { kind: 'fact', memory_kind: row[:kind].dup, id: row[:id].dup, fact_id: row[:id].dup,
                source_ids: row[:evidence_ids].map(&:dup), text: text }
            end

            def artifact_item(goal:, fact:, limits:)
              return unless goal[:status] == 'ready' && goal[:stage] == 'feedback' && goal[:verified] == true
              return if goal.values_at(:revoked, :superseded, :deleted, :vetoed, :outcome).any?

              artifact = goal[:artifact]
              return unless artifact.is_a?(Hash) && current_evidence?(artifact: artifact, goal: goal, fact: fact)
              return unless text?(value: artifact[:title], limits: limits) && text?(value: artifact[:body], limits: limits)

              text = "#{artifact[:title]}\n#{artifact[:body]}".encode(Encoding::UTF_8)
              return if text.bytesize > limits[:item_bytes]

              { kind: 'artifact', id: goal[:id].dup, goal_id: goal[:id].dup, fact_id: fact[:id].dup,
                source_ids: artifact[:evidence_ids].map(&:dup), text: text }
            end

            def current_evidence?(artifact:, goal:, fact:)
              ids = artifact[:evidence_ids]
              evidence?(ids: ids) && evidence?(ids: goal[:evidence_ids]) && ids.sort == goal[:evidence_ids].sort &&
                (ids - fact[:source_ids]).empty?
            end

            def pack(candidates:, limits:)
              result = { items: [], memory_ids: [], artifact_ids: [], bytes: 0 }
              candidates.each do |item|
                break if result[:items].size >= limits[:max_items]
                next if result[:items].any? { |sent| sent[:text] == item[:text] }

                bytes = item[:text].bytesize
                next if result[:bytes] + bytes > limits[:total_bytes]

                result[:items] << item
                result[:bytes] += bytes
                target = item[:kind] == 'artifact' ? :artifact_ids : :memory_ids
                result[target] << item[:id].dup
              end
              result
            end

            private_class_method :validate_limits!, :ready_items, :direct_turn?, :bounded?, :unique_rows, :identifier?, :evidence?, :text?,
                                 :fact_item, :artifact_item, :current_evidence?, :pack
          end
        end
      end
    end
  end
end
