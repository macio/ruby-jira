# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jira::PaginatedResponse do
  subject(:paginated_response) { described_class.new(hash) }

  let(:hash) do
    {
      isLast:     true,
      maxResults: 100,
      nextPage:   "https://jira.atlassian.net/rest/api/3/project/search",
      self:       "https://jira.atlassian.net/rest/api/3/project/search",
      startAt:    0,
      total:      1,
      values:     [1, 2, 3, 4]
    }
  end

  describe "initialization" do
    it "sets basic attributes", :aggregate_failures do
      expect(paginated_response.total).to eq(1)
      expect(paginated_response.max_results).to eq(100)
      expect(paginated_response.start_at).to eq(0)
      expect(paginated_response.to_ary).to eq([1, 2, 3, 4])
    end

    it "detects items from non-:values key", :aggregate_failures do
      response = described_class.new({ issues: [{ key: "ED-1" }], startAt: 0, maxResults: 50, total: 1 })
      expect(response.first[:key]).to eq("ED-1")
      expect(response.total).to eq(1)
    end

    it "computes isLast when not present in body", :aggregate_failures do
      # 1 item, startAt 0, total 1 → last page
      response = described_class.new({ issues: [1], startAt: 0, maxResults: 50, total: 1 })
      expect(response.last_page?).to be(true)

      # 1 item, startAt 0, total 2 → not last page
      response2 = described_class.new({ issues: [1], startAt: 0, maxResults: 1, total: 2 })
      expect(response2.last_page?).to be(false)
    end
  end

  describe "pagination status methods" do
    it "returns first and last page status" do
      expect(paginated_response.first_page?).to be(true)
      expect(paginated_response.last_page?).to be(true)
      expect(paginated_response.next_page?).to be(false)
    end

    it "keeps the deprecated has_*_page? aliases", :aggregate_failures do
      expect(paginated_response.has_first_page?).to eq(paginated_response.first_page?)
      expect(paginated_response.has_last_page?).to eq(paginated_response.last_page?)
      expect(paginated_response.has_next_page?).to eq(paginated_response.next_page?)
    end
  end

  describe "fetcher-based pagination (startAt without nextPage URL)" do
    let(:first_hash) { { issues: [{ key: "ED-1" }], startAt: 0, maxResults: 1, total: 2 } }
    let(:second_hash) { { issues: [{ key: "ED-2" }], startAt: 1, maxResults: 1, total: 2 } }
    let(:first_page) { described_class.new(first_hash) }
    let(:second_page) { described_class.new(second_hash) }

    before do
      first_page.next_page_fetcher = ->(start_at) { start_at == 1 ? second_page : nil }
    end

    it "next_page? is true when not last page and fetcher is set" do
      expect(first_page.next_page?).to be(true)
    end

    it "next_page? is false when last page" do
      expect(second_page.next_page?).to be(false)
    end

    it "next_page calls fetcher with start_at + max_results" do
      expect(first_page.next_page).to eq(second_page)
    end
  end

  it_behaves_like "a paginated collection" do
    let(:first_page) do
      described_class.new({ issues: [{ id: "1" }, { id: "2" }], startAt: 0, maxResults: 2, total: 3 })
    end
    let(:second_page) { described_class.new({ issues: [{ id: "3" }], startAt: 2, maxResults: 2, total: 3 }) }
  end

  it_behaves_like "a collection following absolute next-page links" do
    let(:page_linking_to) do
      lambda do |link|
        described_class.new({ values: [{ id: 1 }], startAt: 0, maxResults: 50, isLast: false, nextPage: link })
      end
    end
    let(:last_page) { described_class.new({ values: [{ id: 2 }], startAt: 50, maxResults: 50, isLast: true }) }
  end

  it_behaves_like "a loggable" do
    let(:loggable) { described_class.new({ values: [] }) }
  end

  describe "#client_relative_path" do
    it "removes api base path from pagination link" do
      mock_client = instance_double(Jira::Request, api_request_path: "/rest/api/3")
      paginated_response.client = mock_client

      result = paginated_response.client_relative_path("https://jira.atlassian.net/rest/api/3/project/search?startAt=50")

      expect(result).to eq("/project/search?startAt=50")
    end

    it "raises Jira::Error::Pagination when no client is set" do
      expect { paginated_response.client_relative_path("https://jira.atlassian.net/rest/api/3/project/search") }
        .to raise_error(Jira::Error::Pagination, /client not set/)
    end
  end
end
