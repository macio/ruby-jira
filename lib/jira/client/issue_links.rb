# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to links between issues.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-links/
    module IssueLinks
      # Create a link between two issues
      #
      # The response has an empty body (HTTP 201).
      #
      # @param payload [Hash] Link payload with :type, :inwardIssue, :outwardIssue and optional :comment
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-links/#api-rest-api-3-issuelink-post
      def create_issue_link(payload = {})
        post("/issueLink", body: payload)
      end

      # Return an issue link by ID
      #
      # @param link_id [Integer, String] The ID of the issue link
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-links/#api-rest-api-3-issuelink-linkid-get
      def issue_link(link_id)
        get("/issueLink/#{url_encode(link_id)}")
      end

      # Delete an issue link
      #
      # @param link_id [Integer, String] The ID of the issue link
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-links/#api-rest-api-3-issuelink-linkid-delete
      def delete_issue_link(link_id)
        delete("/issueLink/#{url_encode(link_id)}")
      end

      # Return all issue link types. The items are under the `issueLinkTypes` key.
      #
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-link-types/#api-rest-api-3-issuelinktype-get
      def issue_link_types
        get("/issueLinkType")
      end
    end
  end
end
