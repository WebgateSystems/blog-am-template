# frozen_string_literal: true

module BlogAm
  module Relations
    class Themes < BlogAm::DB::Relation
      schema :themes, infer: true

      def by_id(id)
        where(id: id)
      end

      def by_slug(slug)
        where(slug: slug)
      end

      def active
        where(status: "active")
      end

      def default_theme
        where(status: "default").first
      end

      def system_themes
        where(is_system: true)
      end

      def custom_themes
        where(is_system: false)
      end
    end
  end
end
