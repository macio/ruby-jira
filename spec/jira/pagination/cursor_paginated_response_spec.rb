# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jira::CursorPaginatedResponse do
  subject(:response) { described_class.new(body) }

  let(:body) do
    {
      nextPageToken: "token-abc",
      total:         50,
      issues:        [
        { id: "1", key: "TEST-1" },
        { id: "2", key: "TEST-2" }
      ]
    }
  end

  describe "initialization" do
    it "exposes next_page_token and total" do
      expect(response.next_page_token).to eq("token-abc")
      expect(response.total).to eq(50)
    end

    it "detects the items array (issues)" do
      expect(response.to_ary.length).to eq(2)
    end

    it "wraps hash items in ObjectifiedHash" do
      expect(response.first).to be_a(Jira::ObjectifiedHash)
      expect(response.first.key).to eq("TEST-1")
    end
  end

  describe "pagination status" do
    it "reports next page when token is present" do
      expect(response.next_page?).to be(true)
      expect(response.has_next_page?).to be(true)
    end

    it "reports no next page when token is absent" do
      r = described_class.new({ nextPageToken: nil, issues: [] })
      expect(r.next_page?).to be(false)
    end
  end

  describe "#next_page" do
    it "raises when fetcher is not set" do
      expect { response.next_page }.to raise_error(Jira::Error::Pagination, /next_page_fetcher/)
    end

    it "calls the fetcher with the token" do
      next_page = instance_double(described_class)
      fetcher = instance_double(Proc)
      allow(fetcher).to receive(:call).with("token-abc").and_return(next_page)
      response.next_page_fetcher = fetcher

      expect(response.next_page).to eq(next_page)
    end
  end

  describe "body with no array field" do
    it "defaults items to empty array" do
      r = described_class.new({ nextPageToken: "x", total: 0 })
      expect(r.to_ary).to eq([])
    end
  end

  it_behaves_like "a paginated collection" do
    let(:first_page) { described_class.new({ nextPageToken: "token-abc", issues: [{ id: "1" }, { id: "2" }] }) }
    let(:second_page) { described_class.new({ issues: [{ id: "3" }] }) }
  end

  it_behaves_like "a collection following absolute next-page links" do
    let(:page_linking_to) do
      ->(link) { described_class.new({ lastPage: false, nextPage: link, values: [{ id: 1 }] }) }
    end
    let(:last_page) { described_class.new({ lastPage: true, values: [{ id: 2 }] }) }
  end

  it_behaves_like "a loggable" do
    let(:loggable) { described_class.new({ issues: [] }) }
  end
end
