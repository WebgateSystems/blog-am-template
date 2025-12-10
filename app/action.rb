# auto_register: false
# frozen_string_literal: true

require "hanami/action"
require "dry/monads"

module BlogAm
  class Action < Hanami::Action
    # Provide `Success` and `Failure` for pattern matching on operation results
    include Dry::Monads[:result]

    private

    # Set I18n.locale from session or default and return locale string
    def set_locale_from_session(request)
      session_locale = request.session[:locale].to_s
      locale = session_locale.empty? ? I18n.default_locale.to_s : session_locale

      # Validate locale is available, fallback to default if not
      unless I18n.available_locales.map(&:to_s).include?(locale)
        locale = I18n.default_locale.to_s
        request.session[:locale] = locale
      end

      I18n.locale = locale.to_sym
      locale
    end
  end
end
