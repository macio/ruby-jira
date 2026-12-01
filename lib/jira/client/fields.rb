# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to fields, issue types, priorities, statuses, resolutions and labels.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-fields/
    module Fields
      # Return all system and custom fields
      #
      # @param options [Hash] Query parameters
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-fields/#api-rest-api-3-field-get
      def fields(options = {})
        get("/field", query: options)
      end

      # Search fields with pagination
      #
      # @param options [Hash] Query parameters (e.g. :query, :type, :startAt, :maxResults)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-fields/#api-rest-api-3-field-search-get
      def field_search(options = {})
        get("/field/search", query: options)
      end

      # Return all issue types
      #
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-types/#api-rest-api-3-issuetype-get
      def issue_types
        get("/issuetype")
      end

      # Return all priorities
      #
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-priorities/#api-rest-api-3-priority-get
      def priorities
        get("/priority")
      end

      # Return all statuses
      #
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-workflow-statuses/#api-rest-api-3-status-get
      def statuses
        get("/status")
      end

      # Return all resolutions
      #
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-resolutions/#api-rest-api-3-resolution-get
      def resolutions
        get("/resolution")
      end

      # Return all labels, paginated
      #
      # @param options [Hash] Query parameters (e.g. :startAt, :maxResults)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-labels/#api-rest-api-3-label-get
      def labels(options = {})
        get("/label", query: options)
      end
    end
  end
end
