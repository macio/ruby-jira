# frozen_string_literal: true

# SimpleCov configuration, loaded automatically by SimpleCov.
# The minimum is enforced only on CI; local partial runs do not fail on coverage.

SimpleCov.configure do
  enable_coverage :branch
  skip "/spec/"
  minimum_coverage(line: 88, branch: 60) if ENV["CI"]
end
