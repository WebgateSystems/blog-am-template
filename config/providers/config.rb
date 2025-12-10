# frozen_string_literal: true

# Provider for the 'config' gem (YAML-based configuration)
# This loads settings from:
#   - config/settings.yml (base)
#   - config/settings/{environment}.yml (environment-specific)
#   - config/settings.local.yml (local overrides, gitignored)
#
# Uses AppConfig instead of Settings to avoid conflict with Hanami::Settings

Hanami.app.register_provider(:config) do
  prepare do
    require "config"
  end

  start do
    # Only configure if not already configured by bin/setup_env.rb
    unless defined?(AppConfig)
      Config.setup do |config|
        config.const_name = "AppConfig"
        config.use_env = true
        config.env_prefix = "BLOG_AM"
        config.env_separator = "__"
        config.env_converter = :downcase
        config.env_parse_values = true
      end

      Config.load_and_set_settings(
        Config.setting_files(target.root.join("config"), Hanami.env)
      )
    end

    register "config", AppConfig
  end
end
