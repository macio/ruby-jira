# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to issue search.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-search/
    module IssueSearch
      # Return issue suggestions for auto-completion based on a query string
      #
      # @param options [Hash] Query parameters (e.g. query:, currentJQL:, currentIssueKey:)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-search/#api-rest-api-3-issue-picker-get
      def issue_picker(options = {})
        get("/issue/picker", query: options)
      end

      # Check whether one or more issues would be returned by a JQL query
      #
      # @param payload [Hash] Payload with JQL queries and issue IDs to match
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-search/#api-rest-api-3-jql-match-post
      def match_issues(payload = {})
        post("/jql/match", body: payload)
      end

      # Return an approximate count of issues matching a JQL query
      #
      # @param payload [Hash] Payload with JQL query (e.g. { jql: "project = EX" })
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-search/#api-rest-api-3-search-approximate-count-post
      def approximate_issue_count(payload = {})
        post("/search/approximate-count", body: payload)
      end

      # Search for issues using JQL with reconciliation (GET)
      #
      # @param options [Hash] Query parameters (e.g. jql:, nextPageToken:, maxResults:, fields:)
      # @return [Jira::CursorPaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-search/#api-rest-api-3-search-jql-get
      def search_issues_jql(options = {})
        get("/search/jql", query: options)
      end

      # Search for issues using JQL with reconciliation (POST)
      #
      # @param payload [Hash] Search payload (e.g. jql:, nextPageToken:, maxResults:, fields:)
      # @return [Jira::CursorPaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-search/#api-rest-api-3-search-jql-post
      def search_issues_jql_post(payload = {})
        post("/search/jql", body: payload)
      end
    end
  end
end
