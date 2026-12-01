# frozen_string_literal: true

module Jira
  module Pagination
    # Walks from one page to the next and fails when pagination stops advancing, so a server
    # that keeps returning the same cursor cannot make a caller loop forever.
    class ProgressGuard
      def initialize
        @seen_markers = Set.new
      end

      # Fetch the page after +current+
      #
      # @param current [#next_page, #pagination_progress_marker] page to move on from
      # @return [Object] the next page
      # @raise [Jira::Error::Pagination] if the cursor repeats, no page is returned or the page did not advance
      def next_page!(current)
        marker = current.pagination_progress_marker
        remember!(marker)
        page = current.next_page
        raise Error::Pagination, "pagination returned nil page" unless page
        raise Error::Pagination, "pagination did not advance from #{marker.inspect}" if stalled?(page, marker)

        page
      end

      private

      def remember!(marker)
        return unless marker
        return if @seen_markers.add?(marker)

        raise Error::Pagination, "pagination cursor repeated: #{marker.inspect}"
      end

      def stalled?(page, marker)
        marker && page.pagination_progress_marker == marker
      end
    end
  end
end
