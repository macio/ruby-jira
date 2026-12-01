# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to project components.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-components/
    module Components
      # Create a component
      #
      # @param payload [Hash] Component payload (e.g. :name, :project or :projectId)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-components/#api-rest-api-3-component-post
      def create_component(payload = {})
        post("/component", body: payload)
      end

      # Return a component by ID
      #
      # @param id [Integer, String] The ID of the component
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-components/#api-rest-api-3-component-id-get
      def component(id)
        get("/component/#{url_encode(id)}")
      end

      # Update a component
      #
      # @param id [Integer, String] The ID of the component
      # @param payload [Hash] Fields to update (e.g. :name, :description)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-components/#api-rest-api-3-component-id-put
      def update_component(id, payload = {})
        put("/component/#{url_encode(id)}", body: payload)
      end

      # Delete a component
      #
      # @param id [Integer, String] The ID of the component
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-components/#api-rest-api-3-component-id-delete
      def delete_component(id)
        delete("/component/#{url_encode(id)}")
      end

      # Return all components of a project
      #
      # @param project_id_or_key [Integer, String] The ID or key of the project
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-components/#api-rest-api-3-project-projectidorkey-components-get
      def project_components(project_id_or_key)
        get("/project/#{url_encode(project_id_or_key)}/components")
      end
    end
  end
end
