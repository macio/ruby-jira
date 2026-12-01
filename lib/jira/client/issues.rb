# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to issues.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/
    module Issues
      # Creates a new issue
      #
      # @param payload [Hash] Issue payload
      # @return [Hash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-post
      def create_issue(payload = {})
        post("/issue", body: payload)
      end

      # Creates multiple issues in a single request
      #
      # @param payload [Hash] Bulk issue creation payload
      # @return [Hash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-bulk-post
      def bulk_create_issues(payload = {})
        post("/issue/bulk", body: payload)
      end

      # Gets a single issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters
      # @return [Hash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-get
      def issue(issue_id_or_key, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}", query: options)
      end

      # Updates an existing issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Issue payload
      # @param options [Hash] Query parameters
      # @return [Hash, nil] The updated issue with `returnIssue: true`, otherwise nil (HTTP 204)
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-put
      def edit_issue(issue_id_or_key, payload = {}, options = {})
        put("/issue/#{url_encode(issue_id_or_key)}", body: payload, query: options)
      end

      # Deletes an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters (e.g. deleteSubtasks)
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-delete
      def delete_issue(issue_id_or_key, options = {})
        delete("/issue/#{url_encode(issue_id_or_key)}", query: options)
      end

      # Assigns an issue to a user
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Assignee payload (e.g. { accountId: "..." })
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-assignee-put
      def assign_issue(issue_id_or_key, payload = {})
        put("/issue/#{url_encode(issue_id_or_key)}/assignee", body: payload)
      end

      # Returns a list of transitions for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters
      # @return [Hash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-transitions-get
      def issue_transitions(issue_id_or_key, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}/transitions", query: options)
      end

      # Performs a transition on an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Transition payload
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-transitions-post
      def transition_issue(issue_id_or_key, payload = {})
        post("/issue/#{url_encode(issue_id_or_key)}/transitions", body: payload)
      end

      # Returns paginated changelog for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-changelog-get
      def issue_changelog(issue_id_or_key, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}/changelog", query: options)
      end

      # Returns the watchers for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @return [Hash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-watchers-get
      def issue_watchers(issue_id_or_key)
        get("/issue/#{url_encode(issue_id_or_key)}/watchers")
      end

      # Adds a watcher to an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param account_id [String] The account ID of the user to watch the issue
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-watchers-post
      def add_watcher(issue_id_or_key, account_id)
        post("/issue/#{url_encode(issue_id_or_key)}/watchers", body: account_id)
      end

      # Removes a watcher from an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param account_id [String] The account ID of the user to remove
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-watchers-delete
      def remove_watcher(issue_id_or_key, account_id:)
        delete("/issue/#{url_encode(issue_id_or_key)}/watchers", query: { accountId: account_id })
      end

      # Returns vote information for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @return [Hash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-votes-get
      def issue_votes(issue_id_or_key)
        get("/issue/#{url_encode(issue_id_or_key)}/votes")
      end

      # Adds a vote to an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-votes-post
      def add_vote(issue_id_or_key)
        post("/issue/#{url_encode(issue_id_or_key)}/votes")
      end

      # Removes a vote from an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-votes-delete
      def remove_vote(issue_id_or_key)
        delete("/issue/#{url_encode(issue_id_or_key)}/votes")
      end

      # Returns remote links for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters
      # @return [Array<Hash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-remotelink-get
      def issue_remote_links(issue_id_or_key, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}/remotelink", query: options)
      end

      # Creates or updates a remote link for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Remote link payload
      # @return [Hash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-remotelink-post
      def create_or_update_remote_link(issue_id_or_key, payload = {})
        post("/issue/#{url_encode(issue_id_or_key)}/remotelink", body: payload)
      end

      # Returns a single remote link for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param link_id [Integer, String] The ID of the remote link
      # @return [Hash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-remotelink-linkid-get
      def remote_link(issue_id_or_key, link_id)
        get("/issue/#{url_encode(issue_id_or_key)}/remotelink/#{link_id}")
      end

      # Updates a remote link for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param link_id [Integer, String] The ID of the remote link
      # @param payload [Hash] Remote link payload
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-remotelink-linkid-put
      def update_remote_link(issue_id_or_key, link_id, payload = {})
        put("/issue/#{url_encode(issue_id_or_key)}/remotelink/#{link_id}", body: payload)
      end

      # Deletes a remote link from an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param link_id [Integer, String] The ID of the remote link
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-remotelink-linkid-delete
      def delete_remote_link(issue_id_or_key, link_id)
        delete("/issue/#{url_encode(issue_id_or_key)}/remotelink/#{link_id}")
      end
    end
  end
end
