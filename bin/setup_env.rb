#!/usr/bin/env ruby
# frozen_string_literal: true

# This script sets up environment variables from config gem settings
# It's meant to be required before running Hanami CLI commands
#
# Uses AppConfig instead of Settings to avoid conflict with Hanami::Settings

require "bundler/setup"
require "config"

Config.setup do |config|
  config.const_name = "AppConfig"  # Avoid conflict with Hanami::Settings
  config.use_env = true
  config.env_prefix = "BLOG_AM"
  config.env_separator = "__"
  config.env_converter = :downcase
  config.env_parse_values = true
end

env = ENV.fetch("HANAMI_ENV") { ENV.fetch("RACK_ENV", "development") }
settings_path = File.expand_path("../config", __dir__)

Config.load_and_set_settings(
  Config.setting_files(settings_path, env)
)

# Set DATABASE_URL from config if not already set
unless ENV["DATABASE_URL"]
  if defined?(AppConfig) && AppConfig.respond_to?(:database) && AppConfig.database&.url
    ENV["DATABASE_URL"] = AppConfig.database.url
    $stderr.puts "DATABASE_URL set from config/settings/#{env}.yml" if ENV["DEBUG"]
  end
end

