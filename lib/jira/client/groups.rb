# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to user groups.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-groups/
    module Groups
      # Return a group by name
      #
      # @param name [String] The name of the group
      # @param options [Hash] Query parameters (e.g. :expand)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-groups/#api-rest-api-3-group-get
      def group(name, options = {})
        get("/group", query: { groupname: name }.merge(options))
      end

      # Return the members of a group
      #
      # @param name [String] The name of the group
      # @param options [Hash] Query parameters (e.g. :includeInactiveUsers, :startAt, :maxResults)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-groups/#api-rest-api-3-group-member-get
      def group_members(name, options = {})
        get("/group/member", query: { groupname: name }.merge(options))
      end

      # Add a user to a group
      #
      # @param name [String] The name of the group
      # @param account_id [String] The account ID of the user
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-groups/#api-rest-api-3-group-user-post
      def add_user_to_group(name, account_id)
        post("/group/user", query: { groupname: name }, body: { accountId: account_id })
      end

      # Remove a user from a group
      #
      # @param name [String] The name of the group
      # @param account_id [String] The account ID of the user
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-groups/#api-rest-api-3-group-user-delete
      def remove_user_from_group(name, account_id)
        delete("/group/user", query: { groupname: name, accountId: account_id })
      end
    end
  end
end
