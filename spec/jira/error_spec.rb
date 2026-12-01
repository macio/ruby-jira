# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jira::Error::ResponseError do
  let(:request_double) do
    instance_double(HTTParty::Request, base_uri: "https://jira.atlassian.net/api/v3", path: "/foo")
  end

  let(:payload_class) do
    Struct.new(:message, :error_description, :error, :embed_entity, :password, keyword_init: true)
  end

  def response_with(code: 400, parsed_response: nil, body: "", headers: {})
    instance_double(
      HTTParty::Response,
      code:            code,
      parsed_response: parsed_response,
      body:            body,
      headers:         headers,
      request:         request_double,
      to_s:            body
    )
  end

  def message_for(status, text)
    "Server responded with code #{status}, message: #{text}. Request URI: https://jira.atlassian.net/api/v3/foo"
  end

  describe "#message" do
    {
      "prefers message over error_description and error" =>
        [401, { message: "Displayed message", error_description: "hidden", error: "hidden" }, "Displayed message"],
      "falls back to error_description when message is missing" =>
        [404, { error_description: "Displayed error_description", error: "hidden" }, "Displayed error_description"],
      "falls back to error when it is the only key" =>
        [401, { error: "Displayed error" }, "Displayed error"],
      "formats nested hash fields sorted by key" =>
        [500, { embed_entity: { foo: ["bar"], sna: ["fu"] }, password: ["too short"] },
         "'embed_entity' (foo: bar) (sna: fu), 'password' too short"],
      "joins an array of messages with a space" =>
        [403, ["First message.", "Second message."], "First message. Second message."],
      "formats a hash nested under message" =>
        [400, { message: { error: "Spam detected" } }, "'error' Spam detected"]
    }.each do |description, (status, payload, text)|
      it description do
        parsed = payload.is_a?(Hash) ? payload_class.new(**payload) : payload

        expect(described_class.new(response_with(code: status, parsed_response: parsed)).message)
          .to eq(message_for(status, text))
      end
    end

    it "uses the plain text body for a text/plain response" do
      response = response_with(
        code:            429,
        body:            "Retry text",
        parsed_response: { message: "Retry hash" },
        headers:         { "content-type" => "text/plain" }
      )

      expect(described_class.new(response).message).to eq(message_for(429, "Retry text"))
    end

    it "uses the parsed message for a JSON response" do
      response = response_with(
        code:            429,
        body:            "Retry later",
        parsed_response: { message: "Retry hash" },
        headers:         { "content-type" => "application/json" }
      )

      expect(described_class.new(response).message).to eq(message_for(429, "Retry hash"))
    end

    it "falls back to the raw body when the body cannot be parsed" do
      response = response_with(code: 429, body: "Retry text", headers: { "content-type" => "application/json" })
      allow(response).to receive(:parsed_response).and_raise(Jira::Error::Parsing)

      expect(described_class.new(response).message).to eq(message_for(429, "Retry text"))
    end
  end

  describe "#error_code" do
    it "returns the value when available" do
      response_class = Struct.new(:code, :parsed_response, :request, :body, :headers, :error_code) do
        def to_s = body.to_s
      end
      headers = { "content-type" => "application/json" }
      response = response_class.new(400, { message: "Retry hash" }, request_double, "Retry later", headers, "conflict")

      expect(described_class.new(response).error_code).to eq "conflict"
    end

    it "returns an empty string when the response has none" do
      response = response_with(parsed_response: { message: "Retry hash" }, body: "Retry later")

      expect(described_class.new(response).error_code).to eq ""
    end
  end

  describe "Gone (HTTP 410)" do
    let(:gone_response) { response_with(code: 410, parsed_response: { errorMessages: ["removed"] }) }

    it "is mapped from status 410" do
      expect(Jira::Error.klass(gone_response)).to eq(Jira::Error::Gone)
    end

    it "points the user to search_issues_jql" do
      expect(Jira::Error::Gone.new(gone_response).message).to include("search_issues_jql")
    end
  end
end
