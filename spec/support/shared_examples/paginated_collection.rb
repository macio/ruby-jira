# frozen_string_literal: true

# Contract of Jira::Pagination::CollectionBehavior, shared by every paginated response class.
#
# The including context provides:
# - first_page: a response with items whose :id are "1" and "2" that has a following page
# - second_page: the last response, with one item whose :id is "3"
# The examples drive pagination through +next_page_fetcher+, which every class supports.
RSpec.shared_examples "a paginated collection" do
  def ids(items)
    items.map { |item| item[:id] }
  end

  before { first_page.next_page_fetcher = ->(_cursor) { second_page } }

  it "delegates array methods to the items" do
    expect(ids(first_page)).to eq(%w[1 2])
  end

  it "wraps hash items in ObjectifiedHash" do
    expect(first_page.first).to be_a(Jira::ObjectifiedHash)
  end

  it "responds to the delegated array methods" do
    expect(first_page).to respond_to(:map)
  end

  it "yields each page in order" do
    expect { |block| first_page.each_page(&block) }.to yield_successive_args(first_page, second_page)
  end

  it "returns an enumerator from #each_page without a block" do
    expect(first_page.each_page).to be_a(Enumerator)
  end

  it "collects the items of every page with #auto_paginate" do
    expect(ids(first_page.auto_paginate)).to eq(%w[1 2 3])
  end

  it "yields each item to the #auto_paginate block" do
    expect { |block| first_page.auto_paginate(&block) }.to yield_control.exactly(3).times
  end

  it "stops at the limit with #paginate_with_limit" do
    expect(ids(first_page.paginate_with_limit(2))).to eq(%w[1 2])
  end

  it "reads pages lazily with #lazy_paginate" do
    expect(first_page.lazy_paginate).to be_a(Enumerator::Lazy)
  end

  it "raises when the next page does not advance" do
    first_page.next_page_fetcher = ->(_cursor) { first_page }

    expect { first_page.auto_paginate }.to raise_error(Jira::Error::Pagination, /did not advance/)
  end

  it "raises when the fetcher returns no page" do
    first_page.next_page_fetcher = ->(_cursor) {}

    expect { first_page.auto_paginate }.to raise_error(Jira::Error::Pagination, /returned nil page/)
  end
end

# Following an absolute +nextPage+ link, whichever API (platform, Agile, OAuth gateway) it points at.
#
# The including context provides:
# - page_linking_to: a lambda that takes a link and returns a response whose next page is that link
# - last_page: the response the client returns for the followed link, with one item whose :id is 2
RSpec.shared_examples "a collection following absolute next-page links" do
  let(:client) { instance_double(Jira::Request, api_request_path: "/rest/api/3") }

  def linking_to(link)
    page_linking_to.call(link).tap { |page| page.client = client }
  end

  it "requests an Agile link under the Agile API path", :aggregate_failures do
    allow(client).to receive(:agile_get).and_return(last_page)

    result = linking_to("https://jira.atlassian.net/rest/agile/1.0/board?startAt=50").next_page

    expect(result).to be(last_page)
    expect(client).to have_received(:agile_get).with("/board?startAt=50")
  end

  it "requests a platform link on the site under the platform API path" do
    allow(client).to receive(:get).and_return(last_page)

    linking_to("https://jira.atlassian.net/rest/api/3/worklog/deleted?since=10").next_page

    expect(client).to have_received(:get).with("/worklog/deleted?since=10")
  end

  it "requests a platform link through an OAuth gateway under the platform API path" do
    allow(client).to receive(:get).and_return(last_page)

    linking_to("https://api.atlassian.com/ex/jira/cloud-1/rest/api/3/project/search?startAt=50").next_page

    expect(client).to have_received(:get).with("/project/search?startAt=50")
  end

  it "collects the items of the linked pages with #auto_paginate" do
    allow(client).to receive(:get).and_return(last_page)

    items = linking_to("https://jira.atlassian.net/rest/api/3/project/search?startAt=50").auto_paginate

    expect(items.map { |item| item[:id] }).to eq([1, 2])
  end
end
