# frozen_string_literal: true

RSpec.describe Legion::Extensions::Agentic::Integration do
  let(:walker) { Legion::Extensions::Agentic::Integration::Labyrinth::Actor::ThreadWalker.allocate }
  let(:decay) { Legion::Extensions::Agentic::Integration::PhenomenalBinding::Actor::Decay.allocate }
  let(:labyrinth) { Object.new.extend(walker.runner_class) }
  let(:binding_host) { Object.new.extend(decay.runner_class) }

  it 'reads both intervals from the owning extension when the timer starts' do
    override = { labyrinth: { thread_walker_interval_seconds: 61.5 }, phenomenal_binding: { decay_interval_seconds: 31 } }
    Legion::Settings.with_overlay(extensions: { agentic: { integration: override, memory: { labyrinth: { thread_walker_interval_seconds: 1 } } } }) do
      expect(walker.time).to eq(61.5)
      expect(decay.time).to eq(31)
    end
    expect(walker.time).to eq(61.5)
    expect(decay.time).to eq(31)
    expect(walker.class.allocate.time).to eq(600)
    expect(decay.class.allocate.time).to eq(120)
  end

  it 'rejects unusable timer intervals instead of starting a tight loop' do
    override = { labyrinth: { thread_walker_interval_seconds: 0 }, phenomenal_binding: { decay_interval_seconds: -1 } }
    Legion::Settings.with_overlay(extensions: { agentic: { integration: override } }) do
      expect { walker.time }.to raise_error(ArgumentError, /thread_walker_interval_seconds/)
      expect { decay.time }.to raise_error(ArgumentError, /decay_interval_seconds/)
    end
  end

  it 'applies labyrinth capacities and one-way connections while preserving explicit choices' do
    limits = { max_labyrinths: 1, max_nodes: 2, bidirectional: false }
    Legion::Settings.with_overlay(extensions: { agentic: { integration: { labyrinth: limits } } }) do
      maze = labyrinth.create_labyrinth(name: 'Test')[:labyrinth_id]
      expect(labyrinth.create_labyrinth(name: 'Full')).to include(success: false, error: 'max labyrinths (1) reached')
      labyrinth.add_node(labyrinth_id: maze, node_id: 'a', node_type: :entrance)
      labyrinth.add_node(labyrinth_id: maze, node_id: 'b', node_type: :corridor)
      expect(labyrinth.add_node(labyrinth_id: maze, node_type: :exit)).to include(success: false, error: 'max nodes (2) reached')
      expect(labyrinth.connect_nodes(labyrinth_id: maze, from_id: 'a', to_id: 'b')[:bidirectional]).to be(false)
      expect(labyrinth.public_send(walker.runner_function)).to include(node_id: 'b')
      expect(labyrinth.move(labyrinth_id: maze, node_id: 'a')[:success]).to be(false)
      labyrinth.connect_nodes(labyrinth_id: maze, from_id: 'a', to_id: 'b', bidirectional: true)
      expect(labyrinth.move(labyrinth_id: maze, node_id: 'a')[:success]).to be(true)
    end
    expect(labyrinth.create_labyrinth(name: 'More room')[:success]).to be(true)
  end

  it 'keeps existing paths when the configured capacity drops to zero' do
    maze = labyrinth.create_labyrinth(name: 'Kept')[:labyrinth_id]
    labyrinth.add_node(labyrinth_id: maze, node_type: :entrance)
    limits = { max_labyrinths: 0, max_nodes: 0 }
    Legion::Settings.with_overlay(extensions: { agentic: { integration: { labyrinth: limits } } }) do
      expect(labyrinth.create_labyrinth(name: 'Disabled')).to include(success: false, error: 'max labyrinths (0) reached')
      expect(labyrinth.add_node(labyrinth_id: maze, node_type: :exit)).to include(success: false, error: 'max nodes (0) reached')
      expect(labyrinth.labyrinth_report(labyrinth_id: maze)).to include(name: 'Kept', node_count: 1)
    end
  end

  it 'uses the current danger defaults and warning threshold without replacing zero' do
    limits = { default_danger_level: 0.7, minotaur_danger_level: 0, danger_threshold: 0.8 }
    maze = labyrinth.create_labyrinth(name: 'Test')[:labyrinth_id]
    Legion::Settings.with_overlay(extensions: { agentic: { integration: { labyrinth: limits } } }) do
      labyrinth.add_node(labyrinth_id: maze, node_id: 'a', node_type: :entrance)
      labyrinth.add_node(labyrinth_id: maze, node_id: 'b', node_type: :minotaur_lair)
      labyrinth.add_node(labyrinth_id: maze, node_id: 'c', node_type: :corridor, danger_level: 0)
      labyrinth.connect_nodes(labyrinth_id: maze, from_id: 'a', to_id: 'b')
      labyrinth.connect_nodes(labyrinth_id: maze, from_id: 'a', to_id: 'c')
      expect(labyrinth.check_minotaur(labyrinth_id: maze)).to eq(encountered: false)
      expect(labyrinth.move(labyrinth_id: maze, node_id: 'b')).to include(danger_level: 0, minotaur: include(encountered: true))
      expect(labyrinth.move(labyrinth_id: maze, node_id: 'a')[:danger_level]).to eq(0.7)
      expect(labyrinth.move(labyrinth_id: maze, node_id: 'c')[:danger_level]).to eq(0)
      labyrinth.backtrack(labyrinth_id: maze)
    end
    expect(labyrinth.check_minotaur(labyrinth_id: maze)).to include(warning: true, danger_level: 0.7)
  end

  it 'recalculates complexity with partial weights and preserves unconfigured weights' do
    maze = labyrinth.create_labyrinth(name: 'Test')[:labyrinth_id]
    labyrinth.add_node(labyrinth_id: maze, node_type: :minotaur_lair)
    expect(labyrinth.labyrinth_report(labyrinth_id: maze)[:complexity]).to eq(0.8)
    adjustment = { complexity_weights: { dead_end: 0 } }
    Legion::Settings.with_overlay(extensions: { agentic: { integration: { labyrinth: adjustment } } }) do
      expect(labyrinth.labyrinth_report(labyrinth_id: maze)[:complexity]).to eq(0.5)
    end
    expect(labyrinth.labyrinth_report(labyrinth_id: maze)[:complexity]).to eq(0.8)
  end

  it 'applies zero salience and attention on runner, client and direct engine calls' do
    client = Legion::Extensions::Agentic::Integration::PhenomenalBinding::Client.new
    engine = Legion::Extensions::Agentic::Integration::PhenomenalBinding::Helpers::BindingEngine.new
    limits = { default_salience: 0, default_attention_weight: 0 }
    Legion::Settings.with_overlay(extensions: { agentic: { integration: { phenomenal_binding: limits } } }) do
      [binding_host, client].each do |receiver|
        stream = receiver.register_stream(stream_type: :perception, content: 'tone')[:stream]
        expect(stream[:salience]).to eq(0)
        unit = receiver.create_binding(stream_ids: [stream[:id]], binding_type: :perceptual)[:binding]
        expect(unit).to include(coherence: 0, attention_weight: 0)
      end
      streams = [engine.register_stream(stream_type: :perception, content: 'first'),
                 engine.register_stream(stream_type: :perception, content: 'second', salience: 1)]
      expect(engine.create_binding(stream_ids: streams.map(&:id), binding_type: :perceptual).to_h).to include(coherence: 0.5, attention_weight: 0)
    end
    expect(client.register_stream(stream_type: :thought, content: 'again')[:stream][:salience]).to eq(0.5)
  end

  it 'uses current decay, reinforcement and coherence settings for previously registered bindings' do
    stream = binding_host.register_stream(stream_type: :thought, content: 'note', salience: 0.8)
    id = binding_host.create_binding(stream_ids: [stream[:stream][:id]], binding_type: :conceptual)[:binding][:id]
    changes = { binding_decay: 0.2, binding_boost: 0, coherence_threshold: 0.7 }
    Legion::Settings.with_overlay(extensions: { agentic: { integration: { phenomenal_binding: changes } } }) do
      binding_host.public_send(decay.runner_function)
      expect(binding_host.reinforce_binding(binding_id: id)[:coherence]).to be_within(0.001).of(0.6)
      expect(binding_host.unified_experience[:unified_experience]).to be_nil
    end
    expect(binding_host.unified_experience[:unified_experience]).to include(id: id)
    Legion::Settings.with_overlay(extensions: { agentic: { integration: { phenomenal_binding: { binding_decay: 0, binding_boost: 0.15 } } } }) do
      binding_host.public_send(decay.runner_function)
      expect(binding_host.reinforce_binding(binding_id: id)[:coherence]).to be_within(0.001).of(0.75)
    end
  end

  it 'applies reduced stream and binding retention to the next insertion' do
    engine = Legion::Extensions::Agentic::Integration::PhenomenalBinding::Helpers::BindingEngine.new
    3.times do |index|
      engine.register_stream(stream_type: :memory, content: index.to_s)
      engine.create_binding(stream_ids: [], binding_type: :temporal)
    end
    retention = { max_streams: 1, max_bindings: 1 }
    Legion::Settings.with_overlay(extensions: { agentic: { integration: { phenomenal_binding: retention } } }) do
      latest = engine.register_stream(stream_type: :memory, content: 'latest')
      binding = engine.create_binding(stream_ids: [], binding_type: :temporal)
      expect(engine.unbound_streams).to eq([latest])
      expect(engine.binding_by_type(binding_type: :temporal)).to eq([binding])
    end
  end

  it 'rejects invalid capacities and negative decay before evicting or changing a binding' do
    stream = binding_host.register_stream(stream_type: :thought, content: 'note', salience: 0.8)
    binding_host.create_binding(stream_ids: [stream[:stream][:id]], binding_type: :conceptual)
    invalid = { max_streams: 0, max_bindings: false, binding_decay: -1 }
    Legion::Settings.with_overlay(extensions: { agentic: { integration: { phenomenal_binding: invalid } } }) do
      expect { binding_host.register_stream(stream_type: :memory, content: 'new') }.to raise_error(ArgumentError, /max_streams/)
      expect { binding_host.create_binding(stream_ids: [], binding_type: :temporal) }.to raise_error(ArgumentError, /max_bindings/)
      expect { binding_host.public_send(decay.runner_function) }.to raise_error(ArgumentError, /binding_decay/)
    end
    expect(binding_host.engine_stats).to include(stream_count: 1, binding_count: 1)
    expect(binding_host.unified_experience[:unified_experience]).to include(coherence: 0.8)
  end

  it 'keeps simultaneous defaults independent across jobs' do
    jobs = [0, 0.8].map do |value|
      Thread.new do
        overrides = { labyrinth: { default_danger_level: value }, phenomenal_binding: { default_salience: value } }
        Legion::Settings.with_overlay(extensions: { agentic: { integration: overrides } }) do
          Thread.pass
          node = Legion::Extensions::Agentic::Integration::Labyrinth::Helpers::Node.new(node_id: 'a', node_type: :corridor)
          stream = Legion::Extensions::Agentic::Integration::PhenomenalBinding::Helpers::Stream.new(stream_type: :thought, content: 'idea')
          [node.danger_level, stream.salience]
        end
      end
    end
    expect(jobs.map(&:value)).to eq([[0, 0], [0.8, 0.8]])
  end

  it 'applies fresh settings to a stream created before the override' do
    stream = Legion::Extensions::Agentic::Integration::PhenomenalBinding::Helpers::Stream.new(stream_type: :thought, content: 'idea')
    allow(stream).to receive(:created_at).and_return(Time.now.utc - 15)
    changes = { default_salience: 0.7, freshness_window_seconds: 10 }
    Legion::Settings.with_overlay(extensions: { agentic: { integration: { phenomenal_binding: changes } } }) do
      expect(stream.salient?).to be(false)
      expect(stream.fresh?).to be(false)
      expect(stream.fresh?(window: 20)).to be(true)
    end
    expect(stream.salient?).to be(true)
    expect(stream.fresh?).to be(true)
  end
end
