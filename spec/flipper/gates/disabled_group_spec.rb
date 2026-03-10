RSpec.describe Flipper::Gates::DisabledGroup do
  let(:feature_name) { :search }

  subject do
    described_class.new
  end

  def context_with_groups(disabled_groups_set, actors = nil)
    actors ||= [Flipper::Types::Actor.new(Flipper::Actor.new('User;1'))]
    Flipper::FeatureCheckContext.new(
      feature_name: feature_name,
      values: Flipper::GateValues.new(disabled_groups: disabled_groups_set),
      actors: actors
    )
  end

  describe '#name' do
    it 'returns :disabled_group' do
      expect(subject.name).to eq(:disabled_group)
    end
  end

  describe '#key' do
    it 'returns :disabled_groups' do
      expect(subject.key).to eq(:disabled_groups)
    end
  end

  describe '#data_type' do
    it 'returns :set' do
      expect(subject.data_type).to eq(:set)
    end
  end

  describe '#enabled?' do
    it 'returns true for non-empty set' do
      expect(subject.enabled?(Set.new(['admins']))).to be(true)
    end

    it 'returns false for empty set' do
      expect(subject.enabled?(Set.new)).to be(false)
    end
  end

  describe '#blocks?' do
    before do
      Flipper.register(:admins) { |actor| actor.admin? }
      Flipper.register(:staff) { |actor| actor.staff? }
    end

    it 'returns true when actor matches disabled group' do
      admin_actor = double(:admin, flipper_id: 'User;1', admin?: true)
      actor = Flipper::Types::Actor.new(admin_actor)
      context = context_with_groups(Set.new(['admins']), [actor])
      expect(subject.blocks?(context)).to be(true)
    end

    it 'returns false when actor does not match disabled group' do
      regular_actor = double(:regular, flipper_id: 'User;1', admin?: false)
      actor = Flipper::Types::Actor.new(regular_actor)
      context = context_with_groups(Set.new(['admins']), [actor])
      expect(subject.blocks?(context)).to be(false)
    end

    it 'returns false when disabled groups set is empty' do
      admin_actor = double(:admin, flipper_id: 'User;1', admin?: true)
      actor = Flipper::Types::Actor.new(admin_actor)
      context = context_with_groups(Set.new, [actor])
      expect(subject.blocks?(context)).to be(false)
    end

    it 'returns false when no actors provided' do
      context = context_with_groups(Set.new(['admins']), [])
      expect(subject.blocks?(context)).to be(false)
    end

    it 'returns false when actors is nil' do
      context = Flipper::FeatureCheckContext.new(
        feature_name: feature_name,
        values: Flipper::GateValues.new(disabled_groups: Set.new(['admins'])),
        actors: nil
      )
      expect(subject.blocks?(context)).to be(false)
    end

    it 'returns true when any actor matches any disabled group' do
      admin_actor = double(:admin, flipper_id: 'User;1', admin?: true, staff?: false)
      staff_actor = double(:staff, flipper_id: 'User;2', admin?: false, staff?: true)
      actors = [admin_actor, staff_actor].map { |a| Flipper::Types::Actor.new(a) }
      context = context_with_groups(Set.new(['staff']), actors)
      expect(subject.blocks?(context)).to be(true)
    end

    it 'handles multiple disabled groups' do
      admin_staff_actor = double(:admin_staff, flipper_id: 'User;1', admin?: true, staff?: true)
      actor = Flipper::Types::Actor.new(admin_staff_actor)
      context = context_with_groups(Set.new(['admins', 'staff']), [actor])
      expect(subject.blocks?(context)).to be(true)
    end

    context 'with unregistered group' do
      it 'ignores unregistered groups' do
        admin_actor = double(:admin, flipper_id: 'User;1', admin?: true)
        actor = Flipper::Types::Actor.new(admin_actor)
        context = context_with_groups(Set.new(['unregistered_group']), [actor])
        expect(subject.blocks?(context)).to be(false)
      end
    end

    context 'actor that does not respond to group method' do
      before do
        Flipper.register(:stinkers, &:stinker?)
      end

      it 'raises error' do
        actor = Flipper::Types::Actor.new(Flipper::Actor.new('User;1'))
        context = context_with_groups(Set.new(['stinkers']), [actor])
        expect do
          subject.blocks?(context)
        end.to raise_error(NoMethodError)
      end
    end
  end

  describe '#wrap' do
    it 'returns group instance for symbol' do
      group = Flipper.register(:admins) {}
      expect(subject.wrap(:admins)).to eq(group)
    end

    it 'returns group instance for group instance' do
      group = Flipper.register(:admins) {}
      expect(subject.wrap(group)).to eq(group)
    end
  end

  describe '#protects?' do
    it 'returns true for group' do
      group = Flipper.register(:admins) {}
      expect(subject.protects?(group)).to be(true)
    end

    it 'returns true for symbol' do
      expect(subject.protects?(:admins)).to be(true)
    end

    it 'returns false for other types' do
      expect(subject.protects?('string')).to be(false)
      expect(subject.protects?(123)).to be(false)
    end
  end
end