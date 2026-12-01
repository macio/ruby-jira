# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to boards (Jira Software Cloud API).
    #
    # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/
    module Boards
      # Return all boards
      #
      # @param options [Hash] Query parameters (startAt:, maxResults:, type:, name:, projectKeyOrId:, ...)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-get
      def boards(options = {})
        agile_get("/board", query: options)
      end

      # Create a new board
      #
      # @param payload [Hash] Board payload (name:, type:, filterId:, location:)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-post
      def create_board(payload = {})
        agile_post("/board", body: payload)
      end

      # Return all boards for the given filter
      #
      # @param filter_id [Integer] The ID of the filter
      # @param options [Hash] Query parameters (startAt:, maxResults:)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-filter-filterid-get
      def boards_for_filter(filter_id, options = {})
        agile_get("/board/filter/#{filter_id}", query: options)
      end

      # Return the board for the given board ID
      #
      # @param board_id [Integer] The ID of the board
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-get
      def board(board_id)
        agile_get("/board/#{board_id}")
      end

      # Delete the board
      #
      # @param board_id [Integer] The ID of the board
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-delete
      def delete_board(board_id)
        agile_delete("/board/#{board_id}")
      end

      # Return all issues in the backlog of the board
      #
      # @param board_id [Integer] The ID of the board
      # @param options [Hash] Query parameters (startAt:, maxResults:, jql:, fields:, ...)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-backlog-get
      def board_backlog(board_id, options = {})
        agile_get("/board/#{board_id}/backlog", query: options)
      end

      # Return the configuration of the board
      #
      # @param board_id [Integer] The ID of the board
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-configuration-get
      def board_configuration(board_id)
        agile_get("/board/#{board_id}/configuration")
      end

      # Return all epics from the board
      #
      # @param board_id [Integer] The ID of the board
      # @param options [Hash] Query parameters (startAt:, maxResults:, done:)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-epic-get
      def board_epics(board_id, options = {})
        agile_get("/board/#{board_id}/epic", query: options)
      end

      # Return all issues that do not belong to any epic on the board
      #
      # @param board_id [Integer] The ID of the board
      # @param options [Hash] Query parameters (startAt:, maxResults:, jql:, fields:, ...)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-epic-none-issue-get
      def board_issues_without_epic(board_id, options = {})
        agile_get("/board/#{board_id}/epic/none/issue", query: options)
      end

      # Return all issues that belong to the given epic on the board
      #
      # @param board_id [Integer] The ID of the board
      # @param epic_id [Integer] The ID of the epic
      # @param options [Hash] Query parameters (startAt:, maxResults:, jql:, fields:, ...)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-epic-epicid-issue-get
      def board_epic_issues(board_id, epic_id, options = {})
        agile_get("/board/#{board_id}/epic/#{epic_id}/issue", query: options)
      end

      # Return the features enabled/disabled for the board
      #
      # @param board_id [Integer] The ID of the board
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-features-get
      def board_features(board_id)
        agile_get("/board/#{board_id}/features")
      end

      # Toggle a feature on or off for the board
      #
      # @param board_id [Integer] The ID of the board
      # @param payload [Hash] Feature toggle payload (feature:, state:)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-features-put
      def toggle_board_feature(board_id, payload = {})
        agile_put("/board/#{board_id}/features", body: payload)
      end

      # Return all issues from the board
      #
      # @param board_id [Integer] The ID of the board
      # @param options [Hash] Query parameters (startAt:, maxResults:, jql:, fields:, ...)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-issue-get
      def board_issues(board_id, options = {})
        agile_get("/board/#{board_id}/issue", query: options)
      end

      # Move issues to the backlog of the board
      #
      # @param board_id [Integer] The ID of the board
      # @param issues [Array<String>] List of issue keys or IDs
      # @return [Jira::ObjectifiedHash, nil] nil on success (HTTP 204); the per-issue results when some fail (HTTP 207)
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-issue-post
      def move_issues_to_board(board_id, issues:)
        agile_post("/board/#{board_id}/issue", body: { issues: issues })
      end

      # Return all projects that are associated with the board
      #
      # @param board_id [Integer] The ID of the board
      # @param options [Hash] Query parameters (startAt:, maxResults:)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-project-get
      def board_projects(board_id, options = {})
        agile_get("/board/#{board_id}/project", query: options)
      end

      # Return all projects that are associated with the board, including all issue types
      #
      # @param board_id [Integer] The ID of the board
      # @param options [Hash] Query parameters (startAt:, maxResults:)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-project-full-get
      def board_projects_full(board_id, options = {})
        agile_get("/board/#{board_id}/project/full", query: options)
      end

      # Return the keys of all properties for the board
      #
      # @param board_id [Integer] The ID of the board
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-properties-get
      def board_property_keys(board_id)
        agile_get("/board/#{board_id}/properties")
      end

      # Return the value of the property with the given key for the board
      #
      # @param board_id [Integer] The ID of the board
      # @param property_key [String] The key of the property
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-properties-propertykey-get
      def board_property(board_id, property_key)
        agile_get("/board/#{board_id}/properties/#{url_encode(property_key)}")
      end

      # Set the value of the property with the given key for the board
      #
      # @param board_id [Integer] The ID of the board
      # @param property_key [String] The key of the property
      # @param value [Hash] The value to set
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-properties-propertykey-put
      def set_board_property(board_id, property_key, value = {})
        agile_put("/board/#{board_id}/properties/#{url_encode(property_key)}", body: value)
      end

      # Delete the property with the given key for the board
      #
      # @param board_id [Integer] The ID of the board
      # @param property_key [String] The key of the property
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-properties-propertykey-delete
      def delete_board_property(board_id, property_key)
        agile_delete("/board/#{board_id}/properties/#{url_encode(property_key)}")
      end

      # Return all quick filters of the board
      #
      # @param board_id [Integer] The ID of the board
      # @param options [Hash] Query parameters (startAt:, maxResults:)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-quickfilter-get
      def board_quick_filters(board_id, options = {})
        agile_get("/board/#{board_id}/quickfilter", query: options)
      end

      # Return the quick filter for the given board and quick filter ID
      #
      # @param board_id [Integer] The ID of the board
      # @param quick_filter_id [Integer] The ID of the quick filter
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-quickfilter-quickfilterid-get
      def board_quick_filter(board_id, quick_filter_id)
        agile_get("/board/#{board_id}/quickfilter/#{quick_filter_id}")
      end

      # Return the board reports
      #
      # @param board_id [Integer] The ID of the board
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-reports-get
      def board_reports(board_id)
        agile_get("/board/#{board_id}/reports")
      end

      # Return all sprints from the board
      #
      # @param board_id [Integer] The ID of the board
      # @param options [Hash] Query parameters (startAt:, maxResults:, state:)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-sprint-get
      def board_sprints(board_id, options = {})
        agile_get("/board/#{board_id}/sprint", query: options)
      end

      # Return all issues in the sprint for the given board
      #
      # @param board_id [Integer] The ID of the board
      # @param sprint_id [Integer] The ID of the sprint
      # @param options [Hash] Query parameters (startAt:, maxResults:, jql:, fields:, ...)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-sprint-sprintid-issue-get
      def board_sprint_issues(board_id, sprint_id, options = {})
        agile_get("/board/#{board_id}/sprint/#{sprint_id}/issue", query: options)
      end

      # Return all versions from the board
      #
      # @param board_id [Integer] The ID of the board
      # @param options [Hash] Query parameters (startAt:, maxResults:, released:)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-board/#api-rest-agile-1-0-board-boardid-version-get
      def board_versions(board_id, options = {})
        agile_get("/board/#{board_id}/version", query: options)
      end
    end
  end
end
