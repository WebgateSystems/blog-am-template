# frozen_string_literal: true

# Provider that sets DATABASE_URL from config gem settings
# This allows us to use YAML configuration instead of .env files
#
# Priority:
# 1. Environment variable DATABASE_URL (if already set)
# 2. Settings.database.url from config gem

Hanami.app.register_provider(:db_config, namespace: true) do
  prepare do
    # Ensure config provider is loaded first
    target.start(:config)
  end

  start do
    # Only set DATABASE_URL if not already set in environment
    if !ENV.fetch("DATABASE_URL", nil) && defined?(AppConfig) && AppConfig.database&.url
      ENV["DATABASE_URL"] = AppConfig.database.url
    end

    # Log the database being used (without credentials)
    if ENV["DATABASE_URL"]
      # Parse and sanitize the URL for logging
      begin
        uri = URI.parse(ENV["DATABASE_URL"])
        sanitized = "#{uri.scheme}://#{uri.host}/#{uri.path.sub("/", "")}"
        Hanami.app["logger"]&.info("Database: #{sanitized}")
      rescue URI::InvalidURIError
        Hanami.app["logger"]&.info("Database URL configured")
      end
    end
  end
end
