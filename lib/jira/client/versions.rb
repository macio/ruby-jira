# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to project versions.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-versions/
    module Versions
      # Create a version
      #
      # @param payload [Hash] Version payload (e.g. :name, :project or :projectId)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-versions/#api-rest-api-3-version-post
      def create_version(payload = {})
        post("/version", body: payload)
      end

      # Return a version by ID
      #
      # @param id [Integer, String] The ID of the version
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-versions/#api-rest-api-3-version-id-get
      def version(id)
        get("/version/#{url_encode(id)}")
      end

      # Update a version
      #
      # @param id [Integer, String] The ID of the version
      # @param payload [Hash] Fields to update (e.g. :name, :released, :releaseDate)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-versions/#api-rest-api-3-version-id-put
      def update_version(id, payload = {})
        put("/version/#{url_encode(id)}", body: payload)
      end

      # Delete a version
      #
      # @param id [Integer, String] The ID of the version
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-versions/#api-rest-api-3-version-id-delete
      def delete_version(id)
        delete("/version/#{url_encode(id)}")
      end

      # Return all versions of a project
      #
      # @param project_id_or_key [Integer, String] The ID or key of the project
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-versions/#api-rest-api-3-project-projectidorkey-versions-get
      def project_versions(project_id_or_key)
        get("/project/#{url_encode(project_id_or_key)}/versions")
      end
    end
  end
end
