# frozen_string_literal: true

require 'legion/extensions/agentic/integration/settings'
require 'legion/extensions/agentic/integration/labyrinth/helpers/constants'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Labyrinth
          module Helpers
            class Node
              attr_reader   :node_id, :node_type, :content, :connections, :danger_level
              attr_accessor :visited

              def initialize(node_id:, node_type:, content: nil, danger_level: nil, **)
                types = Legion::Extensions::Agentic::Integration::Labyrinth::Helpers::Constants::NODE_TYPES
                raise ArgumentError, "unknown node_type: #{node_type.inspect}; must be one of #{types.inspect}" unless types.include?(node_type)

                if danger_level.nil?
                  levels = Legion::Extensions::Agentic::Integration.settings[:labyrinth]
                  danger_level = node_type == :minotaur_lair ? levels[:minotaur_danger_level] : levels[:default_danger_level]
                end
                raise ArgumentError, 'danger_level must be numeric' unless danger_level.is_a?(Numeric) && danger_level.real? && danger_level.finite?

                @node_id      = node_id
                @node_type    = node_type
                @content      = content
                @connections  = []
                @visited      = false
                @danger_level = danger_level.clamp(0.0, 1.0)
              end

              def connect!(other_id)
                @connections << other_id unless @connections.include?(other_id)
                self
              end

              def disconnect!(other_id)
                @connections.delete(other_id)
                self
              end

              def dead_end?
                @node_type == :dead_end || (@connections.empty? && @node_type != :entrance && @node_type != :exit)
              end

              def junction?
                @node_type == :junction || @connections.size >= 3
              end

              def dangerous?
                return true if @node_type == :minotaur_lair

                threshold = Legion::Extensions::Agentic::Integration.settings[:labyrinth][:danger_threshold]
                raise ArgumentError, 'danger_threshold must be between 0 and 1' unless (0..1).cover?(threshold)

                @danger_level >= threshold
              end

              def to_h
                {
                  node_id:      @node_id,
                  node_type:    @node_type,
                  content:      @content,
                  connections:  @connections.dup,
                  visited:      @visited,
                  danger_level: @danger_level
                }
              end
            end
          end
        end
      end
    end
  end
end
