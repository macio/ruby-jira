# frozen_string_literal: true

module Jira
  # Holds the connection settings of a client and applies the module-level configuration to it
  #
  # @api private
  class API < Request
    attr_accessor(*Configuration::VALID_OPTIONS_KEYS)

    # Called with the new tokens after an OAuth refresh; set by module-level calls (`Jira.myself`).
    attr_accessor :oauth_token_callback

    # Build an API object from the module-level configuration merged with the given options
    #
    # @param options [Hash] overrides keyed by {Jira::Configuration::VALID_OPTIONS_KEYS}; take precedence
    #   over the module-level configuration
    # @raise [Jira::Error::MissingCredentials] if no endpoint is configured
    def initialize(options = {})
      super()
      options = Jira.options.merge(options)
      Configuration::VALID_OPTIONS_KEYS.each do |key|
        public_send("#{key}=", options[key]) if options.key?(key)
      end

      request_defaults
    end
  end
end
