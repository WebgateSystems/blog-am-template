# frozen_string_literal: true

module BlogAm
  module Relations
    class SiteSettings < BlogAm::DB::Relation
      schema :site_settings, infer: true

      def by_key(key)
        where(key: key)
      end

      def by_category(category)
        where(category: category)
      end

      def general
        by_category("general")
      end

      def appearance
        by_category("appearance")
      end

      def seo
        by_category("seo")
      end

      def social
        by_category("social")
      end
    end
  end
end
