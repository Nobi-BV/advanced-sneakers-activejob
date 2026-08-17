# frozen_string_literal: true

describe AdvancedSneakersActiveJob::Configuration, '.leveled_delivery_possible?' do
  subject { AdvancedSneakersActiveJob.config.leveled_delivery_possible? }

  it 'is false by default, since delayed_delivery defaults to :legacy' do
    expect(subject).to be(false)
  end

  context 'when delayed_delivery is :legacy', with_config: { delayed_delivery: :legacy } do
    it { is_expected.to be(false) }
  end

  context 'when delayed_delivery is "legacy"', with_config: { delayed_delivery: 'legacy' } do
    it { is_expected.to be(false) }
  end

  context 'when delayed_delivery is :leveled', with_config: { delayed_delivery: :leveled } do
    it { is_expected.to be(true) }
  end

  context 'when delayed_delivery is an unknown value', with_config: { delayed_delivery: :nonsense } do
    # The adapter warns and falls back to :legacy per publish, but an unknown
    # value is not evidence the leveled topology is unused; stay on the safe side.
    it { is_expected.to be(true) }
  end

  context 'when delayed_delivery is a callable returning :legacy', with_config: { delayed_delivery: -> { :legacy } } do
    it 'is true, because the callable may return :leveled on a later publish' do
      expect(subject).to be(true)
    end
  end
end
