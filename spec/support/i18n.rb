# frozen_string_literal: true

# Configure I18n for tests
RSpec.configure do |config|
  config.before(:suite) do
    # Set available locales to match the application
    I18n.available_locales = [:en, :ua, :ru, :pl]
    I18n.default_locale = :en
  end

  config.around do |example|
    # Reset locale before each test
    I18n.locale = I18n.default_locale
    example.run
    I18n.locale = I18n.default_locale
  end
end
