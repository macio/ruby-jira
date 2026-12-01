# frozen_string_literal: true

require_relative "jira/version"
require_relative "jira/adf"
require_relative "jira/configuration"
require_relative "jira/configuration/environment"
require_relative "jira/logging"
require_relative "jira/error"
require_relative "jira/objectified_hash"
require_relative "jira/pagination/progress_guard"
require_relative "jira/pagination/collection_behavior"
require_relative "jira/pagination/paginated_response"
require_relative "jira/pagination/cursor_paginated_response"
require_relative "jira/request"
require_relative "jira/webhook/event"
require_relative "jira/api"
require_relative "jira/client"

module Jira
  extend Configuration

  # Alias for Jira::Client.new
  #
  # @return [Jira::Client]
  def self.client(options = {})
    Jira::Client.new(options)
  end

  def self.method_missing(method, ...)
    return super unless Jira::Client.public_method_defined?(method)

    facade_client.public_send(method, ...)
  end

  def self.respond_to_missing?(method_name, include_private = false)
    Jira::Client.public_method_defined?(method_name) || super
  end

  # Module-level calls share one client, so OAuth tokens it refreshes are reused by the next call.
  # Configuration setters drop it (see Jira::Configuration).
  def self.facade_client
    @facade_client ||= Jira::Client.new.tap { |client| client.oauth_token_callback = method(:store_oauth_tokens) }
  end
  private_class_method :facade_client

  # Delegate to HTTParty.http_proxy
  def self.http_proxy(address = nil, port = nil, username = nil, password = nil) # rubocop:disable Metrics/ParameterLists
    Jira::Request.http_proxy(address, port, username, password)
  end

  # Returns an unsorted array of available client methods.
  #
  # @return [Array<Symbol>]
  def self.actions
    Jira::Client.actions
  end
end
