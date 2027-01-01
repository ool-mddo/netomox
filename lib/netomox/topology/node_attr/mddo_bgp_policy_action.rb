# frozen_string_literal: true

require 'netomox/topology/attr_base'

module Netomox
  module Topology
    # base class of action of bgp-policy
    class MddoBgpPolicyAction < SubAttributeBase
      # "100" -> 100. Keeps non-numeric strings as they are: e.g. "+10" (relative metric), "igp-cost"
      # (String#to_i would silently change them into 10 and 0)
      NUMBER_IF_DIGITS = ->(value) { value.is_a?(String) && !value.match?(/\A\d+\z/) ? value : value.to_i }
    end

    # action: apply
    class MddoBgpPolicyActionApply < MddoBgpPolicyAction
      # @!attribute [rw] apply
      #   @return [String]
      attr_accessor :apply

      # Attribute defs
      ATTR_DEFS = [{ int: :apply, ext: 'apply', default: '' }].freeze

      # @param [Hash] data Attribute data (RFC8345)
      # @param [String] type Attribute type (keyword of data in RFC8345)
      def initialize(data, type)
        super(ATTR_DEFS, data, type)
      end
    end

    # action: target
    class MddoBgpPolicyActionTarget < MddoBgpPolicyAction
      # @!attribute [rw] target
      #   @return [String]
      attr_accessor :target

      # Attribute defs
      ATTR_DEFS = [{ int: :target, ext: 'target', default: '' }].freeze

      # @param [Hash] data Attribute data (RFC8345)
      # @param [String] type Attribute type (keyword of data in RFC8345)
      def initialize(data, type)
        super(ATTR_DEFS, data, type)
      end
    end

    # action: community
    class MddoBgpPolicyActionCommunity < MddoBgpPolicyAction
      # @!attribute [rw] community
      #   @return [MddoBgpPolicyActionCommunity]
      attr_accessor :community

      # Attribute defs
      ATTR_DEFS = [{ int: :community, ext: 'community', default: {} }].freeze

      # @param [Hash] data Attribute data (RFC8345)
      # @param [String] type Attribute type (keyword of data in RFC8345)
      def initialize(data, type)
        super(ATTR_DEFS, data, type)
        @community = convert_community(data)
      end

      private

      # @param [Hash] data Attribute data (RFC8345)
      # @return [MddoBgpPolicyActionCommunityBody] Converted attribute data
      def convert_community(data)
        key = @attr_table.ext_of(:community)
        MddoBgpPolicyActionCommunityBody.new(data[key], key)
      end
    end

    # action next-hop
    class MddoBgpPolicyActionNextHop < MddoBgpPolicyAction
      # @!attribute [rw] next_hop
      #   @return [String]
      attr_accessor :next_hop

      # Attribute defs
      ATTR_DEFS = [{ int: :next_hop, ext: 'next-hop', default: '' }].freeze

      # @param [Hash] data Attribute data (RFC8345)
      # @param [String] type Attribute type (keyword of data in RFC8345)
      def initialize(data, type)
        super(ATTR_DEFS, data, type)
      end
    end

    # action: local-preference
    class MddoBgpPolicyActionLocalPreference < MddoBgpPolicyAction
      # @!attribute [rw] local_preference
      #   @return [Integer, String]
      attr_accessor :local_preference

      # Attribute defs
      ATTR_DEFS = [{ int: :local_preference, ext: 'local-preference', default: -1,
                     convert: MddoBgpPolicyAction::NUMBER_IF_DIGITS }].freeze

      # @param [Hash] data Attribute data (RFC8345)
      # @param [String] type Attribute type (keyword of data in RFC8345)
      def initialize(data, type)
        super(ATTR_DEFS, data, type)
      end
    end

    # action: metric
    class MddoBgpPolicyActionMetric < MddoBgpPolicyAction
      # @!attribute [rw] metric
      #   @return [Integer, String]
      attr_accessor :metric

      # Attribute defs
      ATTR_DEFS = [{ int: :metric, ext: 'metric', default: -1, convert: MddoBgpPolicyAction::NUMBER_IF_DIGITS }].freeze

      # @param [Hash] data Attribute data (RFC8345)
      # @param [String] type Attribute type (keyword of data in RFC8345)
      def initialize(data, type)
        super(ATTR_DEFS, data, type)
      end
    end

    # sub-data of bgp-policy-action
    class MddoBgpPolicyActionOrigin < MddoBgpPolicyAction
      attr_accessor :origin

      ATTR_DEFS = [{ int: :origin, ext: 'origin', default: '' }].freeze

      def initialize(data, type)
        super(ATTR_DEFS, data, type)
      end
    end

    # sub-data of bgp-policy-action, community
    class MddoBgpPolicyActionCommunityBody < SubAttributeBase
      # @!attribute [rw] action
      #   @return [String]
      # @!attribute [rw] name
      #   @return [String]
      attr_accessor :action, :name

      # Attribute defs
      ATTR_DEFS = [
        { int: :action, ext: 'action', default: '' },
        { int: :name, ext: 'name', default: '' }
      ].freeze

      # @param [Hash] data Attribute data (RFC8345)
      # @param [String] type Attribute type (keyword of data in RFC8345)
      def initialize(data, type)
        super(ATTR_DEFS, data, type)
      end
    end

    # action: as-path-prepend
    class MddoBgpPolicyActionAsPathPrepend < MddoBgpPolicyAction
      # @!attribute [rw] as_path_prepend
      #   @return [String]
      attr_accessor :as_path_prepend

      # Attribute defs
      ATTR_DEFS = [{ int: :as_path_prepend, ext: 'as-path-prepend', default: [] }].freeze

      # @param [Hash] data Attribute data (RFC8345)
      # @param [String] type Attribute type (keyword of data in RFC8345)
      def initialize(data, type)
        super(ATTR_DEFS, data, type)
        @as_path_prepend = convert_as_path_prepend_list(data)
      end

      private

      # @param [Hash] data Attribute data (RFC8345)
      # @return [Array<MddoBgpPolicyActionAsPathPrependElement>] Converted attribute data
      def convert_as_path_prepend_list(data)
        key = @attr_table.ext_of(:as_path_prepend)
        data[key].map { |datum| MddoBgpPolicyActionAsPathPrependElement.new(datum, key) }
      end
    end

    # sub-data of bgp-policy-action, as-path-prepend
    class MddoBgpPolicyActionAsPathPrependElement < SubAttributeBase
      # @!attribute [rw] asn
      #   @return [Integer, String]
      # @!attribute [rw] repeat
      #   @return [Integer]
      attr_accessor :asn, :repeat

      # Attribute defs
      ATTR_DEFS = [
        { int: :asn, ext: 'asn', default: -1, convert: MddoBgpPolicyAction::NUMBER_IF_DIGITS },
        { int: :repeat, ext: 'repeat', default: 1, convert: lambda(&:to_i) }
      ].freeze

      # @param [Hash] data Attribute data (RFC8345)
      # @param [String] type Attribute type (keyword of data in RFC8345)
      def initialize(data, type)
        super(ATTR_DEFS, data, type)
      end
    end
  end
end
