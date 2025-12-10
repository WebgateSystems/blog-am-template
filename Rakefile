# frozen_string_literal: true

# Load database URL from config BEFORE Hanami loads
# This ensures DATABASE_URL is available for Hanami CLI commands
unless ENV["DATABASE_URL"]
  require "config"

  Config.setup do |config|
    config.const_name = "AppConfig"
    config.use_env = true
    config.env_prefix = "BLOG_AM"
    config.env_separator = "__"
    config.env_converter = :downcase
    config.env_parse_values = true
  end

  env = ENV.fetch("HANAMI_ENV", "development")
  Config.load_and_set_settings(
    Config.setting_files(File.join(__dir__, "config"), env)
  )

  ENV["DATABASE_URL"] = AppConfig.database.url if defined?(AppConfig) && AppConfig.database&.url
end

require "hanami/rake_tasks"

# Add your custom rake tasks to the lib/tasks directory
Rake.add_rakelib "lib/tasks"
