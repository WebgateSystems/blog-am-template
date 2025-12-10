# frozen_string_literal: true

module BlogAm
  module Structs
    class Post < BlogAm::DB::Struct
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

      def localized_lead(locale = I18n.locale.to_s)
        lead&.dig(locale) || lead&.dig("uk") || lead&.values&.first
      end

      def localized_content(locale = I18n.locale.to_s)
        content&.dig(locale) || content&.dig("uk") || content&.values&.first
      end

      def localized_keywords(locale = I18n.locale.to_s)
        keywords&.dig(locale) || keywords&.dig("uk") || keywords&.values&.first
      end
    end
  end
end
