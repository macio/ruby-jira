# frozen_string_literal: true

require "json"

module Jira
  # Parsing of Jira webhook deliveries
  module Webhook
    # Value of `webhookEvent` sent when an issue is created
    ISSUE_CREATED = "jira:issue_created"
    # Value of `webhookEvent` sent when an issue is updated
    ISSUE_UPDATED = "jira:issue_updated"

    # Event types with a dedicated parser. Other events are returned as raw hashes.
    SUPPORTED_EVENTS = [ISSUE_CREATED, ISSUE_UPDATED].freeze

    # A parsed Jira webhook delivery for issue events.
    #
    # Jira posts a JSON body with `webhookEvent`, the `issue`, the acting `user`
    # and, for updates, a `changelog`.
    #
    # @!attribute [r] webhook_event
    #   @return [String] event type, one of {Jira::Webhook::SUPPORTED_EVENTS}
    # @!attribute [r] issue
    #   @return [Hash, nil] issue as sent by Jira
    # @!attribute [r] user
    #   @return [Hash, nil] user who triggered the event
    # @!attribute [r] changelog
    #   @return [Hash, nil] changes made to the issue; sent for updates only
    # @!attribute [r] timestamp
    #   @return [Integer, nil] time of the event in epoch milliseconds
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/webhooks/
    Event = Data.define(:webhook_event, :issue, :user, :changelog, :timestamp) do
      # Parse a webhook body into an Event
      #
      # @param body [String, Hash] Raw JSON body or an already decoded hash
      # @return [Jira::Webhook::Event, Hash] An Event for issue created/updated; the decoded hash otherwise
      # @raise [JSON::ParserError] if a String body is not valid JSON
      def self.parse(body)
        payload = body.is_a?(String) ? JSON.parse(body, symbolize_names: true) : body.transform_keys(&:to_sym)
        return payload unless SUPPORTED_EVENTS.include?(payload[:webhookEvent])

        from_payload(payload)
      end

      # Build an Event from a decoded webhook body, ignoring unknown keys
      #
      # @param payload [Hash{Symbol => Object}] decoded webhook body
      # @return [Jira::Webhook::Event]
      def self.from_payload(payload)
        new(
          webhook_event: payload[:webhookEvent],
          issue:         payload[:issue],
          user:          payload[:user],
          changelog:     payload[:changelog],
          timestamp:     payload[:timestamp]
        )
      end

      # Check whether the event reports a created issue
      #
      # @return [Boolean]
      def created?
        webhook_event == ISSUE_CREATED
      end

      # Check whether the event reports an updated issue
      #
      # @return [Boolean]
      def updated?
        webhook_event == ISSUE_UPDATED
      end
    end
  end
end
