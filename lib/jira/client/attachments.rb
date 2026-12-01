# frozen_string_literal: true

module Jira
  class Client
    # Defines methods related to issue attachments.
    #
    # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-attachments/
    module Attachments
      # Upload a file as an attachment to an issue
      #
      # @param issue_id_or_key [Integer, String] The ID or key of the issue
      # @param file_path [String] Path to the local file to upload
      # @return [Array<Jira::ObjectifiedHash>]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-attachments/#api-rest-api-3-issue-issueidorkey-attachments-post
      def add_attachment(issue_id_or_key, file_path)
        File.open(file_path, "rb") do |file|
          # Jira blocks multipart uploads without this header (XSRF protection).
          # Required by the addAttachment operation in the OpenAPI spec.
          post(
            "/issue/#{url_encode(issue_id_or_key)}/attachments",
            body:      { file: file },
            multipart: true,
            headers:   { "X-Atlassian-Token" => "no-check" }
          )
        end
      end

      # Return the metadata of an attachment
      #
      # @param id [Integer, String] The ID of the attachment
      # @return [Jira::ObjectifiedHash]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-attachments/#api-rest-api-3-attachment-id-get
      def attachment(id)
        get("/attachment/#{url_encode(id)}")
      end

      # Download the content of an attachment
      #
      # The body is returned as raw bytes, not parsed as JSON.
      #
      # @param id [Integer, String] The ID of the attachment
      # @return [String] Binary content
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-attachments/#api-rest-api-3-attachment-content-id-get
      def attachment_content(id)
        get("/attachment/content/#{url_encode(id)}", parser: ->(body, _format) { body })
      end

      # Delete an attachment
      #
      # @param id [Integer, String] The ID of the attachment
      # @return [nil]
      # @see https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-attachments/#api-rest-api-3-attachment-id-delete
      def delete_attachment(id)
        delete("/attachment/#{url_encode(id)}")
      end
    end
  end
end
