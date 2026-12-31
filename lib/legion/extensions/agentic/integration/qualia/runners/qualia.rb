# frozen_string_literal: true

require 'legion/logging'

module Legion
  module Extensions
    module Agentic
      module Integration
        module Qualia
          module Runners
            module Qualia
              include Legion::Logging::Helper
              include Legion::Extensions::Helpers::Lex if Legion::Extensions.const_defined?(:Helpers, false) &&
                                                          Legion::Extensions::Helpers.const_defined?(:Lex, false)

              def create_quale(content:, modality: :abstract, quality: :smooth, texture: :fluid, vividness: nil,
                               valence: nil, engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = engine || @default_engine
                quale = eng.create_quale(content: content, modality: modality, quality: quality,
                                         texture: texture,
                                         vividness: vividness || Legion::Extensions::Agentic::Integration::Qualia::Helpers::Constants::DEFAULT_VIVIDNESS,
                                         valence: valence || Legion::Extensions::Agentic::Integration::Qualia::Helpers::Constants::DEFAULT_VALENCE)
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.info("create_quale modality=#{quale.modality} vividness=#{quale.vividness} duration_ms=#{elapsed}")
                { success: true, quale: quale.to_h }
              end

              def intensify_quale(quale_id:, amount: nil, engine: nil, **)
                eng = engine || @default_engine
                quale = eng.intensify(quale_id: quale_id,
                                      amount:   amount || Legion::Extensions::Agentic::Integration::Qualia::Helpers::Constants::VIVIDNESS_BOOST)
                log.debug { "intensify_quale id=#{quale_id} vividness=#{quale&.vividness}" }
                return { success: false, error: 'quale not found' } unless quale

                { success: true, quale: quale.to_h }
              end

              def fade_all(engine: nil, **)
                started = ::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond)
                eng = engine || @default_engine
                result = eng.fade_all!
                elapsed = (::Process.clock_gettime(::Process::CLOCK_MONOTONIC, :float_millisecond) - started).round(3)
                log.debug { "fade_all remaining=#{result[:remaining]} duration_ms=#{elapsed}" }
                { success: true, **result }
              end

              def vivid_experiences(engine: nil, **)
                eng = engine || @default_engine
                qualia = eng.vivid_experiences
                log.debug { "vivid_experiences count=#{qualia.size}" }
                { success: true, count: qualia.size, qualia: qualia.map(&:to_h) }
              end

              def by_modality(modality:, engine: nil, **)
                eng = engine || @default_engine
                qualia = eng.by_modality(modality: modality)
                log.debug { "by_modality modality=#{modality} count=#{qualia.size}" }
                { success: true, count: qualia.size, qualia: qualia.map(&:to_h) }
              end

              def phenomenal_richness(engine: nil, **)
                eng = engine || @default_engine
                richness = eng.phenomenal_richness
                label = Legion::Extensions::Agentic::Integration::Qualia::Helpers::Constants.label_for(
                  Legion::Extensions::Agentic::Integration::Qualia::Helpers::Constants::RICHNESS_LABELS, richness
                )
                log.debug { "phenomenal_richness value=#{richness} label=#{label}" }
                { success: true, richness: richness, label: label }
              end

              def qualia_status(engine: nil, **)
                eng = engine || @default_engine
                report = eng.qualia_report
                log.debug { "qualia_status vivid=#{report[:vivid_count]} faint=#{report[:faint_count]}" }
                { success: true, **report }
              end
            end
          end
        end
      end
    end
  end
end
