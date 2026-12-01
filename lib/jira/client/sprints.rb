# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to sprints (Jira Software Cloud API).
    #
    # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/
    module Sprints
      # Create a sprint
      #
      # @param payload [Hash] Sprint payload (name:, originBoardId:, goal:, startDate:, endDate:)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-post
      def create_sprint(payload = {})
        agile_post("/sprint", body: payload)
      end

      # Get a sprint by ID
      #
      # @param sprint_id [Integer] The ID of the sprint
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-sprintid-get
      def sprint(sprint_id)
        agile_get("/sprint/#{sprint_id}")
      end

      # Partially updates a sprint
      #
      # @param sprint_id [Integer] The ID of the sprint
      # @param payload [Hash] Fields to update
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-sprintid-post
      def update_sprint(sprint_id, payload = {})
        agile_post("/sprint/#{sprint_id}", body: payload)
      end

      # Fully updates a sprint (all fields required)
      #
      # @param sprint_id [Integer] The ID of the sprint
      # @param payload [Hash] Full sprint payload
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-sprintid-put
      def replace_sprint(sprint_id, payload = {})
        agile_put("/sprint/#{sprint_id}", body: payload)
      end

      # Delete a sprint
      #
      # @param sprint_id [Integer] The ID of the sprint
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-sprintid-delete
      def delete_sprint(sprint_id)
        agile_delete("/sprint/#{sprint_id}")
      end

      # Get paginated issues for a sprint
      #
      # @param sprint_id [Integer] The ID of the sprint
      # @param options [Hash] Query parameters (startAt:, maxResults:, jql:, fields:)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-sprintid-issue-get
      def sprint_issues(sprint_id, options = {})
        agile_get("/sprint/#{sprint_id}/issue", query: options)
      end

      # Move issues to a sprint
      #
      # @param sprint_id [Integer] The ID of the sprint
      # @param issues [Array<String>] List of issue keys or IDs
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-sprintid-issue-post
      def move_issues_to_sprint(sprint_id, issues:)
        agile_post("/sprint/#{sprint_id}/issue", body: { issues: issues })
      end

      # Get property keys for a sprint
      #
      # @param sprint_id [Integer] The ID of the sprint
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-sprintid-properties-get
      def sprint_property_keys(sprint_id)
        agile_get("/sprint/#{sprint_id}/properties")
      end

      # Get a single sprint property
      #
      # @param sprint_id [Integer] The ID of the sprint
      # @param property_key [String] The property key
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-sprintid-properties-propertykey-get
      def sprint_property(sprint_id, property_key)
        agile_get("/sprint/#{sprint_id}/properties/#{url_encode(property_key)}")
      end

      # Set or updates a sprint property
      #
      # @param sprint_id [Integer] The ID of the sprint
      # @param property_key [String] The property key
      # @param value [Hash] The property value
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-sprintid-properties-propertykey-put
      def set_sprint_property(sprint_id, property_key, value = {})
        agile_put("/sprint/#{sprint_id}/properties/#{url_encode(property_key)}", body: value)
      end

      # Delete a sprint property
      #
      # @param sprint_id [Integer] The ID of the sprint
      # @param property_key [String] The property key
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-sprintid-properties-propertykey-delete
      def delete_sprint_property(sprint_id, property_key)
        agile_delete("/sprint/#{sprint_id}/properties/#{url_encode(property_key)}")
      end

      # Swap the position of a sprint with another sprint
      #
      # @param sprint_id [Integer] The ID of the sprint
      # @param sprint_to_swap_with [Integer] The ID of the sprint to swap with
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/software/rest/api-group-sprint/#api-rest-agile-1-0-sprint-sprintid-swap-post
      def swap_sprint(sprint_id, sprint_to_swap_with:)
        agile_post("/sprint/#{sprint_id}/swap", body: { sprintToSwapWith: sprint_to_swap_with })
      end
    end
  end
end
