# frozen_string_literal: true

source "https://rubygems.org"

# Hanami 2.3 Core
gem "hanami", "~> 2.3.0"
gem "hanami-assets", "~> 2.3.0"
gem "hanami-controller", "~> 2.3.0"
gem "hanami-db", "~> 2.3.0"
gem "hanami-router", "~> 2.3.0"
gem "hanami-validations", "~> 2.3.0"
gem "hanami-view", "~> 2.3.0"

# Dry ecosystem
gem "dry-monads", "~> 1.6"
gem "dry-operation", ">= 1.0.1"
gem "dry-types", "~> 1.7"

# Server
gem "puma"
gem "rake"

# Database - PostgreSQL for UUID, JSONB support
gem "pg", "~> 1.5"

# Templating - Liquid for themeable layouts
gem "liquid", "~> 5.5"

# Authentication
gem "bcrypt", "~> 3.1"

# I18n support
gem "i18n", "~> 1.14"

# File uploads (compatible with Rails ActiveStorage pattern)
gem "shrine", "~> 3.6"

# JSON handling
gem "oj", "~> 3.16"

# Search
gem "elasticsearch", "~> 8.0"

# UUID generation
gem "securerandom"

group :development do
  gem "hanami-webconsole", "~> 2.3.0"
end

group :development, :test do
  # Configuration management (YAML-based, multi-environment)
  gem "config"

  # Code quality
  gem "rubocop", "~> 1.68", require: false
  gem "rubocop-performance", "~> 1.22", require: false
  gem "rubocop-rspec", "~> 3.2", require: false
  gem "rubocop-sequel", "~> 0.3", require: false
end

group :cli, :development do
  gem "hanami-reloader", "~> 2.3.0"
end

group :cli, :development, :test do
  gem "hanami-rspec", "~> 2.3.0"
end

group :test do
  # Database
  gem "database_cleaner-sequel"

  # Web integration
  gem "capybara"
  gem "rack-test"

  # Testing utilities
  gem "factory_bot", "~> 6.4"
  gem "faker", "~> 3.4"

  # Code coverage
  gem "simplecov", "~> 0.22", require: false
end
