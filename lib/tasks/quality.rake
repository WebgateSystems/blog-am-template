# frozen_string_literal: true

namespace :quality do
  desc "Run RuboCop linter"
  task :rubocop do
    sh "bundle exec rubocop"
  end

  desc "Run RuboCop with auto-correct"
  task :rubocop_fix do
    sh "bundle exec rubocop -A"
  end

  desc "Run RuboCop with safe auto-correct only"
  task :rubocop_safe_fix do
    sh "bundle exec rubocop -a"
  end

  desc "Run tests with coverage report"
  task :coverage do
    ENV["COVERAGE"] = "true"
    Rake::Task["spec"].invoke
    puts "\n📊 Coverage report generated in coverage/index.html"
  end

  desc "Run all quality checks (rubocop + tests)"
  task all: [:rubocop, :spec]
end

desc "Run quality checks"
task quality: "quality:all"

desc "Run RuboCop"
task rubocop: "quality:rubocop"

desc "Run RuboCop with auto-correct"
task rubocop_fix: "quality:rubocop_fix"
