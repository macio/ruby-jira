# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to issues.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/
    module Issues
      # Create a new issue
      #
      # @param payload [Hash] Issue payload
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-post
      def create_issue(payload = {})
        post("/issue", body: payload)
      end

      # Create multiple issues in a single request
      #
      # @param payload [Hash] Bulk issue creation payload
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-bulk-post
      def bulk_create_issues(payload = {})
        post("/issue/bulk", body: payload)
      end

      # Get a single issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-get
      def issue(issue_id_or_key, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}", query: options)
      end

      # Update an existing issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Issue payload
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash, nil] The updated issue with `returnIssue: true`, otherwise nil (HTTP 204)
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-put
      def edit_issue(issue_id_or_key, payload = {}, options = {})
        put("/issue/#{url_encode(issue_id_or_key)}", body: payload, query: options)
      end

      # Delete an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters (e.g. deleteSubtasks)
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-delete
      def delete_issue(issue_id_or_key, options = {})
        delete("/issue/#{url_encode(issue_id_or_key)}", query: options)
      end

      # Assign an issue to a user
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Assignee payload (e.g. { accountId: "..." })
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-assignee-put
      def assign_issue(issue_id_or_key, payload = {})
        put("/issue/#{url_encode(issue_id_or_key)}/assignee", body: payload)
      end

      # Return a list of transitions for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-transitions-get
      def issue_transitions(issue_id_or_key, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}/transitions", query: options)
      end

      # Perform a transition on an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Transition payload
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-transitions-post
      def transition_issue(issue_id_or_key, payload = {})
        post("/issue/#{url_encode(issue_id_or_key)}/transitions", body: payload)
      end

      # Return paginated changelog for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-changelog-get
      def issue_changelog(issue_id_or_key, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}/changelog", query: options)
      end

      # Return the watchers for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-watchers-get
      def issue_watchers(issue_id_or_key)
        get("/issue/#{url_encode(issue_id_or_key)}/watchers")
      end

      # Add a watcher to an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param account_id [String] The account ID of the user to watch the issue
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-watchers-post
      def add_watcher(issue_id_or_key, account_id)
        post("/issue/#{url_encode(issue_id_or_key)}/watchers", body: account_id)
      end

      # Remove a watcher from an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param account_id [String] The account ID of the user to remove
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-watchers-delete
      def remove_watcher(issue_id_or_key, account_id:)
        delete("/issue/#{url_encode(issue_id_or_key)}/watchers", query: { accountId: account_id })
      end

      # Return vote information for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-votes-get
      def issue_votes(issue_id_or_key)
        get("/issue/#{url_encode(issue_id_or_key)}/votes")
      end

      # Add a vote to an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-votes-post
      def add_vote(issue_id_or_key)
        post("/issue/#{url_encode(issue_id_or_key)}/votes")
      end

      # Remove a vote from an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-votes-delete
      def remove_vote(issue_id_or_key)
        delete("/issue/#{url_encode(issue_id_or_key)}/votes")
      end

      # Return remote links for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-remotelink-get
      def issue_remote_links(issue_id_or_key, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}/remotelink", query: options)
      end

      # Create or updates a remote link for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Remote link payload
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-remotelink-post
      def create_or_update_remote_link(issue_id_or_key, payload = {})
        post("/issue/#{url_encode(issue_id_or_key)}/remotelink", body: payload)
      end

      # Return a single remote link for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param link_id [Integer, String] The ID of the remote link
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-remotelink-linkid-get
      def remote_link(issue_id_or_key, link_id)
        get("/issue/#{url_encode(issue_id_or_key)}/remotelink/#{link_id}")
      end

      # Update a remote link for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param link_id [Integer, String] The ID of the remote link
      # @param payload [Hash] Remote link payload
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issues/#api-rest-api-3-issue-issueidorkey-remotelink-linkid-put
      def update_remote_link(issue_id_or_key, link_id, payload = {})
        put("/issue/#{url_encode(issue_id_or_key)}/remotelink/#{link_id}", body: payload)
      end

      # Delete a remote link from an issue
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
