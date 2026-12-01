# frozen_string_literal: true

RSpec.describe Jira::Pagination::ProgressGuard do
  subject(:guard) { described_class.new }

  def page(marker, next_page: nil)
    instance_double(Jira::PaginatedResponse, pagination_progress_marker: marker, next_page: next_page)
  end

  it "returns the page that follows the current one" do
    second = page("b")

    expect(guard.next_page!(page("a", next_page: second))).to be(second)
  end

  it "raises when there is no next page" do
    expect { guard.next_page!(page("a")) }.to raise_error(Jira::Error::Pagination, /returned nil page/)
  end

  it "raises when the next page carries the same marker" do
    expect { guard.next_page!(page("a", next_page: page("a"))) }
      .to raise_error(Jira::Error::Pagination, /did not advance from "a"/)
  end

  it "raises when a marker comes back after other pages" do
    guard.next_page!(page("a", next_page: page("b")))

    expect { guard.next_page!(page("a", next_page: page("c"))) }
      .to raise_error(Jira::Error::Pagination, /cursor repeated: "a"/)
  end

  it "does not track pages without a marker" do
    unmarked = page(nil, next_page: page(nil))

    expect { 2.times { guard.next_page!(unmarked) } }.not_to raise_error
  end
end
