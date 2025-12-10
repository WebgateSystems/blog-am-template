# frozen_string_literal: true

module BlogAm
  module Repos
    class ThemeRepo < BlogAm::DB::Repo
      commands :create, update: :by_pk, delete: :by_pk

      def find(id)
        themes.by_id(id).one
      end

      def find_by_slug(slug)
        themes.by_slug(slug).one
      end

      def all
        themes.to_a
      end

      def active_theme
        themes.active.first || default_theme
      end

      def default_theme
        themes.default_theme
      end

      def system_themes
        themes.system_themes.to_a
      end

      def custom_themes
        themes.custom_themes.to_a
      end

      def activate(id)
        # Deactivate all other themes first
        themes.where(status: "active").update(status: "inactive")
        update(id, status: "active")
      end

      def set_as_default(id)
        themes.where(status: "default").update(status: "inactive")
        update(id, status: "default")
      end
    end
  end
end
