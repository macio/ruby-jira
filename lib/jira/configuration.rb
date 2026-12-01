# frozen_string_literal: true

module Jira
  module Configuration
    VALID_OPTIONS_KEYS = %i[
      endpoint
      user_agent
      httparty
      auth_type
      email
      api_token
      oauth_access_token
      oauth_access_token_expires_at
      oauth_client_id
      oauth_client_secret
      oauth_refresh_token
      oauth_grant_type
      oauth_token_endpoint
      cloud_id
      ratelimit_retries
      ratelimit_base_delay
      ratelimit_max_delay
      logger
    ].freeze

    DEFAULT_USER_AGENT = "Ruby Jira Gem #{Jira::VERSION}".freeze
    DEFAULT_AUTH_TYPE = :basic
    DEFAULT_RATELIMIT_RETRIES = 4
    DEFAULT_RATELIMIT_BASE_DELAY = 2.0
    DEFAULT_RATELIMIT_MAX_DELAY = 30.0
    DEFAULT_OAUTH_TOKEN_ENDPOINT = "https://auth.atlassian.com/oauth/token"

    attr_reader(*VALID_OPTIONS_KEYS)

    # Every setter drops the client reused by module-level calls (`Jira.myself`),
    # so the next call builds one from the changed configuration.
    VALID_OPTIONS_KEYS.each do |key|
      define_method("#{key}=") do |value|
        instance_variable_set("@#{key}", value)
        @facade_client = nil
      end
    end

    # A new access token makes the expiry of the previous one meaningless.
    def oauth_access_token=(value)
      @oauth_access_token = value
      @oauth_access_token_expires_at = nil
      @facade_client = nil
    end

    # Stores tokens refreshed by the client behind module-level calls, so a rotated refresh
    # token can be read from `Jira.oauth_refresh_token`. Unlike the setters, keeps that client.
    #
    # @return [void]
    def store_oauth_tokens(access_token:, refresh_token:, expires_at:)
      @oauth_access_token = access_token
      @oauth_refresh_token = refresh_token
      @oauth_access_token_expires_at = expires_at
    end

    def self.extended(base)
      base.reset
    end

    def configure
      yield self
    end

    def options
      VALID_OPTIONS_KEYS.to_h do |key|
        [key, public_send(key)]
      end
    end

    # Restore every option from the environment, falling back to the defaults
    #
    # @return [void]
    def reset
      Environment.new.to_h.each { |key, value| public_send("#{key}=", value) }
    end
  end
end
