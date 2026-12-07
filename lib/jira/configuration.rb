# frozen_string_literal: true

module Jira
  # Library-wide settings (endpoint, credentials, rate limiting), extended onto the {Jira} module
  #
  # Initial values come from the JIRA_* environment variables (see {Jira::Configuration::Environment});
  # every option can also be overridden per client, e.g. `Jira::Client.new(email: "me@example.com")`.
  #
  # @example
  #   Jira.configure do |config|
  #     config.endpoint  = "https://example.atlassian.net"
  #     config.email     = "me@example.com"
  #     config.api_token = "token"
  #   end
  module Configuration
    # Names of all supported options; each has a reader and a writer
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

    # Default value of the user_agent option
    DEFAULT_USER_AGENT = "Ruby Jira Gem #{Jira::VERSION}".freeze
    # Default value of the auth_type option
    DEFAULT_AUTH_TYPE = :basic
    # Default value of the ratelimit_retries option
    DEFAULT_RATELIMIT_RETRIES = 4
    # Default value of the ratelimit_base_delay option, in seconds
    DEFAULT_RATELIMIT_BASE_DELAY = 2.0
    # Default value of the ratelimit_max_delay option, in seconds
    DEFAULT_RATELIMIT_MAX_DELAY = 30.0
    # Default value of the oauth_token_endpoint option
    DEFAULT_OAUTH_TOKEN_ENDPOINT = "https://auth.atlassian.com/oauth/token"

    # @!attribute [rw] endpoint
    #   Base URL of the Jira site, e.g. https://your-domain.atlassian.net (JIRA_ENDPOINT).
    #   Required for :basic auth; :oauth2 requests go through api.atlassian.com using {#cloud_id} instead.
    #   @return [String, nil]
    # @!attribute [rw] user_agent
    #   Value of the User-Agent header sent with every request
    #   @return [String] defaults to "Ruby Jira Gem <version>"
    # @!attribute [rw] httparty
    #   Extra options merged into every HTTParty request, e.g. `{ timeout: 10 }` (JIRA_HTTPARTY_OPTIONS,
    #   a YAML mapping)
    #   @return [Hash{Symbol => Object}, nil]
    # @!attribute [rw] auth_type
    #   Authentication scheme, :basic or :oauth2 (JIRA_AUTH_TYPE)
    #   @return [Symbol] defaults to :basic
    # @!attribute [rw] email
    #   Account email used with {#api_token} for :basic auth (JIRA_EMAIL)
    #   @return [String, nil]
    # @!attribute [rw] api_token
    #   Atlassian API token used with {#email} for :basic auth (JIRA_API_TOKEN)
    #   @return [String, nil]
    # @!attribute [rw] oauth_access_token
    #   Bearer token for :oauth2 auth (JIRA_OAUTH_ACCESS_TOKEN); assigning it clears
    #   {#oauth_access_token_expires_at}
    #   @return [String, nil]
    # @!attribute [rw] oauth_access_token_expires_at
    #   Moment {#oauth_access_token} stops being valid; set when a token is refreshed. When nil, a
    #   configured token is used as is.
    #   @return [Time, nil]
    # @!attribute [rw] oauth_client_id
    #   OAuth 2.0 app client ID used to obtain tokens (JIRA_OAUTH_CLIENT_ID)
    #   @return [String, nil]
    # @!attribute [rw] oauth_client_secret
    #   OAuth 2.0 app client secret used to obtain tokens (JIRA_OAUTH_CLIENT_SECRET)
    #   @return [String, nil]
    # @!attribute [rw] oauth_refresh_token
    #   Refresh token for the refresh_token grant (JIRA_OAUTH_REFRESH_TOKEN). Atlassian rotates it, so
    #   read it back after calls and store it.
    #   @return [String, nil]
    # @!attribute [rw] oauth_grant_type
    #   OAuth 2.0 grant used to fetch tokens, "refresh_token" or "client_credentials" (JIRA_OAUTH_GRANT_TYPE).
    #   When blank, "refresh_token" is used if a refresh token is set, otherwise "client_credentials".
    #   @return [String, nil]
    # @!attribute [rw] oauth_token_endpoint
    #   URL the OAuth 2.0 token requests are sent to (JIRA_OAUTH_TOKEN_ENDPOINT)
    #   @return [String] defaults to {DEFAULT_OAUTH_TOKEN_ENDPOINT}
    # @!attribute [rw] cloud_id
    #   Atlassian cloud ID of the site, required for :oauth2 auth (JIRA_CLOUD_ID)
    #   @return [String, nil]
    # @!attribute [rw] ratelimit_retries
    #   Maximum number of retries after a rate-limited response (JIRA_RATELIMIT_RETRIES)
    #   @return [Integer] defaults to 4
    # @!attribute [rw] ratelimit_base_delay
    #   Initial wait before retrying a rate-limited request, in seconds; doubled on each retry
    #   (JIRA_RATELIMIT_BASE_DELAY)
    #   @return [Float] defaults to 2.0
    # @!attribute [rw] ratelimit_max_delay
    #   Upper bound for the wait between retries, in seconds (JIRA_RATELIMIT_MAX_DELAY)
    #   @return [Float] defaults to 30.0
    # @!attribute [rw] logger
    #   Logger that receives debug lines about requests; nil disables logging. Not read from the environment.
    #   @return [Logger, nil]
    attr_reader(*VALID_OPTIONS_KEYS)

    # Every setter drops the client reused by module-level calls (`Jira.myself`),
    # so the next call builds one from the changed configuration.
    VALID_OPTIONS_KEYS.each do |key|
      define_method("#{key}=") do |value|
        # @type self: Jira::Configuration
        instance_variable_set("@#{key}", value)
        @facade_client = nil
      end
    end

    # Set the OAuth access token and forget the expiry of the previous one
    #
    # @param value [String, nil] new access token
    # @return [void]
    def oauth_access_token=(value)
      @oauth_access_token = value
      @oauth_access_token_expires_at = nil
      @facade_client = nil
    end

    # Store tokens refreshed by the client behind module-level calls, so a rotated refresh
    # token can be read from `Jira.oauth_refresh_token`. Unlike the setters, keeps that client.
    #
    # @param access_token [String] new access token
    # @param refresh_token [String, nil] new refresh token; rotated by Atlassian on every refresh
    # @param expires_at [Time, nil] moment the access token stops being valid
    # @return [void]
    def store_oauth_tokens(access_token:, refresh_token:, expires_at:)
      @oauth_access_token = access_token
      @oauth_refresh_token = refresh_token
      @oauth_access_token_expires_at = expires_at
    end

    # Load the initial configuration from the environment when the module is mixed in
    #
    # @param base [Module] module that extends Configuration
    # @return [void]
    # @api private
    def self.extended(base)
      base.reset
    end

    # Yield the module for block-style configuration
    #
    # @yield [config] the object to configure
    # @yieldparam config [Jira::Configuration] module whose options can be assigned
    # @yieldreturn [void]
    # @return [Object] the block's result
    def configure
      yield self
    end

    # Snapshot of all current option values
    #
    # @return [Hash{Symbol => Object}] keyed by {VALID_OPTIONS_KEYS}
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
