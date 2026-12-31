# frozen_string_literal: true

require 'legion/logging'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Boundary
          module Runners
            module CognitiveBoundary
              include Legion::Logging::Helper
              include Legion::Extensions::Agentic::Integration::Boundary::Helpers::Constants

              include Legion::Extensions::Helpers::Lex if defined?(Legion::Extensions::Helpers::Lex)

              def create_boundary(name:, engine: nil, boundary_type: :cognitive,
                                  permeability: Legion::Extensions::Agentic::Integration::Boundary::Helpers::Constants::DEFAULT_PERMEABILITY, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = engine || default_engine
                boundary = eng.create_boundary(name: name, boundary_type: boundary_type,
                                               permeability: permeability)
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.info("create_boundary type=#{boundary_type} permeability=#{boundary.permeability} duration_ms=#{elapsed}")
                { success: true, boundary: boundary.to_h }
              end

              def open_boundary(boundary_id:, engine: nil, amount: Legion::Extensions::Agentic::Integration::Boundary::Helpers::Constants::PERMEABILITY_BOOST,
                                **)
                eng = engine || default_engine
                result = eng.open_boundary(boundary_id: boundary_id, amount: amount)
                log.debug { "#{__method__} id=#{boundary_id} found=#{!result.nil?}" }
                return { success: false, error: 'boundary not found' } unless result

                log.info("#{__method__} id=#{boundary_id} integrity=#{result.integrity} permeability=#{result.permeability}")
                { success: true, boundary: result.to_h }
              end

              def close_boundary(boundary_id:, engine: nil, amount: Legion::Extensions::Agentic::Integration::Boundary::Helpers::Constants::PERMEABILITY_BOOST,
                                 **)
                eng = engine || default_engine
                result = eng.close_boundary(boundary_id: boundary_id, amount: amount)
                log.debug { "#{__method__} id=#{boundary_id} found=#{!result.nil?}" }
                return { success: false, error: 'boundary not found' } unless result

                log.info("#{__method__} id=#{boundary_id} integrity=#{result.integrity} permeability=#{result.permeability}")
                { success: true, boundary: result.to_h }
              end

              def violate_boundary(boundary_id:, engine: nil, **)
                eng = engine || default_engine
                result = eng.violate_boundary(boundary_id: boundary_id)
                log.debug { "#{__method__} id=#{boundary_id} found=#{!result.nil?}" }
                return { success: false, error: 'boundary not found' } unless result

                log.warn("boundary breached id=#{boundary_id} violations=#{result.violations}") if result.breached?
                { success: true, boundary: result.to_h }
              end

              def repair_boundary(boundary_id:, engine: nil, **)
                eng = engine || default_engine
                result = eng.repair_boundary(boundary_id: boundary_id)
                log.debug { "#{__method__} id=#{boundary_id} found=#{!result.nil?}" }
                return { success: false, error: 'boundary not found' } unless result

                log.info("#{__method__} id=#{boundary_id} integrity=#{result.integrity} permeability=#{result.permeability}")
                { success: true, boundary: result.to_h }
              end

              def seal_boundary(boundary_id:, engine: nil, **)
                eng = engine || default_engine
                result = eng.seal_boundary(boundary_id: boundary_id)
                log.debug { "#{__method__} id=#{boundary_id} found=#{!result.nil?}" }
                return { success: false, error: 'boundary not found' } unless result

                log.info("#{__method__} id=#{boundary_id} integrity=#{result.integrity} permeability=#{result.permeability}")
                { success: true, boundary: result.to_h }
              end

              def breached_boundaries(engine: nil, **)
                eng = engine || default_engine
                breached = eng.breached_boundaries.map(&:to_h)
                log.debug { "breached_boundaries count=#{breached.size}" }
                { success: true, breached: breached, count: breached.size }
              end

              def boundaries_by_type(boundary_type:, engine: nil, **)
                eng = engine || default_engine
                boundaries = eng.boundaries_by_type(boundary_type: boundary_type).map(&:to_h)
                log.debug { "boundaries_by_type count=#{boundaries.size}" }
                { success: true, boundaries: boundaries, count: boundaries.size }
              end

              def overall_integrity(engine: nil, **)
                eng = engine || default_engine
                integrity = eng.overall_integrity
                log.debug { "overall_integrity value=#{integrity}" }
                { success: true, integrity: integrity }
              end

              def overall_permeability(engine: nil, **)
                eng = engine || default_engine
                permeability = eng.overall_permeability
                log.debug { "overall_permeability value=#{permeability}" }
                { success: true, permeability: permeability }
              end

              def boundary_report(engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = engine || default_engine
                report = eng.boundary_report
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.debug { "boundary_report total=#{report[:total_boundaries]} duration_ms=#{elapsed}" }
                { success: true, report: report }
              end

              private

              def default_engine
                @default_engine ||= Legion::Extensions::Agentic::Integration::Boundary::Helpers::BoundaryEngine.new
              end
            end
          end
        end
      end
    end
  end
end
