# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to projects.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-projects/
    module Projects
      # Search projects
      #
      # @param options [Hash] Query parameters
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-projects/#api-rest-api-3-project-search-get
      def projects(options = {})
        get("/project/search", query: options)
      end

      # Get a single project
      #
      # @param project_id_or_key [Integer, String] Project ID or key
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-projects/#api-rest-api-3-project-projectidorkey-get
      def project(project_id_or_key, options = {})
        get("/project/#{url_encode(project_id_or_key)}", query: options)
      end

      # Archive a project
      #
      # @param project_id_or_key [Integer, String] Project ID or key
      # @return [nil] HTTP 204, the API returns no body
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-projects/#api-rest-api-3-project-projectidorkey-archive-post
      def archive_project(project_id_or_key)
        post("/project/#{url_encode(project_id_or_key)}/archive")
      end

      # Update a project
      #
      # @param project_id_or_key [Integer, String] Project ID or key
      # @param payload [Hash] Fields to update
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-projects/#api-rest-api-3-project-projectidorkey-put
      def update_project(project_id_or_key, payload = {})
        put("/project/#{url_encode(project_id_or_key)}", body: payload)
      end

      # Delete a project
      #
      # @param project_id_or_key [Integer, String] Project ID or key
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-projects/#api-rest-api-3-project-projectidorkey-delete
      def delete_project(project_id_or_key)
        delete("/project/#{url_encode(project_id_or_key)}")
      end

      # Get all issue types with their statuses for a project
      #
      # @param project_id_or_key [Integer, String] Project ID or key
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-projects/#api-rest-api-3-project-projectidorkey-statuses-get
      def project_statuses(project_id_or_key)
        get("/project/#{url_encode(project_id_or_key)}/statuses")
      end

      # Get the issue type hierarchy for a project
      #
      # @param project_id [Integer, String] Project ID
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-projects/#api-rest-api-3-project-projectid-hierarchy-get
      def project_issue_type_hierarchy(project_id)
        get("/project/#{url_encode(project_id)}/hierarchy")
      end

      # Get the notification scheme for a project
      #
      # @param project_key_or_id [Integer, String] Project key or ID
      # @param options [Hash] Query parameters (e.g. expand:)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-projects/#api-rest-api-3-project-projectkeyorid-notificationscheme-get
      def project_notification_scheme(project_key_or_id, options = {})
        get("/project/#{url_encode(project_key_or_id)}/notificationscheme", query: options)
      end
    end
  end
end
