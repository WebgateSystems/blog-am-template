# frozen_string_literal: true

module BlogAm
  module Structs
    class Tag < BlogAm::DB::Struct
      # Get localized name
      def localized_name(locale = I18n.locale.to_s)
        name&.dig(locale) || name&.dig("uk") || name&.values&.first
      end

      def display_name(locale = I18n.locale.to_s)
        localized_name(locale)
      end
    end
  end
end
