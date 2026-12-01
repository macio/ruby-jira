# frozen_string_literal: true

module Jira
  module Pagination
    # Shared behavior for paginated collection wrappers.
    module CollectionBehavior
      def inspect
        @array.inspect
      end

      def method_missing(name, *, &)
        return @array.public_send(name, *, &) if @array.respond_to?(name)

        super
      end

      def respond_to_missing?(method_name, include_private = false)
        super || @array.respond_to?(method_name, include_private)
      end

      def each_page
        return enum_for(:each_page) unless block_given?

        guard = ProgressGuard.new
        current = self
        loop do
          yield current
          break unless current.next_page?

          current = guard.next_page!(current)
        end
      end

      def lazy_paginate
        to_enum(:each_page).lazy.flat_map(&:to_ary)
      end

      def auto_paginate(&block)
        return lazy_paginate.to_a unless block

        lazy_paginate.each(&block)
      end

      def paginate_with_limit(limit, &block)
        return lazy_paginate.take(limit).to_a unless block

        lazy_paginate.take(limit).each(&block)
      end

      private

      def wrap_items(items)
        items.map { |item| item.is_a?(Hash) ? ObjectifiedHash.new(item) : item }
      end

      # Follows an absolute `nextPage` link under the API its path names (platform or Agile),
      # whether the link points at the site or at the OAuth gateway.
      def get_by_link(link)
        path = URI.parse(link).request_uri
        agile = path.index(Request::UrlBuilder::AGILE_API_PATH)
        return @client.agile_get(path[(agile + Request::UrlBuilder::AGILE_API_PATH.length)..]) if agile

        platform = path.index(Request::UrlBuilder::PLATFORM_API_PATH)
        @client.get(platform ? path[(platform + Request::UrlBuilder::PLATFORM_API_PATH.length)..] : path)
      end
    end
  end
end
