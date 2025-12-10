# frozen_string_literal: true

module BlogAm
  module Structs
    class Photo < BlogAm::DB::Struct
      def published?
        status == "published" && published_at && published_at <= Time.now
      end

      def draft?
        status == "draft"
      end

      # Get localized content
      def localized_title(locale = I18n.locale.to_s)
        title&.dig(locale) || title&.dig("uk") || title&.values&.first
      end

      def localized_subtitle(locale = I18n.locale.to_s)
        subtitle&.dig(locale) || subtitle&.dig("uk") || subtitle&.values&.first
      end

      def localized_description(locale = I18n.locale.to_s)
        description&.dig(locale) || description&.dig("uk") || description&.values&.first
      end

      def localized_alt_text(locale = I18n.locale.to_s)
        alt_text&.dig(locale) || alt_text&.dig("uk") || alt_text&.values&.first || localized_title(locale)
      end
    end
  end
end
