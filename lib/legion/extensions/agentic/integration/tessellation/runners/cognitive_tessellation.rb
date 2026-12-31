# frozen_string_literal: true

require 'legion/logging'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Tessellation
          module Runners
            module CognitiveTessellation
              include Legion::Logging::Helper
              include Legion::Extensions::Helpers::Lex if Legion::Extensions.const_defined?(:Helpers, false) &&
                                                          Legion::Extensions::Helpers.const_defined?(:Lex, false)

              def create_tile(tile_type:, shape:, domain:, coverage: nil, fit_score: nil, engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = engine || @default_engine
                tile = eng.create_tile(tile_type: tile_type, shape: shape, domain: domain,
                                       coverage: coverage, fit_score: fit_score)
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.info("create_tile shape=#{shape} coverage=#{tile.coverage} duration_ms=#{elapsed}")
                { success: true, tile: tile.to_h }
              end

              def expand_tile(tile_id:, amount: nil, engine: nil, **)
                eng = engine || @default_engine
                tile = eng.expand_tile(tile_id: tile_id, amount: amount || Legion::Extensions::Agentic::Integration::Tessellation::Helpers::Constants::COVERAGE_GROWTH)
                log.debug { "expand_tile id=#{tile_id} coverage=#{tile&.coverage}" }
                return { success: false, error: 'tile not found' } unless tile

                { success: true, tile: tile.to_h }
              end

              def connect_tiles(tile_a_id:, tile_b_id:, engine: nil, **)
                eng = engine || @default_engine
                result = eng.connect_tiles(tile_a_id: tile_a_id, tile_b_id: tile_b_id)
                log.debug { "connect_tiles a=#{tile_a_id} b=#{tile_b_id} connected=#{!result.nil?}" }
                return { success: false, error: 'one or both tiles not found' } unless result

                { success: true, **result }
              end

              def shrink_all(engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = engine || @default_engine
                eng.shrink_all!
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.debug { "shrink_all completed duration_ms=#{elapsed}" }
                { success: true }
              end

              def list_gaps(engine: nil, **)
                eng = engine || @default_engine
                gaps = eng.gapped_tiles
                log.debug { "list_gaps count=#{gaps.size}" }
                { success: true, count: gaps.size, tiles: gaps.map(&:to_h) }
              end

              def tessellation_status(engine: nil, **)
                eng = engine || @default_engine
                report = eng.tessellation_report
                log.debug { "tessellation_status gaps=#{report[:gapped_count]} seamless=#{report[:seamless_count]}" }
                { success: true, **report }
              end
            end
          end
        end
      end
    end
  end
end
