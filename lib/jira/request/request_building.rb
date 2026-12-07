# frozen_string_literal: true

module Jira
  class Request
    # Build full request URLs for the configured site or the Atlassian OAuth gateway
    class UrlBuilder
      # Gateway base URL used for :oauth2 authentication, followed by the cloud id
      OAUTH_API_BASE = "https://api.atlassian.com/ex/jira"

      # Path prefix of the Jira platform REST API
      PLATFORM_API_PATH = "/rest/api/3"

      # Path prefix of the Jira Software (Agile) REST API
      AGILE_API_PATH = "/rest/agile/1.0"

      # @param request [Jira::Request] request object providing +endpoint+ and +cloud_id+
      # @param authenticator [Authenticator] decides between the site URL and the OAuth gateway
      def initialize(request:, authenticator:)
        @request = request
        @authenticator = authenticator
      end

      # Build the absolute URL for a resource path
      #
      # @param path [String, #to_s] resource path, with or without a leading slash
      # @param api_path [String] API prefix, {PLATFORM_API_PATH} or {AGILE_API_PATH}
      # @return [String]
      def build(path, api_path: PLATFORM_API_PATH)
        "#{base_url_for(api_path)}#{normalize_path(path)}"
      end

      # Path component of the platform API base URL
      #
      # @return [String] e.g. +/rest/api/3+ for basic auth or +/ex/jira/<cloud_id>/rest/api/3+ for OAuth
      def api_request_path
        uri = URI.parse(base_url_for(PLATFORM_API_PATH)) #: URI::HTTP
        uri.request_uri
      end

      private

      def base_url_for(api_path)
        case @authenticator.auth_type
        when :basic
          "#{normalized_endpoint}#{api_path}"
        when :oauth2
          "#{OAUTH_API_BASE}/#{@request.cloud_id}#{api_path}"
        end
      end

      def normalized_endpoint
        @request.endpoint.to_s.delete_suffix("/")
      end

      def normalize_path(path)
        string_path = path.to_s
        string_path.start_with?("/") ? string_path : "/#{string_path}"
      end
    end

    # Turn user-supplied options into HTTParty options with headers and a serialized body
    class ParamsBuilder
      # @param request [Jira::Request] request object providing +httparty+ overrides and an optional +user_agent+
      # @param authenticator [Authenticator] source of the +Authorization+ header
      def initialize(request:, authenticator:)
        @request = request
        @authenticator = authenticator
      end

      # Prepare HTTParty options for a single request without mutating the input
      #
      # Adds the User-Agent and authorization headers (the latter skipped when +:unauthenticated+ is set)
      # and serializes a Hash +:body+ to JSON unless +:multipart+ is true.
      #
      # @param options [Hash{Symbol => Object}] options passed to the API call (+:query+, +:body+, +:headers+, ...)
      # @return [Hash{Symbol => Object}] options ready to hand to HTTParty
      # @raise [Jira::Error::MissingCredentials] if authentication credentials are missing or cannot be refreshed
      def build(options)
        params = options.dup
        merge_httparty_config!(params)
        add_user_agent_header!(params)
        add_authorization_header!(params) unless params[:unauthenticated]
        serialize_json_body!(params)
        params
      end

      private

      def merge_httparty_config!(params)
        httparty = @request.httparty
        params.merge!(httparty) if httparty
      end

      # Set per request, not on the HTTParty class, so clients with different user agents do not overwrite each other
      def add_user_agent_header!(params)
        user_agent = @request.user_agent if @request.respond_to?(:user_agent) # steep:ignore NoMethod
        return if user_agent.to_s.empty?

        params[:headers] = { "User-Agent" => user_agent }.merge(params[:headers] || {})
      end

      def add_authorization_header!(params)
        params[:headers] ||= {}
        params[:headers].merge!(@authenticator.authorization_header)
      end

      def serialize_json_body!(params)
        return unless params[:body].is_a?(Hash)
        return if params[:multipart] == true

        params[:headers] ||= {}
        params[:headers]["Content-Type"] ||= "application/json"
        params[:body] = params[:body].to_json
      end
    end
  end
end
