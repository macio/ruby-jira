# frozen_string_literal: true

RSpec.describe Jira::Request::RetryPolicy do
  subject(:policy) { described_class.new(request: request, rand_proc: rand_proc) }

  let(:request) do
    instance_double(Jira::Request, ratelimit_retries: 3, ratelimit_base_delay: 1.0, ratelimit_max_delay: 3.0)
  end
  let(:rand_proc) { ->(_range) { 1.0 } }
  let(:too_many_requests) { Jira::Error::TooManyRequests.allocate }
  let(:service_unavailable) { Jira::Error::ServiceUnavailable.allocate }

  def response_with(headers = {})
    instance_double(HTTParty::Response, headers: headers)
  end

  describe "#retryable?" do
    def retryable?(error:, method: "get", response: response_with, retries_left: 2)
      policy.retryable?(error: error, method: method, response: response, retries_left: retries_left)
    end

    it "retries an idempotent request on 429" do
      expect(retryable?(error: too_many_requests)).to be(true)
    end

    it "retries a 503 only when the response carries a rate-limit header", :aggregate_failures do
      expect(retryable?(error: service_unavailable)).to be(false)
      expect(retryable?(error: service_unavailable, response: response_with("Retry-After" => "1"))).to be(true)
    end

    it "does not retry non-idempotent methods" do
      expect(retryable?(error: too_many_requests, method: "post")).to be(false)
    end

    it "stops when no retries are left" do
      expect(retryable?(error: too_many_requests, retries_left: 0)).to be(false)
    end
  end

  describe "#wait_seconds" do
    def wait_seconds(headers: {}, retries_left: 3)
      policy.wait_seconds(response: response_with(headers), retries_left: retries_left)
    end

    it "reads Retry-After as seconds" do
      expect(wait_seconds(headers: { "Retry-After" => "5" })).to eq(5.0)
    end

    it "reads Retry-After as an ISO 8601 timestamp" do
      expect(wait_seconds(headers: { "Retry-After" => (Time.now + 30).iso8601 })).to be_between(28.0, 30.0)
    end

    it "reads Retry-After as an HTTP date" do
      expect(wait_seconds(headers: { "Retry-After" => (Time.now + 30).httpdate })).to be_between(28.0, 30.0)
    end

    it "reads a Unix timestamp as the time left until then" do
      expect(wait_seconds(headers: { "X-RateLimit-Reset" => (Time.now + 30).to_i.to_s })).to be_between(28.0, 30.0)
    end

    it "falls back to RateLimit-Reset" do
      expect(wait_seconds(headers: { "RateLimit-Reset" => "4" })).to eq(4.0)
    end

    it "does not wait for a reset time in the past" do
      expect(wait_seconds(headers: { "X-RateLimit-Reset" => (Time.now - 60).iso8601 })).to eq(0.0)
    end

    it "prefers Retry-After over X-RateLimit-Reset" do
      expect(wait_seconds(headers: { "Retry-After" => "2", "X-RateLimit-Reset" => "9" })).to eq(2.0)
    end

    it "backs off exponentially when a header cannot be parsed", :aggregate_failures do
      expect(wait_seconds(headers: { "Retry-After" => "soon" }, retries_left: 3)).to eq(1.0)
      expect(wait_seconds(headers: { "Retry-After" => "soon" }, retries_left: 2)).to eq(2.0)
    end

    it "backs off exponentially without a response" do
      expect(policy.wait_seconds(response: nil, retries_left: 3)).to eq(1.0)
    end

    context "when the jittered backoff exceeds the maximum delay" do
      let(:rand_proc) { ->(_range) { 1.3 } }

      it "caps it at ratelimit_max_delay" do
        expect(wait_seconds(retries_left: 1)).to eq(3.0)
      end
    end

    context "with the default jitter" do
      subject(:policy) { described_class.new(request: request) }

      it "stays within the 0.7 to 1.3 range recommended by Atlassian" do
        expect(wait_seconds(retries_left: 3)).to be_between(0.7, 1.3)
      end
    end
  end
end
