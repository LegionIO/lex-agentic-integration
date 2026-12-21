# frozen_string_literal: true

require 'securerandom'
require 'legion/extensions/agentic/integration/settings'

module Legion
  module Extensions
    module Agentic
      module Integration
        module PhenomenalBinding
          module Helpers
            class Stream
              attr_reader :id, :stream_type, :content, :salience, :timestamp, :domain, :created_at

              def initialize(stream_type:, content:, salience: Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:default_salience],
                             domain: nil, timestamp: nil, **)
                raise ArgumentError, 'salience must be numeric' unless salience.is_a?(Numeric) && salience.real? && salience.finite?

                @id          = ::SecureRandom.uuid
                @stream_type = stream_type
                @content     = content
                @salience    = salience.clamp(0.0, 1.0).to_f
                @domain      = domain
                @timestamp   = timestamp || Time.now.utc
                @created_at  = Time.now.utc
              end

              def salient?
                @salience >= Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:default_salience]
              end

              def fresh?(window: Legion::Extensions::Agentic::Integration.settings[:phenomenal_binding][:freshness_window_seconds], **)
                unless window.is_a?(Numeric) && window.real? && window.finite? && window >= 0
                  raise ArgumentError, 'freshness_window_seconds must be nonnegative'
                end

                (Time.now.utc - created_at) <= window
              end

              def to_h
                {
                  id:          @id,
                  stream_type: @stream_type,
                  content:     @content,
                  salience:    @salience.round(10),
                  domain:      @domain,
                  timestamp:   @timestamp,
                  created_at:  @created_at
                }
              end
            end
          end
        end
      end
    end
  end
end
