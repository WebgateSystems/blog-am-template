# frozen_string_literal: true

# SimpleCov must be started before any application code is loaded
require "simplecov"
SimpleCov.start do
  add_filter "/spec/"
  add_filter "/config/"
  add_filter "/db/"
  add_filter "/themes/"

  add_group "Actions", "app/actions"
  add_group "Repos", "app/repos"
  add_group "Services", "app/services"
  add_group "Relations", "app/relations"
  add_group "Structs", "app/structs"

  # Set minimum coverage threshold only in CI
  if ENV["CI"]
    minimum_coverage 60
    minimum_coverage_by_file 40
  end

  # Enable branch coverage (Ruby 2.5+)
  enable_coverage :branch

  # Refuse to merge results older than 1 hour
  merge_timeout 3600
end

require "pathname"
SPEC_ROOT = Pathname(__dir__).realpath.freeze

ENV["HANAMI_ENV"] ||= "test"

# Set DATABASE_URL for test environment before Hanami loads
ENV["DATABASE_URL"] ||= "postgres://localhost/blog_am_test"

require "hanami/prepare"

SPEC_ROOT.glob("support/**/*.rb").each { |f| require f }
