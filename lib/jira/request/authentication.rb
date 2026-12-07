# frozen_string_literal: true

module Jira
  class Request
    # Exchange OAuth 2.0 credentials for an access token at the Atlassian token endpoint
    class OAuthTokenClient
      # Headers sent with every token endpoint call
      TOKEN_ENDPOINT_HEADERS = {
        "Accept" => "application/json",
        "Content-Type" => "application/json"
      }.freeze

      # @param request [Jira::Request] request object holding the OAuth settings and token endpoint
      def initialize(request:)
        @request = request
      end

      # Call the token endpoint with the given grant payload
      #
      # @param payload [Hash{Symbol => String}] grant parameters (+grant_type+, +client_id+, +client_secret+,
      #   and +refresh_token+ for the refresh grant)
      # @return [Hash{Symbol => Object}] parsed token response (+access_token+, +expires_in+, ...)
      # @raise [Jira::Error::MissingCredentials] if the endpoint rejects the request or returns invalid JSON
      def fetch!(payload)
        response = HTTParty.post(token_endpoint, **request_options(payload))
        body = JSON.parse(response.body.to_s, symbolize_names: true)
        return body if response.success?

        message = body[:error_description] || body[:error] || response.body
        raise Error::MissingCredentials, "OAuth token refresh failed: #{message}"
      rescue JSON::ParserError
        raise Error::MissingCredentials, "OAuth token refresh failed: invalid JSON response"
      end

      private

      def token_endpoint
        @request.oauth_token_endpoint || Configuration::DEFAULT_OAUTH_TOKEN_ENDPOINT
      end

      # Build HTTParty options, forwarding any proxy config set on Jira::Request
      def request_options(payload)
        opts = { body: payload.to_json, headers: TOKEN_ENDPOINT_HEADERS }
        proxy = proxy_options
        opts.merge!(proxy) if proxy.any?
        opts
      end

      def proxy_options
        defaults = Jira::Request.default_options
        {
          http_proxyaddr: defaults[:http_proxyaddr],
          http_proxyport: defaults[:http_proxyport],
          http_proxyuser: defaults[:http_proxyuser],
          http_proxypass: defaults[:http_proxypass]
        }.compact
      end
    end

    # Validate credentials and build the +Authorization+ header for basic and OAuth 2.0 authentication
    class Authenticator
      # Pack directive for RFC 4648 base64 without line breaks. The base64 gem became a bundled gem
      # in Ruby 3.4, so it would have to be a runtime dependency just to call strict_encode64.
      BASE64_NO_LINE_BREAKS = "m0"

      # Seconds subtracted from +expires_in+ so a token is refreshed before it actually expires
      OAUTH_TOKEN_EXPIRY_BUFFER = 30

      # Values accepted for +oauth_grant_type+
      SUPPORTED_OAUTH_GRANT_TYPES = %w[client_credentials refresh_token].freeze

      # Error message raised when an :oauth2 request has neither a usable token nor credentials to fetch one
      OAUTH_MISSING_CREDENTIALS_MESSAGE = [
        "Please provide oauth_access_token or",
        "oauth_client_id/oauth_client_secret (and oauth_refresh_token for refresh_token grant) for :oauth2 auth"
      ].join(" ").freeze

      # @param request [Jira::Request] request object holding the credentials; refreshed tokens are written back to it
      # @param token_client [OAuthTokenClient] client used to refresh the access token
      def initialize(request:, token_client: OAuthTokenClient.new(request: request))
        @request = request
        @token_client = token_client
      end

      # Resolve the configured authentication type
      #
      # @return [Symbol] +:basic+ or +:oauth2+
      # @raise [Jira::Error::MissingCredentials] if the type is not supported
      def auth_type
        type = (@request.auth_type || Configuration::DEFAULT_AUTH_TYPE).to_sym
        case type
        when :basic, :oauth2 then type
        else raise Error::MissingCredentials, "Unsupported auth_type '#{type}'. Use :basic or :oauth2"
        end
      end

      # Check that the credentials required by the configured authentication type are present
      #
      # @return [void]
      # @raise [Jira::Error::MissingCredentials] if a required credential is blank
      def validate!
        case auth_type
        when :basic
          validate_basic_auth!
        when :oauth2
          validate_oauth2_auth!
        end
      end

      # Build the +Authorization+ header
      #
      # For :oauth2 this may call the token endpoint to refresh an expired or missing access token,
      # updating the request's token fields and invoking +oauth_token_callback+.
      #
      # @return [Hash{String => String}] a single +Authorization+ entry
      # @raise [Jira::Error::MissingCredentials] if credentials are missing or the token refresh fails
      def authorization_header
        case auth_type
        when :basic
          validate_basic_auth!
          credentials = ["#{@request.email}:#{@request.api_token}"].pack(BASE64_NO_LINE_BREAKS)
          { "Authorization" => "Basic #{credentials}" }
        when :oauth2
          validate_oauth2_auth!
          { "Authorization" => "Bearer #{oauth_access_token!}" }
        end
      end

      private

      def validate_basic_auth!
        raise Error::MissingCredentials, "Please provide email for :basic auth" if @request.email.to_s.strip.empty?
        return unless @request.api_token.to_s.strip.empty?

        raise Error::MissingCredentials, "Please provide api_token for :basic auth"
      end

      def validate_oauth2_auth!
        if !oauth_access_token_available? && !oauth_client_credentials_available?
          raise Error::MissingCredentials, OAUTH_MISSING_CREDENTIALS_MESSAGE
        end
        return unless @request.cloud_id.to_s.strip.empty?

        raise Error::MissingCredentials, "Please provide cloud_id for :oauth2 auth"
      end

      def oauth_access_token_available?
        !@request.oauth_access_token.to_s.strip.empty?
      end

      def oauth_client_credentials_available?
        return false if @request.oauth_client_id.to_s.strip.empty? || @request.oauth_client_secret.to_s.strip.empty?
        return true if oauth_grant_type == "client_credentials"

        !@request.oauth_refresh_token.to_s.strip.empty?
      end

      def oauth_access_token!
        return @request.oauth_access_token if oauth_access_token_valid?
        return refresh_oauth_access_token! if oauth_client_credentials_available?

        raise Error::MissingCredentials, OAUTH_MISSING_CREDENTIALS_MESSAGE
      end

      def oauth_access_token_valid?
        return false unless oauth_access_token_available?

        expires_at = @request.oauth_access_token_expires_at
        return true if expires_at.nil?

        Time.now < expires_at
      end

      def refresh_oauth_access_token!
        body = @token_client.fetch!(refresh_token_payload)
        apply_oauth_tokens!(body)
        @request.oauth_access_token
      end

      def refresh_token_payload
        payload = {
          grant_type:    oauth_grant_type,
          client_id:     @request.oauth_client_id,
          client_secret: @request.oauth_client_secret
        }
        return payload if oauth_grant_type == "client_credentials"

        payload.merge(refresh_token: @request.oauth_refresh_token)
      end

      def apply_oauth_tokens!(body)
        token = body[:access_token]
        raise Error::MissingCredentials, "OAuth token endpoint did not return access_token" if token.to_s.strip.empty?

        @request.oauth_access_token = token
        @request.oauth_refresh_token = body[:refresh_token] if body[:refresh_token]
        update_oauth_expiry(body[:expires_in])
        notify_token_callback
      end

      def notify_token_callback
        return unless @request.respond_to?(:oauth_token_callback)

        @request.oauth_token_callback&.call( # steep:ignore NoMethod
          access_token:  @request.oauth_access_token,
          refresh_token: @request.oauth_refresh_token,
          expires_at:    @request.oauth_access_token_expires_at
        )
      end

      def update_oauth_expiry(expires_in)
        return if expires_in.to_i <= 0

        @request.oauth_access_token_expires_at = Time.now + [expires_in.to_i - OAUTH_TOKEN_EXPIRY_BUFFER, 0].max
      end

      def oauth_grant_type
        type = @request.oauth_grant_type.to_s.strip
        return "refresh_token" if type.empty? && !@request.oauth_refresh_token.to_s.strip.empty?
        return "client_credentials" if type.empty?

        unless SUPPORTED_OAUTH_GRANT_TYPES.include?(type)
          raise Error::MissingCredentials, "Unsupported oauth_grant_type '#{type}'"
        end

        type
      end
    end
  end
end
