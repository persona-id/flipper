RSpec.describe Flipper::Gates::DisabledActor do
  let(:feature_name) { :search }

  subject do
    described_class.new
  end

  def context_with_actors(disabled_actors_set, actors = nil)
    actors ||= [Flipper::Types::Actor.new(Flipper::Actor.new('User;1'))]
    Flipper::FeatureCheckContext.new(
      feature_name: feature_name,
      values: Flipper::GateValues.new(disabled_actors: disabled_actors_set),
      actors: actors
    )
  end

  describe '#name' do
    it 'returns :disabled_actor' do
      expect(subject.name).to eq(:disabled_actor)
    end
  end

  describe '#key' do
    it 'returns :disabled_actors' do
      expect(subject.key).to eq(:disabled_actors)
    end
  end

  describe '#data_type' do
    it 'returns :set' do
      expect(subject.data_type).to eq(:set)
    end
  end

  describe '#enabled?' do
    it 'returns true for non-empty set' do
      expect(subject.enabled?(Set.new(['User;1']))).to be(true)
    end

    it 'returns false for empty set' do
      expect(subject.enabled?(Set.new)).to be(false)
    end
  end

  describe '#blocks?' do
    it 'returns true when actor is in disabled set' do
      actor = Flipper::Types::Actor.new(Flipper::Actor.new('User;1'))
      context = context_with_actors(Set.new(['User;1']), [actor])
      expect(subject.blocks?(context)).to be(true)
    end

    it 'returns false when actor is not in disabled set' do
      actor = Flipper::Types::Actor.new(Flipper::Actor.new('User;1'))
      context = context_with_actors(Set.new(['User;2']), [actor])
      expect(subject.blocks?(context)).to be(false)
    end

    it 'returns false when disabled set is empty' do
      actor = Flipper::Types::Actor.new(Flipper::Actor.new('User;1'))
      context = context_with_actors(Set.new, [actor])
      expect(subject.blocks?(context)).to be(false)
    end

    it 'returns false when no actors provided' do
      context = context_with_actors(Set.new(['User;1']), [])
      expect(subject.blocks?(context)).to be(false)
    end

    it 'returns false when actors is nil' do
      context = Flipper::FeatureCheckContext.new(
        feature_name: feature_name,
        values: Flipper::GateValues.new(disabled_actors: Set.new(['User;1'])),
        actors: nil
      )
      expect(subject.blocks?(context)).to be(false)
    end

    it 'returns true when any actor matches' do
      actor1 = Flipper::Types::Actor.new(Flipper::Actor.new('User;1'))
      actor2 = Flipper::Types::Actor.new(Flipper::Actor.new('User;2'))
      context = context_with_actors(Set.new(['User;2']), [actor1, actor2])
      expect(subject.blocks?(context)).to be(true)
    end
  end

  describe '#wrap' do
    it 'returns actor instance for actor' do
      actor = Flipper::Actor.new('User;1')
      wrapped = subject.wrap(actor)
      expect(wrapped).to be_a(Flipper::Types::Actor)
      expect(wrapped.value).to eq('User;1')
    end

    it 'returns actor instance for object with flipper_id' do
      user = double(:user, flipper_id: 'User;1')
      wrapped = subject.wrap(user)
      expect(wrapped).to be_a(Flipper::Types::Actor)
      expect(wrapped.value).to eq('User;1')
    end
  end

  describe '#protects?' do
    it 'returns true for actor' do
      actor = Flipper::Actor.new('User;1')
      expect(subject.protects?(actor)).to be(true)
    end

    it 'returns false for string' do
      expect(subject.protects?('User;1')).to be(false)
    end

    it 'returns true for object with flipper_id' do
      user = double(:user, flipper_id: 'User;1')
      expect(subject.protects?(user)).to be(true)
    end

    it 'returns false for object without flipper_id' do
      obj = double(:obj)
      expect(subject.protects?(obj)).to be(false)
    end
  end
end