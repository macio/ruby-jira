# frozen_string_literal: true

require "httparty"
require "json"
require "time"
require "uri"

require_relative "request/authentication"
require_relative "request/rate_limiting"
require_relative "request/request_building"
require_relative "request/response_parsing"

module Jira
  # Perform authenticated HTTP calls against the Jira REST API
  #
  # @api private
  class Request
    include HTTParty
    include Logging

    # Message raised when :oauth2 credentials are incomplete
    OAUTH_MISSING_CREDENTIALS_MESSAGE = Authenticator::OAUTH_MISSING_CREDENTIALS_MESSAGE

    format :json
    maintain_method_across_redirects true
    headers "Accept" => "application/json", "Content-Type" => "application/json"
    parser(proc { |body, _| parse(body) })

    # @!attribute [rw] endpoint
    #   Base URL of the Jira site, used with :basic authentication
    #   @return [String, nil]
    # @!attribute [rw] auth_type
    #   Authentication type, +:basic+ or +:oauth2+
    #   @return [Symbol, nil]
    # @!attribute [rw] email
    #   Account email for :basic authentication
    #   @return [String, nil]
    # @!attribute [rw] api_token
    #   API token for :basic authentication
    #   @return [String, nil]
    # @!attribute [rw] oauth_access_token
    #   Current OAuth 2.0 access token
    #   @return [String, nil]
    # @!attribute [rw] oauth_client_id
    #   OAuth 2.0 client id used to obtain tokens
    #   @return [String, nil]
    # @!attribute [rw] oauth_client_secret
    #   OAuth 2.0 client secret used to obtain tokens
    #   @return [String, nil]
    # @!attribute [rw] oauth_refresh_token
    #   OAuth 2.0 refresh token, required for the +refresh_token+ grant
    #   @return [String, nil]
    # @!attribute [rw] oauth_grant_type
    #   OAuth 2.0 grant, +client_credentials+ or +refresh_token+; inferred when blank
    #   @return [String, nil]
    # @!attribute [rw] oauth_token_endpoint
    #   Token endpoint URL, defaults to Atlassian's when nil
    #   @return [String, nil]
    # @!attribute [rw] oauth_access_token_expires_at
    #   Time after which the access token is refreshed; nil means it never expires
    #   @return [Time, nil]
    # @!attribute [rw] cloud_id
    #   Atlassian cloud id, required for :oauth2 authentication
    #   @return [String, nil]
    # @!attribute [rw] httparty
    #   Extra HTTParty options merged into every request
    #   @return [Hash{Symbol => Object}, nil]
    # @!attribute [rw] ratelimit_retries
    #   Maximum number of retries after a rate-limit response
    #   @return [Integer, nil]
    # @!attribute [rw] ratelimit_base_delay
    #   Initial backoff delay in seconds
    #   @return [Float, nil]
    # @!attribute [rw] ratelimit_max_delay
    #   Upper bound of the backoff delay in seconds
    #   @return [Float, nil]
    attr_accessor :endpoint,
      :auth_type,
      :email,
      :api_token,
      :oauth_access_token,
      :oauth_client_id,
      :oauth_client_secret,
      :oauth_refresh_token,
      :oauth_grant_type,
      :oauth_token_endpoint,
      :oauth_access_token_expires_at,
      :cloud_id,
      :httparty,
      :ratelimit_retries,
      :ratelimit_base_delay,
      :ratelimit_max_delay

    class << self
      # Parse a response body into a Jira wrapper object
      #
      # @param body [String, nil] raw response body
      # @return [PaginatedResponse, CursorPaginatedResponse, ObjectifiedHash, Array, Boolean, nil]
      # @raise [Jira::Error::Parsing] if the body is not valid JSON or has an unsupported shape
      # @see ResponseParser.parse
      def parse(body)
        ResponseParser.parse(body)
      end

      # Decode a JSON string with symbolized keys
      #
      # @param response [String, nil] raw JSON
      # @return [Hash, Array, Object]
      # @raise [Jira::Error::Parsing] if the input is not valid JSON
      # @see ResponseParser.decode
      def decode(response)
        ResponseParser.decode(response)
      end
    end

    # HTTP verbs for which request methods are generated
    HTTP_METHODS = %w[get post put patch delete].freeze

    # @!method get(path, options = {})
    #   Send a GET request to the platform API
    #   @param path [String] resource path relative to +/rest/api/3+
    #   @param options [Hash] HTTParty options (+:query+, +:body+, +:headers+) and +:ratelimit_retries+
    #   @return [Object] parsed response, see {ResponseParser.parse}
    #   @raise [Jira::Error::ResponseError] for a non-success HTTP status
    #   @raise [Jira::Error::MissingCredentials] if the endpoint or credentials are not set
    # @!method post(path, options = {})
    #   Send a POST request to the platform API
    #   @param path [String] resource path relative to +/rest/api/3+
    #   @param options [Hash] HTTParty options (+:query+, +:body+, +:headers+) and +:ratelimit_retries+
    #   @return [Object] parsed response, see {ResponseParser.parse}
    #   @raise [Jira::Error::ResponseError] for a non-success HTTP status
    #   @raise [Jira::Error::MissingCredentials] if the endpoint or credentials are not set
    # @!method put(path, options = {})
    #   Send a PUT request to the platform API
    #   @param path [String] resource path relative to +/rest/api/3+
    #   @param options [Hash] HTTParty options (+:query+, +:body+, +:headers+) and +:ratelimit_retries+
    #   @return [Object] parsed response, see {ResponseParser.parse}
    #   @raise [Jira::Error::ResponseError] for a non-success HTTP status
    #   @raise [Jira::Error::MissingCredentials] if the endpoint or credentials are not set
    # @!method patch(path, options = {})
    #   Send a PATCH request to the platform API
    #   @param path [String] resource path relative to +/rest/api/3+
    #   @param options [Hash] HTTParty options (+:query+, +:body+, +:headers+) and +:ratelimit_retries+
    #   @return [Object] parsed response, see {ResponseParser.parse}
    #   @raise [Jira::Error::ResponseError] for a non-success HTTP status
    #   @raise [Jira::Error::MissingCredentials] if the endpoint or credentials are not set
    # @!method delete(path, options = {})
    #   Send a DELETE request to the platform API
    #   @param path [String] resource path relative to +/rest/api/3+
    #   @param options [Hash] HTTParty options (+:query+, +:body+, +:headers+) and +:ratelimit_retries+
    #   @return [Object] parsed response, see {ResponseParser.parse}
    #   @raise [Jira::Error::ResponseError] for a non-success HTTP status
    #   @raise [Jira::Error::MissingCredentials] if the endpoint or credentials are not set
    # @!method agile_get(path, options = {})
    #   Send a GET request to the Agile API
    #   @param path [String] resource path relative to +/rest/agile/1.0+
    #   @param options [Hash] HTTParty options (+:query+, +:body+, +:headers+) and +:ratelimit_retries+
    #   @return [Object] parsed response, see {ResponseParser.parse}
    #   @raise [Jira::Error::ResponseError] for a non-success HTTP status
    #   @raise [Jira::Error::MissingCredentials] if the endpoint or credentials are not set
    # @!method agile_post(path, options = {})
    #   Send a POST request to the Agile API
    #   @param path [String] resource path relative to +/rest/agile/1.0+
    #   @param options [Hash] HTTParty options (+:query+, +:body+, +:headers+) and +:ratelimit_retries+
    #   @return [Object] parsed response, see {ResponseParser.parse}
    #   @raise [Jira::Error::ResponseError] for a non-success HTTP status
    #   @raise [Jira::Error::MissingCredentials] if the endpoint or credentials are not set
    # @!method agile_put(path, options = {})
    #   Send a PUT request to the Agile API
    #   @param path [String] resource path relative to +/rest/agile/1.0+
    #   @param options [Hash] HTTParty options (+:query+, +:body+, +:headers+) and +:ratelimit_retries+
    #   @return [Object] parsed response, see {ResponseParser.parse}
    #   @raise [Jira::Error::ResponseError] for a non-success HTTP status
    #   @raise [Jira::Error::MissingCredentials] if the endpoint or credentials are not set
    # @!method agile_patch(path, options = {})
    #   Send a PATCH request to the Agile API
    #   @param path [String] resource path relative to +/rest/agile/1.0+
    #   @param options [Hash] HTTParty options (+:query+, +:body+, +:headers+) and +:ratelimit_retries+
    #   @return [Object] parsed response, see {ResponseParser.parse}
    #   @raise [Jira::Error::ResponseError] for a non-success HTTP status
    #   @raise [Jira::Error::MissingCredentials] if the endpoint or credentials are not set
    # @!method agile_delete(path, options = {})
    #   Send a DELETE request to the Agile API
    #   @param path [String] resource path relative to +/rest/agile/1.0+
    #   @param options [Hash] HTTParty options (+:query+, +:body+, +:headers+) and +:ratelimit_retries+
    #   @return [Object] parsed response, see {ResponseParser.parse}
    #   @raise [Jira::Error::ResponseError] for a non-success HTTP status
    #   @raise [Jira::Error::MissingCredentials] if the endpoint or credentials are not set
    HTTP_METHODS.each do |method|
      define_method(method) do |path, options = {}|
        # @type self: Jira::Request
        execute_request(method, path, options)
      end

      define_method("agile_#{method}") do |path, opts = {}|
        # @type self: Jira::Request
        execute_request(method, path, opts, api_path: UrlBuilder::AGILE_API_PATH)
      end
    end

    # Validate that the endpoint and credentials are configured
    #
    # @return [void]
    # @raise [Jira::Error::MissingCredentials] if the endpoint or the credentials for the auth type are blank
    def request_defaults
      validate_endpoint!
      authenticator.validate!
    end

    # Path component of the platform API base URL
    #
    # @return [String]
    # @see UrlBuilder#api_request_path
    def api_request_path
      url_builder.api_request_path
    end

    private

    def execute_request(method, path, options, api_path: UrlBuilder::PLATFORM_API_PATH)
      params = params_builder.build(options)
      retries_left = take_retries_left!(params)
      log "#{method.upcase} #{path} query=#{options[:query].inspect}"
      result = perform_request_with_retry(method, path, params, retries_left, api_path:)
      log "→ #{result.class}"
      setup_pagination_fetcher!(result, method, path, options, api_path:)
      result
    end

    # Raise for an error response, otherwise return the parsed body
    #
    # Hands this request to paginated results so they can fetch further pages.
    #
    # @param response [HTTParty::Response] response to check
    # @return [Object] parsed response body
    # @raise [Jira::Error::ResponseError] the subclass matching the HTTP status
    def validate!(response)
      error_klass = Error.klass(response)
      raise error_klass, response if error_klass

      parsed = response.parsed_response
      parsed.client = self if parsed.respond_to?(:client=)
      parsed
    end

    def perform_request_with_retry(method, path, params, retries_left, api_path: UrlBuilder::PLATFORM_API_PATH)
      # Only validate! raises the rescued errors, so the response is always set in the rescue clause.
      # @type var response: HTTParty::Response
      response = perform_request(method, path, params, api_path:)
      validate!(response)
    rescue Jira::Error::TooManyRequests, Jira::Error::ServiceUnavailable => e
      raise e unless should_retry?(e, method, response, retries_left)

      wait = retry_policy.wait_seconds(response: response, retries_left: retries_left)
      log "rate limited (HTTP #{response.code}), retrying in #{wait.round(1)}s (#{retries_left - 1} retries left)"
      Kernel.sleep(wait)
      retries_left -= 1
      retry
    end

    def setup_pagination_fetcher!(result, method, path, options, api_path: UrlBuilder::PLATFORM_API_PATH)
      case result
      when PaginatedResponse
        result.next_page_fetcher = next_page_lambda(method:, path:, options:, key: :startAt, api_path:)
      when CursorPaginatedResponse
        return unless result.fetcher_based_pagination?

        key = result.cursor_parameter_key
        return if key.nil?

        result.next_page_fetcher = next_page_lambda(method:, path:, options:, key:, api_path:)
      end
    end

    def next_page_lambda(method:, path:, options:, key:, api_path: UrlBuilder::PLATFORM_API_PATH)
      lambda do |value|
        merged = duplicate_request_options(options)
        inject_pagination_parameter!(options: merged, method:, key:, value:)
        execute_request(method, path, merged, api_path:)
      end
    end

    def duplicate_request_options(options)
      duplicated = options.dup
      duplicated[:query] = options[:query].dup if options[:query].is_a?(Hash)
      duplicated[:body] = options[:body].dup if options[:body].is_a?(Hash)
      duplicated
    end

    def inject_pagination_parameter!(options:, method:, key:, value:)
      target = pagination_parameter_target(method:, options:)
      options[target] = (options[target] || {}).merge(key => value)
    end

    def pagination_parameter_target(method:, options:)
      return :query if method.to_s == "get"
      return :body if options[:body].is_a?(Hash)

      :query
    end

    def perform_request(method, path, params, api_path: UrlBuilder::PLATFORM_API_PATH)
      self.class.public_send(method, build_url(path, api_path:), params)
    end

    def take_retries_left!(params)
      params.delete(:ratelimit_retries) || ratelimit_retries || Configuration::DEFAULT_RATELIMIT_RETRIES
    end

    def build_url(path, api_path: UrlBuilder::PLATFORM_API_PATH) = url_builder.build(path, api_path:)

    def authorization_header = authenticator.authorization_header

    def should_retry?(error, method, response, retries_left)
      retry_policy.retryable?(error: error, method: method, response: response, retries_left: retries_left)
    end

    def validate_endpoint!
      return unless endpoint.to_s.strip.empty?

      raise Error::MissingCredentials, "Please set an endpoint to API"
    end

    def authenticator
      @authenticator ||= Authenticator.new(request: self)
    end

    def retry_policy
      @retry_policy ||= RetryPolicy.new(request: self)
    end

    def params_builder
      @params_builder ||= ParamsBuilder.new(request: self, authenticator: authenticator)
    end

    def url_builder
      @url_builder ||= UrlBuilder.new(request: self, authenticator: authenticator)
    end
  end
end
