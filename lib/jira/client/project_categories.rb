# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to project categories.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-categories/
    module ProjectCategories
      # Return all project categories
      #
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-categories/#api-rest-api-3-projectcategory-get
      def project_categories
        get("/projectCategory")
      end

      # Create a project category
      #
      # @param payload [Hash] Project category payload
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-categories/#api-rest-api-3-projectcategory-post
      def create_project_category(payload = {})
        post("/projectCategory", body: payload)
      end

      # Return a project category by ID
      #
      # @param id [Integer, String] The ID of the project category
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-categories/#api-rest-api-3-projectcategory-id-get
      def project_category(id)
        get("/projectCategory/#{url_encode(id)}")
      end

      # Update a project category
      #
      # @param id [Integer, String] The ID of the project category
      # @param payload [Hash] Project category payload
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-categories/#api-rest-api-3-projectcategory-id-put
      def update_project_category(id, payload = {})
        put("/projectCategory/#{url_encode(id)}", body: payload)
      end

      # Delete a project category
      #
      # @param id [Integer, String] The ID of the project category
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-categories/#api-rest-api-3-projectcategory-id-delete
      def delete_project_category(id)
        delete("/projectCategory/#{url_encode(id)}")
      end
    end
  end
end
