# frozen_string_literal: true

require 'spec_helper'
require 'legion/extensions/agentic/integration/global_workspace/actors/competition'
require 'legion/extensions/agentic/integration/map/actors/decay'

RSpec.describe Legion::Extensions::Agentic::Integration, 'local actor schedules' do
  intervals = [17, 1.5].freeze

  [
    [:global_workspace, :competition_interval_seconds, 2, 'update_global_workspace',
     Legion::Extensions::Agentic::Integration::GlobalWorkspace::Actor::Competition,
     Legion::Extensions::Agentic::Integration::GlobalWorkspace::Runners::GlobalWorkspace],
    [:integration, :decay_interval_seconds, 120, 'decay',
     Legion::Extensions::Agentic::Integration::Integration::Actor::Decay,
     Legion::Extensions::Agentic::Integration::Integration::Runners::CognitiveIntegration],
    [:map, :decay_interval_seconds, 60, 'update_cognitive_map',
     Legion::Extensions::Agentic::Integration::Map::Actor::Decay,
     Legion::Extensions::Agentic::Integration::Map::Runners::CognitiveMap],
    [:labyrinth, :thread_walker_interval_seconds, 600, 'walk_thread',
     Legion::Extensions::Agentic::Integration::Labyrinth::Actor::ThreadWalker,
     Legion::Extensions::Agentic::Integration::Labyrinth::Runners::CognitiveLabyrinth],
    [:phenomenal_binding, :decay_interval_seconds, 120, 'decay_all',
     Legion::Extensions::Agentic::Integration::PhenomenalBinding::Actor::Decay,
     Legion::Extensions::Agentic::Integration::PhenomenalBinding::Runners::PhenomenalBinding],
    [:synthesis, :decay_interval_seconds, 300, 'decay_streams',
     Legion::Extensions::Agentic::Integration::Synthesis::Actor::Decay,
     Legion::Extensions::Agentic::Integration::Synthesis::Runners::CognitiveSynthesis]
  ].each do |component, key, seconds, function, actor_class, runner|
    context "#{component}.#{key}" do
      subject(:actor) { actor_class.allocate }

      it 'preserves the local target and manual-dispatch policy' do
        expect(actor.runner_class).to eq(runner)
        expect(actor.runner_function).to eq(function)
        expect(actor.run_now?).to be(false)
        expect(actor.use_runner?).to be(false)
        expect(actor.generate_task?).to be(false)
        expect(actor.check_subtask?).to be(false)
      end

      it 'captures only its component interval, including fractional seconds' do
        expect(actor.time).to eq(seconds)
        intervals.each do |override|
          Legion::Settings.with_overlay(extensions: { agentic: { integration: { component => { key => override } } } }) do
            expect(actor_class.allocate.time).to eq(override)
          end
        end
        expect(actor.time).to eq(seconds)
      end

      it 'keeps dispatching after a settings reload or invalid override' do
        expect(actor.time).to eq(seconds)
        changed = { component => { key => 17 } }
        invalid = { component => { key => 0 } }

        Legion::Settings.with_overlay(extensions: { agentic: { integration: changed } }) do
          expect(actor.time).to eq(seconds)
          expect(actor.runner_function).to eq(function)
        end

        Legion::Settings.with_overlay(extensions: { agentic: { integration: invalid } }) do
          expect(actor.time).to eq(seconds)
          expect(actor.runner_function).to eq(function)
        end
      end

      it 'rejects invalid intervals before starting the timer' do
        [0, -1, '30', nil, false, Float::NAN, Float::INFINITY, Complex(1, 2)].each do |invalid|
          Legion::Settings.with_overlay(extensions: { agentic: { integration: { component => { key => invalid } } } }) do
            expect { actor_class.allocate.time }.to raise_error(ArgumentError, /#{component}\.#{key}/)
          end
        end
      end
    end
  end
end
