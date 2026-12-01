# frozen_string_literal: true

require "logger"
require "stringio"

# Contract of Jira::Logging. The including context provides +loggable+, an object that mixes it in.
RSpec.shared_examples "a loggable" do
  let(:log_output) { StringIO.new }

  it "writes a prefixed debug line to the configured logger" do
    Jira.logger = Logger.new(log_output)

    loggable.log("hello")

    expect(log_output.string).to include("DEBUG").and include("[ruby-jira] hello")
  end

  it "does nothing without a logger" do
    Jira.logger = nil

    expect { loggable.log("hello") }.not_to raise_error
  end
end
