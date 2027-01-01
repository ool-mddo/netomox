# frozen_string_literal: true

RSpec.describe 'prefix-set match-type/length and origin action of bgp-policy (topology)' do
  let(:type) { 'mddo-topology:bgp-proc-node-attributes' }
  let(:prefixes) do
    [
      { 'prefix' => '10.0.0.0/8', 'match-type' => 'exact', 'length' => {} },
      { 'prefix' => '10.0.0.0/8', 'match-type' => 'upto', 'length' => { 'max' => 24 } },
      { 'prefix' => '10.0.0.0/8', 'match-type' => 'prefix-length-range', 'length' => { 'min' => 16, 'max' => 24 } },
      { 'prefix' => '10.0.0.0/8' }
    ]
  end
  let(:data) do
    {
      'prefix-set' => [{ 'name' => 'ps', 'prefixes' => prefixes }],
      'policy' => [{
        'name' => 'p1',
        'default' => { 'actions' => [{ 'origin' => 'egp' }] },
        'statements' => [{ 'name' => '10', 'actions' => [{ 'origin' => 'igp' }], 'conditions' => [] }]
      }]
    }
  end
  let(:converted) { Netomox::Topology::MddoBgpProcNodeAttribute.new(data, type).to_data }

  it 'keeps match-type and length of prefixes, and does not add them if not exists' do
    expect(converted['prefix-set'][0]['prefixes']).to eq [
      prefixes[0],
      prefixes[1].merge('length' => { 'min' => -1, 'max' => 24 }),
      prefixes[2],
      prefixes[3]
    ]
  end

  it 'judges whether a prefix is empty, even without match-type and length' do
    empty = [{}, { 'match-type' => 'exact' }, { 'prefix' => '10.0.0.0/8' }].map do |prefix|
      Netomox::Topology::MddoBgpPrefix.new(prefix, type).empty?
    end
    expect(empty).to eq [true, false, false]
  end

  it 'reads a policy without default, and a route-filter without length' do
    statement = { 'name' => '10', 'conditions' => [{ 'route-filter' => { 'prefix' => '10.0.0.0/8' } }] }
    attr = Netomox::Topology::MddoBgpProcNodeAttribute.new(
      { 'policy' => [{ 'name' => 'p', 'statements' => [statement] }] }, type
    ).to_data

    expect(attr['policy'][0]['default']).to eq({ 'actions' => [] })
    expect(attr['policy'][0]['statements'][0]['conditions'][0]['route-filter']['length']).to eq({})
  end

  it 'keeps origin actions' do
    expect(converted['policy'][0]['default']['actions']).to eq [{ 'origin' => 'egp' }]
    expect(converted['policy'][0]['statements'][0]['actions']).to eq [{ 'origin' => 'igp' }]
  end
end
