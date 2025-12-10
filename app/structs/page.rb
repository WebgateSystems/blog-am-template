# frozen_string_literal: true

module BlogAm
  module Structs
    class Page < BlogAm::DB::Struct
      def published?
        status == "published"
      end

      # Get localized content
      def localized_title(locale = I18n.locale.to_s)
        title&.dig(locale) || title&.dig("uk") || title&.values&.first
      end

      def localized_content(locale = I18n.locale.to_s)
        content&.dig(locale) || content&.dig("uk") || content&.values&.first
      end

      def localized_meta_description(locale = I18n.locale.to_s)
        meta_description&.dig(locale) || meta_description&.dig("uk") || meta_description&.values&.first
      end

      def localized_menu_title(locale = I18n.locale.to_s)
        menu_title&.dig(locale) || localized_title(locale)
      end
    end
  end
end
