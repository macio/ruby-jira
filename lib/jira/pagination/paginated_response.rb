# frozen_string_literal: true

require "uri"

module Jira
  # Wrapper for Jira offset-paginated responses.
  #
  # Supports two formats:
  # - Classic: { values: [...], isLast: bool, nextPage: url, startAt: int, maxResults: int, total: int }
  #   (GET /project/search, GET /issue/{key}/changelog, POST /comment/list)
  # - Legacy: { <items_key>: [...], startAt: int, maxResults: int, total: int }
  #   (GET /issue/{key}/comment, GET /issue/{key}/worklog)
  #
  # For legacy format, items key is auto-detected (first non-metadata Array value).
  # When nextPage URL is absent, a next_page_fetcher proc set by the Request layer
  # drives pagination by incrementing startAt.
  class PaginatedResponse
    include Logging
    include Pagination::CollectionBehavior

    # Body keys that carry pagination metadata rather than items, skipped when detecting the items array
    METADATA_KEYS = %i[
      isLast maxResults nextPage self startAt total pageSize nextPageToken expand warningMessages
    ].freeze

    # @!attribute [rw] client
    #   Client used to follow +nextPage+ URLs; set by the Request layer
    #   @return [Jira::Request, nil]
    # @!attribute [rw] next_page_fetcher
    #   Callable that re-issues the original request with the given +startAt+; set by the Request layer
    #   @return [Proc, nil]
    attr_accessor :client, :next_page_fetcher

    # @!attribute [r] total
    #   Total number of items reported by Jira, 0 when the body has no +total+
    #   @return [Integer]
    # @!attribute [r] max_results
    #   Page size from +maxResults+ or +pageSize+, falling back to the number of items on this page
    #   @return [Integer]
    # @!attribute [r] start_at
    #   Zero-based offset of the first item on this page
    #   @return [Integer]
    # @!attribute [r] self_url
    #   URL of this page (+self+), empty string when absent
    #   @return [String]
    attr_reader :total, :max_results, :start_at, :self_url

    # Build a response from a parsed JSON body
    #
    # @param body [Hash{Symbol => Object}] response body with symbolized keys
    def initialize(body)
      @body = body
      items_key, items = detect_items(body)
      log "PaginatedResponse: items_key=#{items_key.inspect} count=#{items.length}"
      @array = wrap_items(items)
      read_position(body, items)
      read_links(body)
    end

    # Check whether this is the last page
    #
    # Uses +isLast+ when Jira sends it, otherwise compares the items seen so far with +total+.
    #
    # @return [Boolean]
    def last_page?
      @is_last == true
    end

    # @deprecated Use {#last_page?}
    alias has_last_page? last_page?

    # Check whether this page starts at offset 0
    #
    # @return [Boolean]
    def first_page?
      @start_at.zero?
    end

    # @deprecated Use {#first_page?}
    alias has_first_page? first_page?

    # Check whether another page can be fetched
    #
    # @return [Boolean] false on the last page, or when there is neither a +nextPage+ URL nor a fetcher
    def next_page?
      !last_page? && (!@next_page.to_s.empty? || !@next_page_fetcher.nil?)
    end

    # @deprecated Use {#next_page?}
    alias has_next_page? next_page?

    # Fetch the following page
    #
    # Follows +nextPage+ when the body carries one, otherwise calls {#next_page_fetcher} with +startAt + maxResults+.
    #
    # @return [PaginatedResponse, CursorPaginatedResponse, nil] nil when there is no next page
    # @raise [Jira::Error::Pagination] if neither a client nor a fetcher is set for the needed strategy
    def next_page
      return nil unless next_page?
      return next_page_by_link unless @next_page.to_s.empty?

      fetcher = @next_page_fetcher
      raise Error::Pagination, "next_page_fetcher not set on PaginatedResponse" unless fetcher

      fetcher.call(@start_at + @max_results)
    end

    # Identify this page's position so {Pagination::ProgressGuard} can detect an offset that does not advance
    #
    # @return [Array(Integer, String)] +startAt+ and the +nextPage+ URL (empty when absent)
    def pagination_progress_marker
      [@start_at, @next_page.to_s]
    end

    # Strip the client's API base path from a link, leaving the path to pass to the client
    #
    # @param link [String] absolute URL, e.g. a +nextPage+ value
    # @return [String] request URI relative to {Jira::Request#api_request_path}
    # @raise [Jira::Error::Pagination] if no client is set
    def client_relative_path(link)
      client = @client
      raise Error::Pagination, "client not set on PaginatedResponse" unless client

      uri = URI.parse(link) #: URI::HTTP
      uri.request_uri.sub(client.api_request_path, "")
    end

    private

    def read_position(body, items)
      @start_at = body.fetch(:startAt, 0).to_i
      @total = body.fetch(:total, 0).to_i
      @max_results = (body[:maxResults] || body[:pageSize] || items.length).to_i
      @is_last = body.key?(:isLast) ? body[:isLast] : (@array.length + @start_at >= @total)
    end

    def read_links(body)
      @next_page = body.fetch(:nextPage, "")
      @self_url = body.fetch(:self, "")
    end

    def next_page_by_link
      raise Error::Pagination, "client not set on PaginatedResponse" unless @client

      get_by_link(@next_page)
    end

    def detect_items(body)
      return [:values, body[:values]] if body.key?(:values)

      body.each { |k, v| return [k, v] if !METADATA_KEYS.include?(k) && v.is_a?(Array) }
      [nil, []]
    end
  end
end
