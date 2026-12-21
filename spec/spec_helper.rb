# frozen_string_literal: true

require 'bundler/setup'
require 'legion/logging'
require 'legion/settings'
require 'legion/cache/helper'
require 'legion/crypt/helper'
require 'legion/data/helper'
require 'legion/json/helper'
require 'legion/transport/helper'

module Legion
  module Extensions
    module Definitions
      def definition(name, **metadata)
        @definitions ||= {}
        @definitions[name] = metadata
      end

      def definition_for(name)
        @definitions.fetch(name)
      end
    end

    module Helpers
      module Lex
        include Legion::Logging::Helper
        include Legion::Settings::Helper
        include Legion::Cache::Helper
        include Legion::Crypt::Helper
        include Legion::Data::Helper
        include Legion::JSON::Helper
        include Legion::Transport::Helper
      end
    end

    module Actors
      class Every
        include Legion::Extensions::Helpers::Lex

        def self.time(seconds)
          define_method(:time) { seconds }
        end

        def self.use_runner(enabled)
          define_method(:use_runner?) { enabled }
        end

        def self.check_subtask(enabled)
          define_method(:check_subtask?) { enabled }
        end
      end

      class Once
        include Legion::Extensions::Helpers::Lex
      end
    end
  end
end

$LOADED_FEATURES << 'legion/extensions/actors/every'

require 'legion/extensions/agentic/integration'

RSpec.configure do |config|
  config.example_status_persistence_file_path = '.rspec_status'
  config.disable_monkey_patching!
  config.expect_with(:rspec) { |c| c.syntax = :expect }
end
