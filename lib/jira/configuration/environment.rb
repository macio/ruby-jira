# frozen_string_literal: true

require "yaml"

module Jira
  module Configuration
    # Reads the JIRA_* environment variables; the only place in the gem that touches ENV.
    class Environment
      # Options copied verbatim from the JIRA_<KEY> variable, nil when unset
      PLAIN_KEYS = %i[
        endpoint
        email
        api_token
        oauth_access_token
        oauth_client_id
        oauth_client_secret
        oauth_refresh_token
        oauth_grant_type
        cloud_id
      ].freeze

      # @param env [#fetch] source of the variables
      def initialize(env = ENV)
        @env = env
      end

      # Option values for {Jira::Configuration}, defaults applied
      #
      # @return [Hash{Symbol => Object}]
      # @raise [Jira::Error::InvalidConfiguration] if a numeric or YAML variable cannot be parsed
      def to_h
        PLAIN_KEYS.to_h { |key| [key, @env.fetch("JIRA_#{key.upcase}", nil)] }.merge(
          auth_type:            @env.fetch("JIRA_AUTH_TYPE", DEFAULT_AUTH_TYPE).to_sym,
          oauth_token_endpoint: @env.fetch("JIRA_OAUTH_TOKEN_ENDPOINT", DEFAULT_OAUTH_TOKEN_ENDPOINT),
          ratelimit_retries:    integer("JIRA_RATELIMIT_RETRIES", DEFAULT_RATELIMIT_RETRIES),
          ratelimit_base_delay: float("JIRA_RATELIMIT_BASE_DELAY", DEFAULT_RATELIMIT_BASE_DELAY),
          ratelimit_max_delay:  float("JIRA_RATELIMIT_MAX_DELAY", DEFAULT_RATELIMIT_MAX_DELAY),
          httparty:             httparty_options,
          user_agent:           DEFAULT_USER_AGENT,
          logger:               nil
        )
      end

      private

      def httparty_options
        options = @env.fetch("JIRA_HTTPARTY_OPTIONS", nil)
        return nil if options.nil? || options.empty?

        config = YAML.safe_load(options, permitted_classes: [Symbol], aliases: false)
        raise Error::InvalidConfiguration, "JIRA_HTTPARTY_OPTIONS must be a YAML mapping" unless config.is_a?(Hash)

        symbolize_keys(config)
      rescue Psych::Exception => e
        raise Error::InvalidConfiguration, "JIRA_HTTPARTY_OPTIONS is not valid YAML: #{e.message}"
      end

      def symbolize_keys(value)
        return value unless value.is_a?(Hash)

        value.each_with_object({}) do |(key, nested_value), output|
          output[key.to_sym] = nested_value.is_a?(Hash) ? symbolize_keys(nested_value) : nested_value
        end
      end

      def integer(name, default)
        parse(name, default, "an integer") { |value| Integer(value, 10) }
      end

      def float(name, default)
        parse(name, default, "a number") { |value| Float(value) }
      end

      # An unset or empty variable falls back to the default; a malformed one is a configuration
      # error that must not be silently replaced by the default.
      def parse(name, default, description)
        value = @env.fetch(name, nil)
        return default if value.nil? || value.empty?

        yield value
      rescue ArgumentError
        raise Error::InvalidConfiguration, "#{name} must be #{description}, got #{value.inspect}"
      end
    end
  end
end
