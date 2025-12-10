# frozen_string_literal: true

module BlogAm
  class Settings < Hanami::Settings
    # Settings are loaded from config/settings*.yml via the 'config' gem
    # Access them via Settings object (e.g., Settings.database.url)
    #
    # This Hanami::Settings class is kept minimal - most configuration
    # is in YAML files for better multi-environment support.
    #
    # The 'config' gem provides:
    #   - config/settings.yml (base)
    #   - config/settings/development.yml
    #   - config/settings/test.yml
    #   - config/settings/production.yml
    #   - config/settings.local.yml (gitignored, local overrides)
  end
end
