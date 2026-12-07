# frozen_string_literal: true

module Jira
  # Wrappers and helpers for following paginated Jira responses
  module Pagination
    # Shared behavior for paginated collection wrappers.
    module CollectionBehavior
      # Show the wrapped items as a plain array
      #
      # @return [String]
      def inspect
        @array.inspect
      end

      # Delegate unknown methods to the wrapped items array
      #
      # @param name [Symbol] method name the array is asked to handle
      # @return [Object] whatever the array method returns
      # @raise [NoMethodError] if the array does not respond to +name+ either
      def method_missing(name, *, &)
        return @array.public_send(name, *, &) if @array.respond_to?(name)

        super
      end

      # Report the methods delegated to the wrapped items array
      #
      # @param method_name [Symbol] method being probed
      # @param include_private [Boolean] whether private methods count
      # @return [Boolean]
      def respond_to_missing?(method_name, include_private = false)
        super || @array.respond_to?(method_name, include_private)
      end

      # Walk this page and every following one, fetching each next page lazily
      #
      # Returns an enumerator when no block is given.
      #
      # @yield [page] each page, starting with the receiver
      # @yieldparam page [PaginatedResponse, CursorPaginatedResponse]
      # @yieldreturn [void]
      # @return [Enumerator, nil] enumerator without a block, nil after iterating with one
      # @raise [Jira::Error::Pagination] if the server stops advancing or a next page cannot be fetched
      def each_page
        return enum_for(:each_page) unless block_given?

        guard = ProgressGuard.new
        current = self #: Pagination::page
        loop do
          yield current
          break unless current.next_page?

          current = guard.next_page!(current)
        end
      end

      # Stream the items of this page and all following pages, fetching pages on demand
      #
      # @return [Enumerator::Lazy]
      # @raise [Jira::Error::Pagination] when iterated, if the server stops advancing
      def lazy_paginate
        to_enum(:each_page).lazy.flat_map(&:to_ary)
      end

      # Collect the items of this page and all following pages
      #
      # Fetches every remaining page. With a block, items are streamed one by one instead of collected.
      #
      # @yield [item] each item across all pages
      # @yieldparam item [Object]
      # @yieldreturn [void]
      # @return [Array<Object>, nil] all items, or nil when a block is given
      # @raise [Jira::Error::Pagination] if the server stops advancing or a next page cannot be fetched
      def auto_paginate(&block)
        return lazy_paginate.to_a unless block

        lazy_paginate.each(&block)
      end

      # Collect at most +limit+ items across pages, fetching only the pages needed
      #
      # With a block, items are streamed one by one instead of collected.
      #
      # @param limit [Integer] maximum number of items to return
      # @yield [item] each item, up to +limit+
      # @yieldparam item [Object]
      # @yieldreturn [void]
      # @return [Array<Object>, nil] up to +limit+ items, or nil when a block is given
      # @raise [Jira::Error::Pagination] if the server stops advancing or a next page cannot be fetched
      def paginate_with_limit(limit, &block)
        return lazy_paginate.take(limit).to_a unless block

        lazy_paginate.take(limit).each(&block)
      end

      private

      def wrap_items(items)
        items.map { |item| item.is_a?(Hash) ? ObjectifiedHash.new(item) : item }
      end

      # Follow an absolute `nextPage` link under the API its path names (platform or Agile),
      # whether the link points at the site or at the OAuth gateway.
      # Callers raise Error::Pagination first when no client is set.
      def get_by_link(link)
        client = @client #: Jira::Request
        uri = URI.parse(link) #: URI::HTTP
        path = uri.request_uri
        agile = path.index(Request::UrlBuilder::AGILE_API_PATH)
        return client.agile_get(path[(agile + Request::UrlBuilder::AGILE_API_PATH.length)..].to_s) if agile

        platform = path.index(Request::UrlBuilder::PLATFORM_API_PATH)
        client.get(platform ? path[(platform + Request::UrlBuilder::PLATFORM_API_PATH.length)..].to_s : path)
      end
    end
  end
end
