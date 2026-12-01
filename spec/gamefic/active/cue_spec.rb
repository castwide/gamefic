# frozen_string_literal: true

RSpec.describe Gamefic::Active::Cue do
  it 'cues a named scene' do
    klass = Class.new(Gamefic::Narrative) do
      pause(:pause_scene) {}
    end
    plot = klass.new
    player = plot.introduce
    cue = Gamefic::Active::Cue.new(player, :pause_scene, plot)
    cue.start
    expect(cue.scene.name).to eq('pause_scene')
  end

  it 'cues a scene class' do
    scene_class = Class.new(Gamefic::Scene::Base) do
      rename 'my_scene'
    end
    player = Gamefic::Actor.new
    cue = Gamefic::Active::Cue.new(player, scene_class, nil)
    expect(cue.scene.name).to eq('my_scene')
  end

  describe '#prepare' do
    it 'clears active messages' do
      plot = Gamefic::Plot.new
      player = plot.introduce
      player.tell 'message'
      cue = Gamefic::Active::Cue.new(player, plot.default_scene, plot)
      cue.start
      cue.prepare
      expect(player.messages).to be_empty
      expect(cue.props.output.messages).to include('message')
    end
  end

  describe '#output' do
    it 'freezes the output' do
      plot = Gamefic::Plot.new
      player = plot.introduce
      cue = Gamefic::Active::Cue.new(player, plot.default_scene, plot)
      cue.start
      cue.prepare
      output = cue.output
      expect(output).to be_frozen
    end

    it 'does not freeze the player queue' do
      plot = Gamefic::Plot.new
      player = plot.introduce
      cue = Gamefic::Active::Cue.new(player, plot.default_scene, plot)
      cue.start
      cue.prepare
      cue.output
      expect(player.queue).not_to be_frozen
    end

    context 'with MultipleChoice' do
      it 'does not freeze props options' do
        plot = Gamefic::Plot.new
        player = plot.introduce
        klass = Class.new(Gamefic::Scene::MultipleChoice) do
          on_start do |_actor, props|
            props.options.push '1, 2'
          end
        end
        cue = Gamefic::Active::Cue.new(player, klass, plot)
        cue.start
        cue.output
        expect(cue.props.options).not_to be_frozen
      end
    end
  end

  it 'handles cues from start blocks' do
    klass = Class.new(Gamefic::Plot) do
      introduction { |actor| actor.cue :interim }

      pause :interim do |actor|
        actor.tell "hmm"
        actor.cue :ending
      end

      conclusion(:ending) {}
    end

    # The cue in the :interim scene has no effect in the current turn
    plot = klass.new
    player = plot.introduce
    cue1 = player.next_cue
    cue1.start
    player.queue.push 'ok'
    cue1.finish
    expect(cue1.key).to eq(:interim)

    # The next cue gets its key from :interim and updates last input/prompt
    cue2 = player.next_cue
    expect(cue2.key).to eq(:ending)
    cue2.start
    expect(cue2.output.last_prompt).to eq('Press enter to continue...')
    expect(cue2.output.last_input).to eq('ok')
  end
end
