RSpec.describe Flipper::UI::Decorators::Feature do
  let(:source)  { {} }
  let(:adapter) { Flipper::Adapters::Memory.new(source) }
  let(:flipper) { build_flipper }
  let(:feature) { flipper[:some_awesome_feature] }

  subject do
    described_class.new(feature)
  end

  describe '#initialize' do
    it 'sets the feature' do
      expect(subject.feature).to be(feature)
    end
  end

  describe '#pretty_name' do
    it 'capitalizes each word separated by underscores' do
      expect(subject.pretty_name).to eq('Some Awesome Feature')
    end
  end

  describe '#<=>' do
    let(:on) do
      flipper.enable(:on_a)
      described_class.new(flipper[:on_a])
    end

    let(:on_b) do
      flipper.enable(:on_b)
      described_class.new(flipper[:on_b])
    end

    let(:conditional) do
      flipper.enable_percentage_of_time :conditional_a, 5
      described_class.new(flipper[:conditional_a])
    end

    let(:off) do
      described_class.new(flipper[:off_a])
    end

    it 'sorts :on before :conditional' do
      expect((on <=> conditional)).to be(-1)
    end

    it 'sorts :on before :off' do
      expect((on <=> off)).to be(-1)
    end

    it 'sorts :conditional before :off' do
      expect((conditional <=> off)).to be(-1)
    end

    it 'sorts on key for identical states' do
      expect((on <=> on_b)).to be(-1)
    end
  end

  describe '#gates_in_words' do
    before do
      Flipper.register(:admins) { |actor| actor.admin? }
      Flipper.register(:staff) { |actor| actor.staff? }
    end

    after do
      Flipper.unregister_groups
    end

    context 'when feature is boolean enabled' do
      before do
        feature.enable
      end

      it 'returns "Fully Enabled"' do
        expect(subject.gates_in_words).to eq('Fully Enabled')
      end
    end

    context 'when feature has enabled gates' do
      before do
        feature.enable_actor(Flipper::Actor.new('User;1'))
        feature.enable_actor(Flipper::Actor.new('User;2'))
        feature.enable_group(:admins)
        feature.enable_percentage_of_actors(25)
        feature.enable_percentage_of_time(50)
      end

      it 'includes enabled actors, groups, and percentages' do
        gates_text = subject.gates_in_words
        expect(gates_text).to include('2 actors')
        expect(gates_text).to include('1 group')
        expect(gates_text).to include('25% of actors')
        expect(gates_text).to include('50% of time')
      end
    end

    context 'when feature has explicitly disabled gates' do
      before do
        feature.explicitly_disable_actor(Flipper::Actor.new('User;1'))
        feature.explicitly_disable_actor(Flipper::Actor.new('User;2'))
        feature.explicitly_disable_group(:admins)
      end

      it 'includes disabled actors and groups' do
        gates_text = subject.gates_in_words
        expect(gates_text).to include('2 disabled actors')
        expect(gates_text).to include('1 disabled group')
      end
    end

    context 'when feature has both enabled and disabled gates' do
      before do
        feature.enable_actor(Flipper::Actor.new('User;1'))
        feature.enable_group(:admins)
        feature.explicitly_disable_actor(Flipper::Actor.new('User;2'))
        feature.explicitly_disable_group(:staff)
        feature.enable_percentage_of_actors(25)
      end

      it 'includes both enabled and disabled information' do
        gates_text = subject.gates_in_words
        expect(gates_text).to include('1 actor')
        expect(gates_text).to include('1 group')
        expect(gates_text).to include('25% of actors')
        expect(gates_text).to include('1 disabled actor')
        expect(gates_text).to include('1 disabled group')
      end
    end

    context 'when feature has single items' do
      before do
        feature.explicitly_disable_actor(Flipper::Actor.new('User;1'))
        feature.explicitly_disable_group(:admins)
      end

      it 'uses singular form' do
        gates_text = subject.gates_in_words
        expect(gates_text).to include('1 disabled actor')
        expect(gates_text).to include('1 disabled group')
        expect(gates_text).not_to include('actors')  # Should be singular
        expect(gates_text).not_to include('groups')  # Should be singular
      end
    end

    context 'when feature has no gates enabled' do
      it 'returns empty sentence' do
        expect(subject.gates_in_words).to eq('')
      end
    end
  end
end
