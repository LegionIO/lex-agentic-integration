# frozen_string_literal: true

require 'securerandom'
require 'legion/extensions/agentic/integration/settings'
require 'legion/extensions/agentic/integration/labyrinth/helpers/labyrinth'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Labyrinth
          module Helpers
            class LabyrinthEngine
              include Legion::Logging::Helper

              attr_reader :labyrinths

              def initialize(**)
                @labyrinths = {}
              end

              def create_labyrinth(name:, domain: nil, labyrinth_id: nil, **)
                limit = Legion::Extensions::Agentic::Integration.settings[:labyrinth][:max_labyrinths]
                raise ArgumentError, 'max_labyrinths must be a nonnegative integer' unless limit.is_a?(Integer) && limit >= 0
                raise ArgumentError, "max labyrinths (#{limit}) reached" if @labyrinths.size >= limit

                id = labyrinth_id || SecureRandom.uuid
                labyrinth = Legion::Extensions::Agentic::Integration::Labyrinth::Helpers::Labyrinth.new(labyrinth_id: id, name: name, domain: domain)
                @labyrinths[id] = labyrinth
                log.debug("[cognitive_labyrinth] created labyrinth id=#{id[0..7]} name=#{name}")
                labyrinth
              end

              def add_node_to(labyrinth_id:, node_type:, content: nil, danger_level: nil, node_id: nil, **)
                labyrinth = fetch_labyrinth!(labyrinth_id)
                id        = node_id || SecureRandom.uuid

                node = Legion::Extensions::Agentic::Integration::Labyrinth::Helpers::Node.new(
                  node_id: id, node_type: node_type, content: content, danger_level: danger_level
                )
                labyrinth.add_node(node)
                log.debug("[cognitive_labyrinth] added node #{id[0..7]} type=#{node_type} to labyrinth #{labyrinth_id[0..7]}")
                node
              end

              def connect_nodes(labyrinth_id:, from_id:, to_id:,
                                bidirectional: Legion::Extensions::Agentic::Integration.settings[:labyrinth][:bidirectional], **)
                raise ArgumentError, 'bidirectional must be a boolean' unless [true, false].include?(bidirectional)

                labyrinth  = fetch_labyrinth!(labyrinth_id)
                from_node  = fetch_node!(labyrinth, from_id)
                to_node    = fetch_node!(labyrinth, to_id)

                from_node.connect!(to_id)
                to_node.connect!(from_id) if bidirectional
                { connected: true, from: from_id, to: to_id, bidirectional: bidirectional }
              end

              def move(labyrinth_id:, node_id:, **)
                labyrinth = fetch_labyrinth!(labyrinth_id)
                node      = labyrinth.move_to!(node_id)

                minotaur_result = check_minotaur(labyrinth_id: labyrinth_id)
                log.debug("[cognitive_labyrinth] moved to #{node_id[0..7]} type=#{node.node_type}")

                {
                  success:      true,
                  node_id:      node.node_id,
                  node_type:    node.node_type,
                  content:      node.content,
                  danger_level: node.danger_level,
                  solved:       labyrinth.solved?,
                  minotaur:     minotaur_result,
                  path_length:  labyrinth.path_length
                }
              end

              def backtrack(labyrinth_id:, **)
                labyrinth = fetch_labyrinth!(labyrinth_id)
                node      = labyrinth.backtrack!

                if node
                  log.debug("[cognitive_labyrinth] backtracked to #{node.node_id[0..7]}")
                  { success: true, node_id: node.node_id, node_type: node.node_type, path_length: labyrinth.path_length }
                else
                  log.debug('[cognitive_labyrinth] backtrack failed: no breadcrumbs')
                  { success: false, reason: :no_breadcrumbs }
                end
              end

              def walk_thread(**)
                candidates = @labyrinths.values
                candidates.each do |labyrinth|
                  next if labyrinth.solved?

                  node = labyrinth.follow_thread
                  next unless node

                  return { success: true, status: :advanced, labyrinth_id: labyrinth.labyrinth_id,
                           node_id: node.node_id, solved: labyrinth.solved? }
                end
                { success: true, status: :idle }
              end

              def follow_thread(labyrinth_id:, **)
                labyrinth = fetch_labyrinth!(labyrinth_id)
                node      = labyrinth.follow_thread

                if node
                  minotaur_result = check_minotaur(labyrinth_id: labyrinth_id)
                  log.debug("[cognitive_labyrinth] thread followed to #{node.node_id[0..7]}")
                  {
                    success:      true,
                    node_id:      node.node_id,
                    node_type:    node.node_type,
                    content:      node.content,
                    danger_level: node.danger_level,
                    solved:       labyrinth.solved?,
                    minotaur:     minotaur_result
                  }
                else
                  log.debug('[cognitive_labyrinth] thread exhausted: no unvisited nodes from current')
                  { success: false, reason: :thread_exhausted }
                end
              end

              def check_minotaur(labyrinth_id:, **)
                labyrinth = fetch_labyrinth!(labyrinth_id)
                node      = labyrinth.current_node
                return { encountered: false } unless node

                if node.node_type == :minotaur_lair
                  log.debug("[cognitive_labyrinth] MINOTAUR ENCOUNTERED at #{node.node_id[0..7]}")
                  {
                    encountered:   true,
                    node_id:       node.node_id,
                    danger_level:  node.danger_level,
                    danger_label:  danger_label_for(node.danger_level),
                    misconception: node.content
                  }
                elsif node.dangerous?
                  {
                    encountered:  false,
                    warning:      true,
                    danger_level: node.danger_level,
                    danger_label: danger_label_for(node.danger_level)
                  }
                else
                  { encountered: false }
                end
              end

              def labyrinth_report(labyrinth_id:, **)
                labyrinth = fetch_labyrinth!(labyrinth_id)
                nodes_by_type = labyrinth.nodes.values.group_by(&:node_type).transform_values(&:count)

                labyrinth.to_h.merge(
                  nodes_by_type:    nodes_by_type,
                  visited_count:    labyrinth.nodes.values.count(&:visited),
                  breadcrumb_trail: labyrinth.breadcrumbs.dup,
                  lost:             labyrinth.lost?
                )
              end

              def list_labyrinths(**)
                @labyrinths.values.map(&:to_h)
              end

              def delete_labyrinth(labyrinth_id:, **)
                raise ArgumentError, "labyrinth #{labyrinth_id.inspect} not found" unless @labyrinths.key?(labyrinth_id)

                @labyrinths.delete(labyrinth_id)
                { deleted: true, labyrinth_id: labyrinth_id }
              end

              private

              def fetch_labyrinth!(labyrinth_id)
                @labyrinths.fetch(labyrinth_id) do
                  raise ArgumentError, "labyrinth #{labyrinth_id.inspect} not found"
                end
              end

              def fetch_node!(labyrinth, node_id)
                labyrinth.nodes.fetch(node_id) do
                  raise ArgumentError, "node #{node_id.inspect} not found in labyrinth #{labyrinth.labyrinth_id.inspect}"
                end
              end

              def danger_label_for(level)
                labels = Legion::Extensions::Agentic::Integration::Labyrinth::Helpers::Constants::DANGER_LABELS
                labels.find { |range, _| range.cover?(level) }&.last || :lethal
              end
            end
          end
        end
      end
    end
  end
end
