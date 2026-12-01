# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to project permission schemes.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-permission-schemes/
    module ProjectPermissionSchemes
      # Get assigned issue security level scheme for a project
      #
      # @param project_key_or_id [Integer, String] Project ID or key
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-permission-schemes/#api-rest-api-3-project-projectkeyorid-issuesecuritylevelscheme-get
      def issue_security_level_scheme(project_key_or_id, options = {})
        get("/project/#{url_encode(project_key_or_id)}/issuesecuritylevelscheme", query: options)
      end

      # Get assigned permission scheme for a project
      #
      # @param project_key_or_id [Integer, String] Project ID or key
      # @param options [Hash] Query parameters
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-permission-schemes/#api-rest-api-3-project-projectkeyorid-permissionscheme-get
      def permission_scheme(project_key_or_id, options = {})
        get("/project/#{url_encode(project_key_or_id)}/permissionscheme", query: options)
      end

      # Return security levels for a project
      #
      # @param project_key_or_id [Integer, String] Project ID or key
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-permission-schemes/#api-rest-api-3-project-projectkeyorid-securitylevel-get
      def project_security_levels(project_key_or_id)
        get("/project/#{url_encode(project_key_or_id)}/securitylevel")
      end

      # Assign permission scheme to a project
      #
      # @param project_key_or_id [Integer, String] Project ID or key
      # @param scheme_id [Integer] Permission scheme ID
      # @param options [Hash] Additional payload
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-project-permission-schemes/#api-rest-api-3-project-projectkeyorid-permissionscheme-put
      def assign_permission_scheme(project_key_or_id, scheme_id:, options: {})
        body = { id: scheme_id }.merge(options)
        put("/project/#{url_encode(project_key_or_id)}/permissionscheme", body: body)
      end
    end
  end
end
