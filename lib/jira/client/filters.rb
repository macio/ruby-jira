# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to filters.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-filters/
    module Filters
      # Return the filters owned by or shared with the current user
      #
      # @param options [Hash] Query parameters (e.g. :expand, :includeFavourites)
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-filters/#api-rest-api-3-filter-my-get
      def my_filters(options = {})
        get("/filter/my", query: options)
      end

      # Return a filter by ID
      #
      # @param id [Integer, String] The ID of the filter
      # @param options [Hash] Query parameters (e.g. :expand)
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-filters/#api-rest-api-3-filter-id-get
      def filter(id, options = {})
        get("/filter/#{url_encode(id)}", query: options)
      end

      # Search filters with pagination
      #
      # @param options [Hash] Query parameters (e.g. :filterName, :projectId, :startAt, :maxResults)
      # @return [Jira::PaginatedResponse]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-filters/#api-rest-api-3-filter-search-get
      def filter_search(options = {})
        get("/filter/search", query: options)
      end
    end
  end
end
