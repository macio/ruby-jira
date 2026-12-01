# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to issue comments.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-comments/
    module IssueComments
      # Return a paginated list of comments specified by a list of comment IDs
      #
      # @param payload [Hash] Payload with comment IDs (e.g. { ids: [1, 2, 3] })
      # @param options [Hash] Query parameters (e.g. expand:)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-comments/#api-rest-api-3-comment-list-post
      def comments_by_ids(payload = {}, options = {})
        post("/comment/list", body: payload, query: options)
      end

      # Return all comments for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param options [Hash] Query parameters (e.g. startAt:, maxResults:, orderBy:, expand:)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-comments/#api-rest-api-3-issue-issueidorkey-comment-get
      def issue_comments(issue_id_or_key, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}/comment", query: options)
      end

      # Add a comment to an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param payload [Hash] Comment payload
      # @param options [Hash] Query parameters (e.g. expand:)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-comments/#api-rest-api-3-issue-issueidorkey-comment-post
      def add_comment(issue_id_or_key, payload = {}, options = {})
        post("/issue/#{url_encode(issue_id_or_key)}/comment", body: payload, query: options)
      end

      # Return a single comment for an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param comment_id [Integer, String] The ID of the comment
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-comments/#api-rest-api-3-issue-issueidorkey-comment-id-get
      def issue_comment(issue_id_or_key, comment_id, options = {})
        get("/issue/#{url_encode(issue_id_or_key)}/comment/#{comment_id}", query: options)
      end

      # Update a comment on an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param comment_id [Integer, String] The ID of the comment
      # @param payload [Hash] Comment payload
      # @param options [Hash] Query parameters (e.g. expand:)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-comments/#api-rest-api-3-issue-issueidorkey-comment-id-put
      def update_comment(issue_id_or_key, comment_id, payload = {}, options = {})
        put("/issue/#{url_encode(issue_id_or_key)}/comment/#{comment_id}", body: payload, query: options)
      end

      # Delete a comment from an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of an issue
      # @param comment_id [Integer, String] The ID of the comment
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-comments/#api-rest-api-3-issue-issueidorkey-comment-id-delete
      def delete_comment(issue_id_or_key, comment_id)
        delete("/issue/#{url_encode(issue_id_or_key)}/comment/#{comment_id}")
      end
    end
  end
end
