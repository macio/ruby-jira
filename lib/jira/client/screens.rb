# frozen_string_literal: true

module Jira
  class Client
    # Defines read-only methods related to screens.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-screens/
    module Screens
      # Searches screens with pagination
      #
      # @param options [Hash] Query parameters (e.g. :queryString, :id, :startAt, :maxResults)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-screens/#api-rest-api-3-screens-get
      def screens(options = {})
        get("/screens", query: options)
      end
    end
  end
end
