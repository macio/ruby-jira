# frozen_string_literal: true

module Jira
  class Request
    class UrlBuilder
      OAUTH_API_BASE = "https://api.atlassian.com/ex/jira"
      PLATFORM_API_PATH = "/rest/api/3"
      AGILE_API_PATH = "/rest/agile/1.0"

      def initialize(request:, authenticator:)
        @request = request
        @authenticator = authenticator
      end

      def build(path, api_path: PLATFORM_API_PATH)
        "#{base_url_for(api_path)}#{normalize_path(path)}"
      end

      def api_request_path
        URI.parse(base_url_for(PLATFORM_API_PATH)).request_uri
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

    class ParamsBuilder
      def initialize(request:, authenticator:)
        @request = request
        @authenticator = authenticator
      end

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
        params.merge!(@request.httparty) if @request.httparty
      end

      # Set per request, not on the HTTParty class, so clients with different user agents do not overwrite each other.
      def add_user_agent_header!(params)
        user_agent = @request.user_agent if @request.respond_to?(:user_agent)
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
