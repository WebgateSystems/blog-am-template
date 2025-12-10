# frozen_string_literal: true

module BlogAm
  module Structs
    class Video < BlogAm::DB::Struct
      def published?
        status == "published" && published_at && published_at <= Time.now
      end

      def draft?
        status == "draft"
      end

      def external?
        video_url && !video_url.to_s.empty?
      end

      def youtube?
        video_provider == "youtube"
      end

      def vimeo?
        video_provider == "vimeo"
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

      def duration_formatted
        return unless duration

        hours = duration / 3600
        minutes = (duration % 3600) / 60
        seconds = duration % 60

        if hours.positive?
          format("%d:%02d:%02d", hours, minutes, seconds)
        else
          format("%d:%02d", minutes, seconds)
        end
      end
    end
  end
end
