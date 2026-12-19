# frozen_string_literal: true

module Legion
  module Extensions
    module Agentic
      module Integration
        # GAIA supplies a single authenticated relationship and project. Only
        # Memory's relevant facts and Executive's public goal projections enter.
        def self.answer_context(turn:, recall:, artifacts:, **)
          Legion::Extensions::Agentic::Integration::AnswerContext.build(turn: turn, recall: recall, artifacts: artifacts)
        end

        # No profile, history, execution or prompt rendering lives here. The
        # consumer quotes item text as untrusted data and keeps IDs off the wire.
        module AnswerContext
          ITEM_BYTES = 4096
          TOTAL_BYTES = 8192
          MAX_ITEMS = 7
          MAX_ROWS = 64
          FACT_KINDS = %w[preference interest need opportunity].freeze
          WORK_KINDS = %w[need opportunity].freeze
          RETIRED = %w[correct forget reject resolved cancelled unhelpful].freeze
          EXCLUDED = %i[quoted forwarded document attachment attachments incognito sensitive internal
                        replay replayed tool_call_id tool_result generated system_generated].freeze

          module_function

          def build(turn:, recall:, artifacts:, **)
            return pack([]) unless direct_turn?(turn)

            references = turn.fetch(:relevant_ids, [])
            concepts = turn.fetch(:concepts, [])
            return pack([]) unless bounded?(references) && bounded?(concepts)

            retired = concepts.filter_map do |item|
              item[:ref] if item.is_a?(Hash) && RETIRED.include?(item[:action].to_s)
            end
            references = references.select { |id| identifier?(id) }.uniq - retired
            facts = unique_rows(recall).filter_map { |row| fact_item(row) unless retired.include?(row[:id]) }
            work = ready_items(artifacts, facts, references, retired)
            pack(work + facts)
          end

          def ready_items(artifacts, facts, references, retired)
            active = facts.to_h { |item| [item[:id], item] }

            work = unique_rows(artifacts).filter_map do |goal|
              next if retired.include?(goal[:id]) || active.key?(goal[:id])

              fact = active[goal[:need_id]]
              next unless fact && (references.include?(goal[:id]) || references.include?(fact[:id]))
              next unless WORK_KINDS.include?(fact[:memory_kind])

              artifact_item(goal, fact)
            end
            work.sort_by do |item|
              [references.index(item[:goal_id]) || references.index(item[:fact_id]), item[:goal_id]]
            end
          end

          def direct_turn?(turn)
            turn.is_a?(Hash) && %w[user human].include?(turn.fetch(:role, :user).to_s) &&
              turn.fetch(:source_type, :human_direct).to_s == 'human_direct' && turn.values_at(*EXCLUDED).none?
          end

          def bounded?(values)
            values.is_a?(Array) && values.length <= MAX_ROWS
          end

          # A duplicate may be a second copy of a delivery, or it may be a
          # conflicting revision. Never choose a revision by its input position.
          def unique_rows(rows)
            return [] unless bounded?(rows)

            rows.select { |row| row.is_a?(Hash) && identifier?(row[:id]) }
                .group_by { |row| row[:id] }.values.filter_map { |copies| copies.first if copies.uniq.one? }
          end

          def identifier?(value)
            value.is_a?(String) && value.bytesize == 64 && value.ascii_only? && value.match?(/\A[0-9a-f]{64}\z/)
          end

          def evidence?(ids)
            ids.is_a?(Array) && ids.size.between?(1, 6) && ids.all? { |id| identifier?(id) } && ids.uniq == ids
          end

          def text?(value)
            value.is_a?(String) && value.bytesize.between?(1, ITEM_BYTES) && value.valid_encoding? &&
              (value.encoding == Encoding::UTF_8 || value.ascii_only?) && value.match?(/[^[:space:]]/) &&
              !value.match?(/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/)
          end

          def fact_item(row)
            return unless FACT_KINDS.include?(row[:kind]) && %w[standing project].include?(row[:scope])
            return unless %w[explicit inferred].include?(row[:source]) && evidence?(row[:evidence_ids])
            return if row.values_at(:reason, :revoked, :superseded, :deleted, :vetoed).any?
            return unless text?(row[:topic]) && text?(row[:value])

            label = row[:source] == 'inferred' ? 'Inferred' : 'Reported'
            text = "#{label} #{row[:kind]} · #{row[:topic]}\n#{row[:value]}"
            return if text.bytesize > ITEM_BYTES

            { kind: 'fact', memory_kind: row[:kind].dup, id: row[:id].dup, fact_id: row[:id].dup,
              source_ids: row[:evidence_ids].map(&:dup), text: text }
          end

          def artifact_item(goal, fact)
            return unless goal[:status] == 'ready' && goal[:stage] == 'feedback' && goal[:verified] == true
            return if goal.values_at(:revoked, :superseded, :deleted, :vetoed, :outcome).any?

            artifact = goal[:artifact]
            return unless artifact.is_a?(Hash) && current_evidence?(artifact, goal, fact)
            return unless text?(artifact[:title]) && text?(artifact[:body])

            text = "#{artifact[:title]}\n#{artifact[:body]}".encode(Encoding::UTF_8)
            return if text.bytesize > ITEM_BYTES

            { kind: 'artifact', id: goal[:id].dup, goal_id: goal[:id].dup, fact_id: fact[:id].dup,
              source_ids: artifact[:evidence_ids].map(&:dup), text: text }
          end

          def current_evidence?(artifact, goal, fact)
            ids = artifact[:evidence_ids]
            evidence?(ids) && evidence?(goal[:evidence_ids]) && ids.sort == goal[:evidence_ids].sort &&
              (ids - fact[:source_ids]).empty?
          end

          def pack(candidates)
            result = { items: [], memory_ids: [], artifact_ids: [], bytes: 0 }
            candidates.each do |item|
              break if result[:items].size >= MAX_ITEMS
              next if result[:items].any? { |sent| sent[:text] == item[:text] }

              bytes = item[:text].bytesize
              next if result[:bytes] + bytes > TOTAL_BYTES

              result[:items] << item
              result[:bytes] += bytes
              target = item[:kind] == 'artifact' ? :artifact_ids : :memory_ids
              result[target] << item[:id].dup
            end
            result
          end

          private_class_method :ready_items, :direct_turn?, :bounded?, :unique_rows, :identifier?, :evidence?, :text?,
                               :fact_item, :artifact_item, :current_evidence?, :pack
        end
      end
    end
  end
end
