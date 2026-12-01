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

# Ruby client for the Jira Cloud REST API
#
# The module is both the configuration store (see {Jira::Configuration}) and a facade: any public
# {Jira::Client} method can be called on it directly, using one shared client built from the
# current configuration.
#
# @example Configure once, call the facade
#   Jira.configure { |config| config.endpoint = "https://example.atlassian.net" }
#   Jira.myself
module Jira
  extend Configuration

  # Alias for Jira::Client.new
  #
  # @param options [Hash] overrides for the module-level configuration, keyed by
  #   {Jira::Configuration::VALID_OPTIONS_KEYS}
  # @return [Jira::Client]
  # @raise [Jira::Error::MissingCredentials] if no endpoint is configured
  def self.client(options = {})
    Jira::Client.new(options)
  end

  # Forward a {Jira::Client} method to the shared facade client
  #
  # @param method [Symbol] name of a public {Jira::Client} instance method
  # @return [Object] whatever the client method returns
  # @raise [NoMethodError] if the client has no such public method
  def self.method_missing(method, ...)
    return super unless Jira::Client.public_method_defined?(method)

    facade_client.public_send(method, ...)
  end

  # Report whether a method is forwarded to {Jira::Client}
  #
  # @param method_name [Symbol] method being probed
  # @param include_private [Boolean] whether private methods count (ignored for forwarded methods)
  # @return [Boolean]
  def self.respond_to_missing?(method_name, include_private = false)
    Jira::Client.public_method_defined?(method_name) || super
  end

  # Module-level calls share one client, so OAuth tokens it refreshes are reused by the next call.
  # Configuration setters drop it (see Jira::Configuration).
  def self.facade_client
    @facade_client ||= Jira::Client.new.tap { |client| client.oauth_token_callback = method(:store_oauth_tokens) }
  end
  private_class_method :facade_client

  # Delegate to HTTParty.http_proxy(address, port, username, password)
  def self.http_proxy(...)
    Jira::Request.http_proxy(...)
  end

  # Returns an unsorted array of available client methods.
  #
  # @return [Array<Symbol>]
  def self.actions
    Jira::Client.actions
  end
end
