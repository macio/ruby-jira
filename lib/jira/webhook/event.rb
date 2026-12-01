# frozen_string_literal: true

require "json"

module Jira
  module Webhook
    ISSUE_CREATED = "jira:issue_created"
    ISSUE_UPDATED = "jira:issue_updated"

    # Event types with a dedicated parser. Other events are returned as raw hashes.
    SUPPORTED_EVENTS = [ISSUE_CREATED, ISSUE_UPDATED].freeze

    # A parsed Jira webhook delivery for issue events.
    #
    # Jira posts a JSON body with `webhookEvent`, the `issue`, the acting `user`
    # and, for updates, a `changelog`.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/webhooks/
    Event = Data.define(:webhook_event, :issue, :user, :changelog, :timestamp) do
      # @param body [String, Hash] Raw JSON body or an already decoded hash
      # @return [Jira::Webhook::Event, Hash] An Event for issue created/updated; the decoded hash otherwise
      def self.parse(body)
        payload = body.is_a?(String) ? JSON.parse(body, symbolize_names: true) : body.transform_keys(&:to_sym)
        return payload unless SUPPORTED_EVENTS.include?(payload[:webhookEvent])

        from_payload(payload)
      end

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

      # @return [Boolean]
      def created?
        webhook_event == ISSUE_CREATED
      end

      # @return [Boolean]
      def updated?
        webhook_event == ISSUE_UPDATED
      end
    end
  end
end
