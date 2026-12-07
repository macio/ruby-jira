# frozen_string_literal: true

require "bundler/gem_tasks"
require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec)

desc "Run live specs (*_live_spec.rb) against the Jira test instance from .env"
task :live do
  files = Dir["spec/**/*_live_spec.rb"]
  abort "No live specs found" if files.empty?

  sh "bundle", "exec", "rspec", *files
end

namespace :rbs do
  desc "Validate the RBS signatures in sig/"
  task :validate do
    sh "bundle", "exec", "rbs", "-I", "sig", "validate"
  end

  desc "Run the unit specs with RBS::Test checking calls against the signatures"
  task :test do
    env = {
      "RUBYOPT" => "-rrbs/test/setup",
      "RBS_TEST_TARGET" => "Jira::*",
      "RBS_TEST_OPT" => "-I sig",
      "RBS_TEST_DOUBLE_SUITE" => "rspec",
      "RBS_TEST_LOGLEVEL" => "error"
    }
    sh env, "bundle", "exec", "rspec", "--exclude-pattern", "spec/**/*_live_spec.rb"
  end
end

desc "Type check lib/ with Steep"
task :steep do
  sh "bundle", "exec", "steep", "check"
end

require "rubocop/rake_task"

RuboCop::RakeTask.new

task default: %i[spec rubocop steep]
