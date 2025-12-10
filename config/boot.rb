# frozen_string_literal: true

# Boot file - loads configuration before Hanami
# This ensures DATABASE_URL is available when Hanami boots
#
# Uses AppConfig instead of Settings to avoid conflict with Hanami::Settings

require "bundler/setup"

# Load the config gem and settings BEFORE Hanami
require "config"

Config.setup do |config|
  config.const_name = "AppConfig"
  config.use_env = true
  config.env_prefix = "BLOG_AM"
  config.env_separator = "__"
  config.env_converter = :downcase
  config.env_parse_values = true
end

# Determine environment
env = ENV.fetch("HANAMI_ENV") { ENV.fetch("RACK_ENV", "development") }

# Load settings files
settings_path = File.expand_path(".", __dir__)
Config.load_and_set_settings(
  Config.setting_files(settings_path, env)
)

# Set DATABASE_URL from config if not already set
if !ENV.fetch("DATABASE_URL", nil) && defined?(AppConfig) && AppConfig.respond_to?(:database) && AppConfig.database&.url
  ENV["DATABASE_URL"] = AppConfig.database.url
end

# Now require Hanami
require "hanami/boot"
