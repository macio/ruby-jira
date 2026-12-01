# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to epics (Jira Software Cloud API).
    #
    # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-epic/
    module Epics
      # Return all issues that do not belong to any epic
      #
      # @param options [Hash] Query parameters (startAt:, maxResults:, jql:, fields:, ...)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-epic/#api-rest-agile-1-0-epic-none-issue-get
      def issues_without_epic(options = {})
        agile_get("/epic/none/issue", query: options)
      end

      # Remove issues from their epic (moves them to no epic)
      #
      # @param issues [Array<String>] List of issue keys or IDs
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-epic/#api-rest-agile-1-0-epic-none-issue-post
      def unassign_issues_from_epic(issues:)
        agile_post("/epic/none/issue", body: { issues: issues })
      end

      # Return the epic for the given epic ID or key
      #
      # @param epic_id_or_key [Integer, String] The ID or key of the epic
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-epic/#api-rest-agile-1-0-epic-epicidorkey-get
      def epic(epic_id_or_key)
        agile_get("/epic/#{url_encode(epic_id_or_key)}")
      end

      # Partially updates an epic
      #
      # @param epic_id_or_key [Integer, String] The ID or key of the epic
      # @param payload [Hash] Fields to update (name:, summary:, color:, done:)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-epic/#api-rest-agile-1-0-epic-epicidorkey-post
      def update_epic(epic_id_or_key, payload = {})
        agile_post("/epic/#{url_encode(epic_id_or_key)}", body: payload)
      end

      # Return all issues that belong to the given epic
      #
      # @param epic_id_or_key [Integer, String] The ID or key of the epic
      # @param options [Hash] Query parameters (startAt:, maxResults:, jql:, fields:, ...)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-epic/#api-rest-agile-1-0-epic-epicidorkey-issue-get
      def epic_issues(epic_id_or_key, options = {})
        agile_get("/epic/#{url_encode(epic_id_or_key)}/issue", query: options)
      end

      # Move issues to an epic
      #
      # @param epic_id_or_key [Integer, String] The ID or key of the epic
      # @param issues [Array<String>] List of issue keys or IDs
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-epic/#api-rest-agile-1-0-epic-epicidorkey-issue-post
      def move_issues_to_epic(epic_id_or_key, issues:)
        agile_post("/epic/#{url_encode(epic_id_or_key)}/issue", body: { issues: issues })
      end

      # Rank the epic before or after a given epic
      #
      # @param epic_id_or_key [Integer, String] The ID or key of the epic
      # @param payload [Hash] Rank payload (rankBeforeEpic:, rankAfterEpic:, rankCustomFieldId:)
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-epic/#api-rest-agile-1-0-epic-epicidorkey-rank-put
      def rank_epic(epic_id_or_key, payload = {})
        agile_put("/epic/#{url_encode(epic_id_or_key)}/rank", body: payload)
      end
    end
  end
end
