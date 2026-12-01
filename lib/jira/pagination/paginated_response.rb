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

    METADATA_KEYS = %i[
      isLast maxResults nextPage self startAt total pageSize nextPageToken expand warningMessages
    ].freeze

    attr_accessor :client, :next_page_fetcher
    attr_reader :total, :max_results, :start_at, :self_url

    def initialize(body)
      @body = body
      items_key, items = detect_items(body)
      log "PaginatedResponse: items_key=#{items_key.inspect} count=#{items.length}"
      @array = wrap_items(items)
      read_position(body, items)
      read_links(body)
    end

    def last_page?
      @is_last == true
    end

    # @deprecated Use {#last_page?}
    alias has_last_page? last_page?

    def first_page?
      @start_at.zero?
    end

    # @deprecated Use {#first_page?}
    alias has_first_page? first_page?

    def next_page?
      !last_page? && (!@next_page.to_s.empty? || !@next_page_fetcher.nil?)
    end

    # @deprecated Use {#next_page?}
    alias has_next_page? next_page?

    def next_page
      return nil unless next_page?
      return next_page_by_link unless @next_page.to_s.empty?
      raise Error::Pagination, "next_page_fetcher not set on PaginatedResponse" unless @next_page_fetcher

      @next_page_fetcher.call(@start_at + @max_results)
    end

    def pagination_progress_marker
      [@start_at, @next_page.to_s]
    end

    def client_relative_path(link)
      client_endpoint_path = @client.api_request_path
      URI.parse(link).request_uri.sub(client_endpoint_path, "")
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
