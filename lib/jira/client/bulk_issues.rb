# frozen_string_literal: true

module Jira
  class Client
    # Defines bulk operations on issues.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-bulk-operations/
    module BulkIssues
      # Delete several issues in one asynchronous operation
      #
      # The response contains a task ID of the submitted operation, not the result of the deletion.
      #
      # @param issue_ids_or_keys [Array<String, Integer>] IDs or keys of the issues to delete
      # @param send_notification [Boolean] Whether to send a notification about the deletion
      # @return [Jira::ObjectifiedHash] Submitted operation with the `taskId` key
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-bulk-operations/#api-rest-api-3-bulk-issues-delete-post
      def bulk_delete_issues(issue_ids_or_keys, send_notification: false)
        post(
          "/bulk/issues/delete",
          body: { selectedIssueIdsOrKeys: issue_ids_or_keys.map(&:to_s), sendBulkNotification: send_notification }
        )
      end
    end
  end
end
