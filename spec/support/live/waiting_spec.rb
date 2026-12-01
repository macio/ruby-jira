# frozen_string_literal: true

require_relative "waiting"

RSpec.describe Jira::Live::Waiting do
  subject(:waiter) { Class.new { include Jira::Live::Waiting }.new }

  before { allow(Kernel).to receive(:sleep) }

  it "returns the first truthy value, sleeping between polls", :aggregate_failures do
    answers = [nil, false, "done"]

    expect(waiter.wait_until("the task") { answers.shift }).to eq("done")
    expect(Kernel).to have_received(:sleep).with(2).twice
  end

  it "raises with the description once the timeout has passed" do
    expect { waiter.wait_until("the task", timeout: 0) { nil } }
      .to raise_error(RuntimeError, "Timed out after 0s waiting for the task")
  end
end
