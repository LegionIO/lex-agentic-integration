# frozen_string_literal: true

require 'legion/extensions/agentic/integration/labyrinth/helpers/routes'
require 'legion/extensions/agentic/integration/settings'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Labyrinth
          module Runners
            module CognitiveLabyrinth
              include Legion::Extensions::Helpers::Lex
              extend Legion::Extensions::Definitions
              extend Legion::Extensions::Agentic::Integration::Labyrinth::Helpers::Routes

              ENGINE_INIT_LOCK = Mutex.new.freeze
              private_constant :ENGINE_INIT_LOCK

              def create_labyrinth(name:, domain: nil, labyrinth_id: nil, engine: nil, **)
                raise ArgumentError, 'name is required' if name.nil? || name.to_s.strip.empty?

                result = resolve_engine(engine).create_labyrinth(name: name, domain: domain, labyrinth_id: labyrinth_id)
                log.debug("[cognitive_labyrinth] runner: created labyrinth #{result.labyrinth_id[0..7]}")
                { success: true, labyrinth_id: result.labyrinth_id, name: result.name, domain: result.domain }
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :create_labyrinth)
                { success: false, error: e.message }
              end

              def add_node(labyrinth_id:, node_type:, content: nil, danger_level: nil, node_id: nil, engine: nil, **)
                raise ArgumentError, 'labyrinth_id is required' if labyrinth_id.nil?
                raise ArgumentError, 'node_type is required' if node_type.nil?

                node = resolve_engine(engine).add_node_to(
                  labyrinth_id: labyrinth_id, node_type: node_type,
                  content: content, danger_level: danger_level, node_id: node_id
                )
                { success: true, node_id: node.node_id, node_type: node.node_type }
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :add_node)
                { success: false, error: e.message }
              end

              def connect_nodes(labyrinth_id:, from_id:, to_id:,
                                bidirectional: Legion::Extensions::Agentic::Integration.settings[:labyrinth][:bidirectional], engine: nil, **)
                raise ArgumentError, 'labyrinth_id is required' if labyrinth_id.nil?

                resolve_engine(engine).connect_nodes(
                  labyrinth_id: labyrinth_id, from_id: from_id, to_id: to_id, bidirectional: bidirectional
                )
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :connect_nodes)
                { success: false, error: e.message }
              end

              def move(labyrinth_id:, node_id:, engine: nil, **)
                raise ArgumentError, 'labyrinth_id is required' if labyrinth_id.nil?
                raise ArgumentError, 'node_id is required' if node_id.nil?

                resolve_engine(engine).move(labyrinth_id: labyrinth_id, node_id: node_id)
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :move)
                { success: false, error: e.message }
              end

              def backtrack(labyrinth_id:, engine: nil, **)
                raise ArgumentError, 'labyrinth_id is required' if labyrinth_id.nil?

                resolve_engine(engine).backtrack(labyrinth_id: labyrinth_id)
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :backtrack)
                { success: false, error: e.message }
              end

              definition :walk_thread,
                         desc:             'Advance one unfinished labyrinth by one available step.',
                         remote_invocable: false,
                         mcp_exposed:      false,
                         inputs:           {},
                         outputs:          {
                           success: { type: :boolean }, status: { type: :symbol },
                           labyrinth_id: { type: :string }, node_id: { type: :string }, solved: { type: :boolean }
                         }

              def walk_thread(**)
                labyrinth_engine.walk_thread
              end

              def follow_thread(labyrinth_id:, engine: nil, **)
                raise ArgumentError, 'labyrinth_id is required' if labyrinth_id.nil?

                resolve_engine(engine).follow_thread(labyrinth_id: labyrinth_id)
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :follow_thread)
                { success: false, error: e.message }
              end

              def check_minotaur(labyrinth_id:, engine: nil, **)
                raise ArgumentError, 'labyrinth_id is required' if labyrinth_id.nil?

                resolve_engine(engine).check_minotaur(labyrinth_id: labyrinth_id)
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :check_minotaur)
                { success: false, error: e.message }
              end

              def labyrinth_report(labyrinth_id:, engine: nil, **)
                raise ArgumentError, 'labyrinth_id is required' if labyrinth_id.nil?

                result = resolve_engine(engine).labyrinth_report(labyrinth_id: labyrinth_id)
                { success: true }.merge(result)
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :labyrinth_report)
                { success: false, error: e.message }
              end

              def list_labyrinths(engine: nil, **)
                result = resolve_engine(engine).list_labyrinths
                { success: true, labyrinths: result, count: result.size }
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :list_labyrinths)
                { success: false, error: e.message }
              end

              def delete_labyrinth(labyrinth_id:, engine: nil, **)
                raise ArgumentError, 'labyrinth_id is required' if labyrinth_id.nil?

                resolve_engine(engine).delete_labyrinth(labyrinth_id: labyrinth_id)
              rescue ArgumentError => e
                handle_exception(e, level: :warn, operation: :delete_labyrinth)
                { success: false, error: e.message }
              end

              private

              def labyrinth_engine
                @labyrinth_engine || ENGINE_INIT_LOCK.synchronize do
                  @labyrinth_engine ||= Legion::Extensions::Agentic::Integration::Labyrinth::Helpers::LabyrinthEngine.new
                end
              end

              def resolve_engine(engine)
                engine || labyrinth_engine
              end
            end
          end
        end
      end
    end
  end
end
