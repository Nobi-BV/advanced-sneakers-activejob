# frozen_string_literal: true

describe AdvancedSneakersActiveJob, '.shutdown' do
  # #publisher and #delayed_publisher memoize into module ivars. Seeding those
  # directly keeps these examples off a broker.
  def set_publishers(publisher: nil, delayed_publisher: nil)
    described_class.instance_variable_set(:@publisher, publisher)
    described_class.instance_variable_set(:@delayed_publisher, delayed_publisher)
  end

  def publishers
    [described_class.instance_variable_get(:@publisher),
     described_class.instance_variable_get(:@delayed_publisher)]
  end

  after { set_publishers }

  it 'closes both publishers and drops the memos' do
    publisher = instance_double(AdvancedSneakersActiveJob::Publisher, close: nil)
    delayed_publisher = instance_double(AdvancedSneakersActiveJob::DelayedPublisher, close: nil)
    set_publishers(publisher: publisher, delayed_publisher: delayed_publisher)

    described_class.shutdown

    expect(publisher).to have_received(:close)
    expect(delayed_publisher).to have_received(:close)
    expect(publishers).to eq([nil, nil])
  end

  it 'does nothing when no publisher was ever built' do
    set_publishers

    expect { described_class.shutdown }.not_to raise_error
  end

  it 'swallows a failing close and still drops the memo' do
    publisher = instance_double(AdvancedSneakersActiveJob::Publisher)
    allow(publisher).to receive(:close).and_raise(StandardError, 'connection already gone')
    set_publishers(publisher: publisher)

    expect { described_class.shutdown }.not_to raise_error
    expect(publishers).to eq([nil, nil])
  end
end
