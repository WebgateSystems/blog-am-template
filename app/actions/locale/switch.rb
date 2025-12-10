# frozen_string_literal: true

module BlogAm
  module Actions
    module Locale
      class Switch < BlogAm::Action
        AVAILABLE_LOCALES = ["en", "ua", "ru", "pl"].freeze

        def handle(request, response)
          locale = request.params[:locale].to_s

          if AVAILABLE_LOCALES.include?(locale)
            # Store as string to avoid symbol/string mismatch
            request.session[:locale] = locale
            I18n.locale = locale.to_sym
          end

          # Redirect back to referer or home
          referer = request.get_header("HTTP_REFERER") || "/"
          response.redirect_to(referer)
        end
      end
    end
  end
end
