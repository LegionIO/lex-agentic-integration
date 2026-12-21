# frozen_string_literal: true

require 'legion/extensions/agentic/integration/version'
require 'legion/extensions/agentic/integration/settings'
require 'legion/extensions/agentic/integration/helpers/answer_context'
require 'legion/extensions/agentic/integration/integration'
require 'legion/extensions/agentic/integration/synthesis'
require 'legion/extensions/agentic/integration/tapestry'
require 'legion/extensions/agentic/integration/mosaic'
require 'legion/extensions/agentic/integration/tessellation'
require 'legion/extensions/agentic/integration/mycelium'
require 'legion/extensions/agentic/integration/zeitgeist'
require 'legion/extensions/agentic/integration/map'
require 'legion/extensions/agentic/integration/labyrinth'
require 'legion/extensions/agentic/integration/global_workspace'
require 'legion/extensions/agentic/integration/phenomenal_binding'
require 'legion/extensions/agentic/integration/gestalt'
require 'legion/extensions/agentic/integration/distributed_cognition'
require 'legion/extensions/agentic/integration/qualia'
require 'legion/extensions/agentic/integration/context'
require 'legion/extensions/agentic/integration/situation_model'
require 'legion/extensions/agentic/integration/boundary'

module Legion
  module Extensions
    module Agentic
      module Integration
        extend Legion::Extensions::Core if Legion::Extensions.const_defined? :Core, false

        def self.transport_required?(**) = false
        def self.skills_required?(**) = false
        def self.remote_invocable?(**) = false
        def self.mcp_tools?(**) = false
        def self.mcp_tools_deferred?(**) = false
        def self.sticky_tools?(**) = false
      end
    end
  end
end
