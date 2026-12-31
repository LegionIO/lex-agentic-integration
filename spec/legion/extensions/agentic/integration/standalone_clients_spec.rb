# frozen_string_literal: true

require 'open3'
require 'spec_helper'

RSpec.describe 'standalone client entry points' do
  root = File.expand_path('../../../../..', __dir__).freeze

  cases = {
    context:               <<~RUBY,
      require 'legion/extensions/agentic/integration/context'
      result = Legion::Extensions::Agentic::Integration::Context::Client.new.current_context
      abort 'unexpected context result' unless result == { success: true, frame: nil }
    RUBY
    distributed_cognition: <<~RUBY,
      require 'legion/extensions/agentic/integration/distributed_cognition'
      result = Legion::Extensions::Agentic::Integration::DistributedCognition::Client.new.register_cognitive_participant(
        name: 'standalone', participant_type: :invalid, domain: :test
      )
      abort 'unexpected participant result' unless result[:success] == false && result[:error] == :invalid_participant_type
    RUBY
    mosaic:                <<~RUBY,
      require 'legion/extensions/agentic/integration/mosaic'
      result = Legion::Extensions::Agentic::Integration::Mosaic::Client.new.place_tessera(
        tessera_id: 'missingid', mosaic_id: 'missingid'
      )
      abort 'unexpected mosaic result' unless result[:success] == false
    RUBY
    mycelium:              <<~RUBY,
      require 'legion/extensions/agentic/integration/mycelium'
      result = Legion::Extensions::Agentic::Integration::Mycelium::Client.new.transfer_nutrients(hypha_id: 'missingid')
      abort 'unexpected mycelium result' unless result[:success] == false
    RUBY
    tapestry:              <<~RUBY,
      require 'legion/extensions/agentic/integration/tapestry'
      result = Legion::Extensions::Agentic::Integration::Tapestry::Client.new.weave(
        thread_id: 'missingid', tapestry_id: 'missingid'
      )
      abort 'unexpected tapestry result' unless result[:success] == false
    RUBY
    boundary:              <<~RUBY,
      require 'legion/extensions/agentic/integration/boundary'
      result = Legion::Extensions::Agentic::Integration::Boundary::Client.new.overall_integrity
      abort 'unexpected boundary result' unless result[:success] == true
    RUBY
    qualia:                <<~RUBY,
      require 'legion/extensions/agentic/integration/qualia'
      result = Legion::Extensions::Agentic::Integration::Qualia::Client.new.fade_all
      abort 'unexpected qualia result' unless result[:success] == true && result[:remaining] == 0
    RUBY
    tessellation:          <<~RUBY
      require 'legion/extensions/agentic/integration/tessellation'
      result = Legion::Extensions::Agentic::Integration::Tessellation::Client.new.list_gaps
      abort 'unexpected tessellation result' unless result[:success] == true && result[:count] == 0
    RUBY
  }.freeze

  cases.each do |name, script|
    it "loads #{name} without the Legion host" do
      stdout, stderr, status = Open3.capture3(Gem.ruby, '-rbundler/setup', '-Ilib', '-e', "#{script}\nputs 'OK'", chdir: root)
      expect(status).to be_success, stderr
      expect(stdout).to include('OK')
    end
  end
end
