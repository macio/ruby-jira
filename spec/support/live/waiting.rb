# frozen_string_literal: true

module Jira
  module Live
    # Polling for asynchronous Jira work (bulk tasks, indexing) that has no callback to wait on.
    module Waiting
      # Poll the block until it returns something truthy
      #
      # @param description [String] what is awaited, used in the timeout message
      # @param timeout [Numeric] seconds to wait before giving up
      # @param interval [Numeric] seconds to sleep between polls
      # @yieldreturn [Object, nil] the value to return, or nil/false to poll again
      # @return [Object] the first truthy value the block returned
      # @raise [RuntimeError] if the block is still falsy after +timeout+ seconds
      def wait_until(description, timeout: 60, interval: 2)
        deadline = monotonic_now + timeout
        loop do
          value = yield
          return value if value
          raise "Timed out after #{timeout}s waiting for #{description}" if monotonic_now >= deadline

          Kernel.sleep(interval)
        end
      end

      private

      def monotonic_now
        Process.clock_gettime(Process::CLOCK_MONOTONIC)
      end
    end
  end
end
