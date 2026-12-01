# frozen_string_literal: true

module Jira
  # Entry point to the Jira REST API; each API group is a mixin module in client/
  #
  # @example
  #   client = Jira::Client.new(endpoint: "https://example.atlassian.net", email: "me@example.com", api_token: "...")
  #   client.myself
  class Client < API
    require_relative "client/agile_issues"
    require_relative "client/attachments"
    require_relative "client/audit_records"
    require_relative "client/boards"
    require_relative "client/bulk_issues"
    require_relative "client/components"
    require_relative "client/epics"
    require_relative "client/fields"
    require_relative "client/filters"
    require_relative "client/groups"
    require_relative "client/issue_changelogs"
    require_relative "client/issue_comments"
    require_relative "client/issue_links"
    require_relative "client/issue_search"
    require_relative "client/issue_worklogs"
    require_relative "client/issues"
    require_relative "client/metadata"
    require_relative "client/project_categories"
    require_relative "client/project_permission_schemes"
    require_relative "client/project_properties"
    require_relative "client/project_roles"
    require_relative "client/projects"
    require_relative "client/screens"
    require_relative "client/sprints"
    require_relative "client/time_tracking"
    require_relative "client/users"
    require_relative "client/versions"
    require_relative "client/workflows"

    # API modules mixed into the client; the single source of truth for {.actions}.
    COMPONENTS = [
      AgileIssues,
      Attachments,
      AuditRecords,
      Boards,
      BulkIssues,
      Components,
      Epics,
      Fields,
      Filters,
      Groups,
      IssueChangelogs,
      IssueComments,
      IssueLinks,
      IssueSearch,
      IssueWorklogs,
      Issues,
      Metadata,
      ProjectCategories,
      ProjectPermissionSchemes,
      ProjectProperties,
      ProjectRoles,
      Projects,
      Screens,
      Sprints,
      TimeTracking,
      Users,
      Versions,
      Workflows
    ].freeze

    COMPONENTS.each { |component| include component }

    # Number of trailing characters left readable when a secret is masked in #inspect
    SECRET_VISIBLE_CHARS = 4
    # Character that replaces the hidden part of a secret in #inspect
    SECRET_MASK = "*"

    # Names of the API methods the client offers, without configuration accessors and HTTP helpers
    #
    # @return [Array<Symbol>] unsorted
    def self.actions
      COMPONENTS.flat_map(&:public_instance_methods)
    end

    # Text representation of the client, masking auth secrets.
    #
    # @return [String]
    def inspect
      inspected = super
      inspected = redact_secret(inspected, :api_token, @api_token) if @api_token
      inspected = redact_secret(inspected, :oauth_access_token, @oauth_access_token) if @oauth_access_token
      inspected = redact_secret(inspected, :oauth_client_secret, @oauth_client_secret) if @oauth_client_secret
      inspected = redact_secret(inspected, :oauth_refresh_token, @oauth_refresh_token) if @oauth_refresh_token
      inspected
    end

    # Percent-encode every byte except the RFC 3986 unreserved characters (A-Z a-z 0-9 - . _ ~)
    #
    # Applied to path segments such as issue keys; unlike CGI.escape it encodes a space as %20, not +.
    #
    # @param url [#to_s] value to encode; converted with to_s
    # @return [String] ASCII-only encoded string, with multibyte characters encoded byte by byte
    def url_encode(url)
      url.to_s.b.gsub(/[^a-zA-Z0-9_\-.~]/n) { |match| format("%%%02X", match.unpack1("C")) }
    end

    private

    def redact_secret(inspected, key, secret)
      redacted = mask_secret(secret)
      inspected.sub %(@#{key}="#{secret}"), %(@#{key}="#{redacted}")
    end

    def mask_secret(token)
      return SECRET_MASK * SECRET_VISIBLE_CHARS if token.size <= SECRET_VISIBLE_CHARS

      "#{SECRET_MASK * (token.size - SECRET_VISIBLE_CHARS)}#{token[-SECRET_VISIBLE_CHARS..]}"
    end
  end
end
