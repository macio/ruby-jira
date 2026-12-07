# frozen_string_literal: true

require "uri"

module Jira
  # Wrapper for Jira cursor-paginated responses.
  #
  # Endpoints like POST /search/jql return a body of:
  #   { nextPageToken: "token", total: int, <items_key>: [...] }
  # Some Jira APIs use alternative cursor fields:
  #   { nextPageCursor: "cursor", ... } or { cursor: "...", nextPageCursor: "...", last: false, ... }
  # Other APIs use URL-based cursor fields:
  #   { nextPage: "https://...", lastPage: false, ... }
  #
  # The items array key varies by endpoint (e.g. "issues", "worklogs").
  # This class detects it automatically as the first non-metadata Array value.
  #
  # Pagination is driven by a +next_page_fetcher+ proc set by the Request layer,
  # which re-issues the original request with +nextPageToken+ injected.
  class CursorPaginatedResponse
    include Logging
    include Pagination::CollectionBehavior

    # Body keys that carry pagination metadata rather than items, skipped when detecting the items array
    METADATA_KEYS = %i[
      nextPageToken nextPageCursor cursor nextPage total self isLast last lastPage expand warningMessages maxResults
      startAt size
    ].freeze

    # @!attribute [rw] client
    #   Client used to follow +nextPage+ URLs; set by the Request layer
    #   @return [Jira::Request, nil]
    # @!attribute [rw] next_page_fetcher
    #   Callable that re-issues the original request with the given cursor value; set by the Request layer
    #   @return [Proc, nil]
    attr_accessor :client, :next_page_fetcher

    # @!attribute [r] next_page_token
    #   Token for the next page (+nextPageToken+)
    #   @return [String, nil]
    # @!attribute [r] next_page_cursor
    #   Cursor for the next page (+nextPageCursor+, or +cursor+ when the former is absent)
    #   @return [String, nil]
    # @!attribute [r] next_page_url
    #   Absolute URL of the next page (+nextPage+); when present it is followed instead of using a fetcher
    #   @return [String, nil]
    # @!attribute [r] total
    #   Total number of items reported by Jira, 0 when the body has no +total+
    #   @return [Integer]
    attr_reader :next_page_token, :next_page_cursor, :next_page_url, :total

    # Build a response from a parsed JSON body
    #
    # @param body [Hash{Symbol => Object}] response body with symbolized keys
    def initialize(body)
      read_cursors(body)
      @finished = body.values_at(:isLast, :last, :lastPage).include?(true)
      @total = body.fetch(:total, 0).to_i
      items_key, items = detect_items_array(body)
      log "CursorPaginatedResponse: items_key=#{items_key.inspect} count=#{items.length}"
      @array = wrap_items(items)
    end

    # Check whether another page can be fetched
    #
    # False when Jira flagged the response as the last one (+isLast+, +last+ or +lastPage+)
    # or when no token, cursor or URL is present.
    #
    # @return [Boolean]
    def next_page?
      return false if @finished

      !next_page_locator.to_s.empty?
    end

    # @deprecated Use {#next_page?}
    alias has_next_page? next_page?

    # Fetch the following page
    #
    # Follows +nextPage+ when the body carries one, otherwise calls {#next_page_fetcher} with the token or cursor.
    #
    # @return [CursorPaginatedResponse, PaginatedResponse, nil] nil when there is no next page
    # @raise [Jira::Error::Pagination] if neither a client nor a fetcher is set for the needed strategy
    def next_page
      return nil unless next_page?
      return next_page_by_link unless @next_page_url.to_s.empty?

      fetcher = @next_page_fetcher
      raise Error::Pagination, "next_page_fetcher not set on CursorPaginatedResponse" unless fetcher

      fetcher.call(next_page_locator)
    end

    # Name of the request parameter that carries the next-page cursor
    #
    # @return [Symbol, nil] +:nextPageToken+ or +:cursor+; nil when the response is URL-driven or exhausted
    def cursor_parameter_key
      return :nextPageToken unless @next_page_token.to_s.empty?
      return :cursor unless @next_page_cursor.to_s.empty?

      nil
    end

    # Check whether the next page must be requested through {#next_page_fetcher} rather than a +nextPage+ URL
    #
    # @return [Boolean]
    def fetcher_based_pagination?
      @next_page_url.to_s.empty?
    end

    # Identify this page's position so {Pagination::ProgressGuard} can detect a cursor that does not advance
    #
    # @return [String, nil] token, cursor or URL of the next page; nil on the last page
    def pagination_progress_marker
      next_page_locator
    end

    private

    def read_cursors(body)
      @next_page_token = body[:nextPageToken]
      @next_page_cursor = body[:nextPageCursor] || body[:cursor]
      @next_page_url = body[:nextPage]
    end

    def next_page_locator
      return @next_page_token unless @next_page_token.to_s.empty?
      return @next_page_cursor unless @next_page_cursor.to_s.empty?
      return @next_page_url unless @next_page_url.to_s.empty?

      nil
    end

    def next_page_by_link
      raise Error::Pagination, "client not set on CursorPaginatedResponse" unless @client

      get_by_link(@next_page_url.to_s)
    end

    def detect_items_array(body)
      body.each do |key, value|
        next if METADATA_KEYS.include?(key)
        return [key, value] if value.is_a?(Array)
      end
      [nil, []]
    end
  end
end
