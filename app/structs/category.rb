# frozen_string_literal: true

module BlogAm
  module Structs
    class Category < BlogAm::DB::Struct
      # Get localized name
      def localized_name(locale = I18n.locale.to_s)
        name&.dig(locale) || name&.dig("uk") || name&.values&.first
      end

      def localized_description(locale = I18n.locale.to_s)
        description&.dig(locale) || description&.dig("uk") || description&.values&.first
      end

      def root?
        parent_id.nil?
      end
    end
  end
end
