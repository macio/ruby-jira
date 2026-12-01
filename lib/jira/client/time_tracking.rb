# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to time tracking.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/
    module TimeTracking
      # Returns the time tracking provider that is currently selected
      #
      # @return [Hash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/#api-rest-api-3-configuration-timetracking-get
      def time_tracking_provider
        get("/configuration/timetracking")
      end

      # Selects a time tracking provider
      #
      # @param payload [Hash] Time tracking provider payload
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/#api-rest-api-3-configuration-timetracking-put
      def select_time_tracking_provider(payload = {})
        put("/configuration/timetracking", body: payload)
      end

      # Returns all time tracking providers
      #
      # @return [Array<Hash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/#api-rest-api-3-configuration-timetracking-list-get
      def time_tracking_providers
        get("/configuration/timetracking/list")
      end

      # Returns the time tracking settings
      #
      # @return [Hash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/#api-rest-api-3-configuration-timetracking-options-get
      def time_tracking_settings
        get("/configuration/timetracking/options")
      end

      # Sets the time tracking settings
      #
      # @param payload [Hash] Time tracking settings payload
      # @return [Hash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/#api-rest-api-3-configuration-timetracking-options-put
      def set_time_tracking_settings(payload = {})
        put("/configuration/timetracking/options", body: payload)
      end
    end
  end
end
