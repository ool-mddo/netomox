# frozen_string_literal: true

RSpec.describe 'bgp-policy action with numeric values', :attr, :mddo, :node do
  def action_data(klass, key, value)
    klass.new({ key => value }, 'actions').to_data[key]
  end

  {
    Netomox::Topology::MddoBgpPolicyActionMetric => 'metric',
    Netomox::Topology::MddoBgpPolicyActionLocalPreference => 'local-preference'
  }.each do |klass, key|
    it "converts only digit strings of #{key} into integer" do
      values = ['100', 100, '0', '+10', '-10', 'igp-cost', 'add 10']
      expected = [100, 100, 0, '+10', '-10', 'igp-cost', 'add 10']

      expect(values.map { |value| action_data(klass, key, value) }).to eq expected
    end
  end

  it 'converts only digit strings of as-path-prepend asn into integer' do
    data = { 'as-path-prepend' => [{ 'asn' => '65000', 'repeat' => '2' }, { 'asn' => 'own-as' }] }
    action = Netomox::Topology::MddoBgpPolicyActionAsPathPrepend.new(data, 'actions')

    expect(action.as_path_prepend.map(&:to_data)).to eq [{ 'asn' => 65_000, 'repeat' => 2 },
                                                         { 'asn' => 'own-as', 'repeat' => 1 }]
  end
end
