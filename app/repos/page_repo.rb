# frozen_string_literal: true

module BlogAm
  module Repos
    class PageRepo < BlogAm::DB::Repo
      commands :create, update: :by_pk, delete: :by_pk

      def find(id)
        pages.by_id(id).one
      end

      def find_by_slug(slug)
        pages.by_slug(slug).one
      end

      def find_published(slug)
        pages.by_slug(slug)
          .published
          .one
      end

      def find_by_type(type)
        pages.by_type(type).first
      end

      def all
        pages.to_a
      end

      def published
        pages.published.to_a
      end

      def menu_pages
        pages.in_menu.to_a
      end

      def about_page
        find_by_type("about")
      end

      def contact_page
        find_by_type("contact")
      end

      def terms_page
        find_by_type("terms")
      end

      def privacy_page
        find_by_type("privacy")
      end

      def publish(id)
        update(id,
               status: "published",
               published_at: Time.now)
      end
    end
  end
end
