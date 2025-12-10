# frozen_string_literal: true

module BlogAm
  module Structs
    class Partner < BlogAm::DB::Struct
      def localized_description(locale = I18n.locale.to_s)
        return "" unless description.is_a?(Hash)

        description[locale] || description[locale.to_sym] ||
          description["en"] || description[:en] ||
          description.values.first || ""
      end
    end
  end
end
