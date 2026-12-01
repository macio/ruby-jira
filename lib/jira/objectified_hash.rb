# frozen_string_literal: true

module Jira
  # Wraps a Hash to allow dot-notation access alongside bracket access.
  #
  # @example
  #   issue = Jira::ObjectifiedHash.new({ key: "TEST-1", fields: { summary: "Bug" } })
  #   issue.key          # => "TEST-1"
  #   issue[:key]        # => "TEST-1"
  #   issue.fields       # => <Jira::ObjectifiedHash ...>
  #   issue.fields.summary  # => "Bug"
  #   issue.to_h         # => { key: "TEST-1", ... }
  class ObjectifiedHash
    # Wrap a hash, converting nested hashes (also inside arrays) to ObjectifiedHash
    #
    # @param hash [Hash{String, Symbol => Object}] hash to wrap; kept as is for {#to_hash}
    def initialize(hash)
      @hash = hash
      @data = hash.each_with_object({}) do |(key, value), data|
        sym_key = key.to_sym
        value = self.class.new(value) if value.is_a?(Hash)
        value = value.map { |v| v.is_a?(Hash) ? self.class.new(v) : v } if value.is_a?(Array)
        data[sym_key] = value
      end
    end

    # @return [Hash] The original hash with original key types.
    def to_hash
      @hash
    end
    alias to_h to_hash

    # Text representation showing the original hash
    #
    # @return [String]
    def inspect
      "#<#{self.class}:#{object_id} {hash: #{@hash.inspect}}>"
    end

    # Look up a value by key, accepting symbols and strings alike
    #
    # @param key [String, Symbol] key to look up
    # @return [Object, nil] nil if the key is absent
    def [](key)
      @data[key.to_sym]
    end

    # Traverse nested values, mirroring Hash#dig
    #
    # @param key [String, Symbol] first key to look up
    # @param rest [Array<String, Symbol, Integer>] keys or indexes for the nested levels
    # @return [Object, nil] nil if any level is missing or cannot be traversed
    def dig(key, *rest)
      value = self[key]
      return value if rest.empty?
      return nil unless value.respond_to?(:dig)

      value.dig(*rest)
    end

    # Compare the wrapped hash with another ObjectifiedHash or a plain Hash
    #
    # @param other [Jira::ObjectifiedHash, Object] value to compare with
    # @return [Boolean]
    def ==(other)
      return @hash == other.to_h if other.is_a?(self.class)

      @hash == other
    end

    private

    def method_missing(method_name, *, &)
      return @data[method_name] if @data.key?(method_name)

      super
    end

    def respond_to_missing?(method_name, include_private = false)
      @data.key?(method_name) || super
    end
  end
end
