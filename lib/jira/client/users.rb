# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to users.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-users/
    module Users
      # Return the user associated with the credentials used for the request
      #
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-myself/#api-rest-api-3-myself-get
      def myself(options = {})
        get("/myself", query: options)
      end

      # Return a user by account ID
      #
      # @param account_id [String] The account ID of the user
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-users/#api-rest-api-3-user-get
      def user(account_id, options = {})
        get("/user", query: { accountId: account_id }.merge(options))
      end

      # Search for users matching a query string
      #
      # @param query [String] Text to match against display name or email
      # @param options [Hash] Query parameters
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-users/#api-rest-api-3-user-search-get
      def user_search(query, options = {})
        get("/user/search", query: { query: query }.merge(options))
      end

      # Return users that can be assigned to issues in a project or for an issue
      #
      # @param options [Hash] Query parameters (e.g. :project, :issueKey, :query)
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-users/#api-rest-api-3-user-assignable-search-get
      def user_assignable_search(options = {})
        get("/user/assignable/search", query: options)
      end
    end
  end
end
