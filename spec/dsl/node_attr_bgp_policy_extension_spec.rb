# frozen_string_literal: true

RSpec.describe 'prefix-set match-type/length and origin action of bgp-policy (dsl)' do
  let(:attribute) do
    Netomox::DSL::MddoBgpProcNodeAttribute.new(
      prefix_sets: [{ name: 'ps', prefixes: [
        { prefix: '10.0.0.0/8', match_type: 'upto', length: { min: -1, max: 24 } },
        { prefix: '10.0.0.0/8', match_type: 'exact', length: {} },
        { prefix: '10.0.0.0/8' }
      ] }],
      policies: [{ name: 'p1', default: { actions: [{ origin: 'egp' }] },
                   statements: [{ name: '10', actions: [{ origin: 'igp' }] }] }]
    ).topo_data
  end

  it 'outputs match-type and length of prefixes only if they exist' do
    expect(attribute['prefix-set'][0]['prefixes']).to eq [
      { 'prefix' => '10.0.0.0/8', 'match-type' => 'upto', 'length' => { 'min' => -1, 'max' => 24 } },
      { 'prefix' => '10.0.0.0/8', 'match-type' => 'exact', 'length' => {} },
      { 'prefix' => '10.0.0.0/8' }
    ]
  end

  it 'outputs origin actions' do
    expect(attribute['policy'][0]['default']['actions']).to eq [{ 'origin' => 'egp' }]
    expect(attribute['policy'][0]['statements'][0]['actions']).to eq [{ 'origin' => 'igp' }]
  end

  # the route of namespace conversion: topology data -> Topology classes -> DSL arguments -> topology data
  context 'when converted from topology data' do
    let(:data) do
      {
        'prefix-set' => [{ 'name' => 'ps', 'prefixes' => [
          { 'prefix' => '10.0.0.0/8', 'match-type' => 'prefix-length-range', 'length' => { 'min' => 16, 'max' => 24 } },
          { 'prefix' => '10.0.0.0/8', 'match-type' => 'exact', 'length' => {} },
          { 'prefix' => '10.0.0.0/8' }
        ] }],
        'policy' => [{ 'name' => 'p1', 'default' => { 'actions' => [{ 'origin' => 'egp' }] },
                       'statements' => [{ 'name' => '10', 'actions' => [{ 'origin' => 'igp' }], 'conditions' => [] }] }]
      }
    end

    it 'keeps match-type, length and origin' do
      type = 'mddo-topology:bgp-proc-node-attributes'
      topology_data = Netomox::Topology::MddoBgpProcNodeAttribute.new(data, type).to_data
      args = Netomox.convert_attr_topo2dsl(topology_data)
      dsl_data = Netomox::DSL::MddoBgpProcNodeAttribute.new(**args).topo_data

      expect(dsl_data['prefix-set']).to eq data['prefix-set']
      expect(dsl_data['policy']).to eq data['policy']
    end
  end
end
