# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to time tracking.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/
    module TimeTracking
      # Return the time tracking provider that is currently selected
      #
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/#api-rest-api-3-configuration-timetracking-get
      def time_tracking_provider
        get("/configuration/timetracking")
      end

      # Select a time tracking provider
      #
      # @param payload [Hash] Time tracking provider payload
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/#api-rest-api-3-configuration-timetracking-put
      def select_time_tracking_provider(payload = {})
        put("/configuration/timetracking", body: payload)
      end

      # Return all time tracking providers
      #
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/#api-rest-api-3-configuration-timetracking-list-get
      def time_tracking_providers
        get("/configuration/timetracking/list")
      end

      # Return the time tracking settings
      #
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/#api-rest-api-3-configuration-timetracking-options-get
      def time_tracking_settings
        get("/configuration/timetracking/options")
      end

      # Set the time tracking settings
      #
      # @param payload [Hash] Time tracking settings payload
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-time-tracking/#api-rest-api-3-configuration-timetracking-options-put
      def set_time_tracking_settings(payload = {})
        put("/configuration/timetracking/options", body: payload)
      end
    end
  end
end
