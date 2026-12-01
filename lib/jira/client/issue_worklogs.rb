# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to issue worklogs.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-worklogs/
    module IssueWorklogs
      # Return worklogs for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-worklogs/#api-rest-api-3-issue-issueidorkey-worklog-get
      def issue_worklogs(issue_id_or_key, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}/worklog", query: options)
      end

      # Add a worklog to an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Worklog payload
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-worklogs/#api-rest-api-3-issue-issueidorkey-worklog-post
      def add_worklog(issue_id_or_key, payload = {}, options = {})
        post("/issue/#{url_encode(issue_id_or_key)}/worklog", body: payload, query: options)
      end

      # Bulk deletes worklogs from an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Worklog IDs payload
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-worklogs/#api-rest-api-3-issue-issueidorkey-worklog-delete
      def bulk_delete_worklogs(issue_id_or_key, payload = {})
        delete("/issue/#{url_encode(issue_id_or_key)}/worklog", body: payload)
      end

      # Bulk moves worklogs from an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Move worklogs payload
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-worklogs/#api-rest-api-3-issue-issueidorkey-worklog-move-post
      def bulk_move_worklogs(issue_id_or_key, payload = {})
        post("/issue/#{url_encode(issue_id_or_key)}/worklog/move", body: payload)
      end

      # Return a single worklog for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param worklog_id [Integer, String] The ID of the worklog
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-worklogs/#api-rest-api-3-issue-issueidorkey-worklog-id-get
      def worklog(issue_id_or_key, worklog_id, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}/worklog/#{worklog_id}", query: options)
      end

      # Update a worklog on an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param worklog_id [Integer, String] The ID of the worklog
      # @param payload [Hash] Worklog payload
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-worklogs/#api-rest-api-3-issue-issueidorkey-worklog-id-put
      def update_worklog(issue_id_or_key, worklog_id, payload = {}, options = {})
        put("/issue/#{url_encode(issue_id_or_key)}/worklog/#{worklog_id}", body: payload, query: options)
      end

      # Delete a worklog from an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param worklog_id [Integer, String] The ID of the worklog
      # @param options [Hash] Query parameters
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-worklogs/#api-rest-api-3-issue-issueidorkey-worklog-id-delete
      def delete_worklog(issue_id_or_key, worklog_id, options = {})
        delete("/issue/#{url_encode(issue_id_or_key)}/worklog/#{worklog_id}", query: options)
      end

      # Return IDs of worklogs deleted since a given time
      #
      # @param options [Hash] Query parameters (e.g. since:)
      # @return [Jira::CursorPaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-worklogs/#api-rest-api-3-worklog-deleted-get
      def deleted_worklog_ids(options = {})
        get("/worklog/deleted", query: options)
      end

      # Return worklogs for a list of IDs
      #
      # @param payload [Hash] Worklog IDs payload
      # @param options [Hash] Query parameters
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-worklogs/#api-rest-api-3-worklog-list-post
      def worklogs_for_ids(payload = {}, options = {})
        post("/worklog/list", body: payload, query: options)
      end

      # Return IDs of worklogs updated since a given time
      #
      # @param options [Hash] Query parameters (e.g. since:)
      # @return [Jira::CursorPaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-worklogs/#api-rest-api-3-worklog-updated-get
      def updated_worklog_ids(options = {})
        get("/worklog/updated", query: options)
      end
    end
  end
end
