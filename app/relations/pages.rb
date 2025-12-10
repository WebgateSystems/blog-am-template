# frozen_string_literal: true

module BlogAm
  module Relations
    class Pages < BlogAm::DB::Relation
      schema :pages, infer: true do
        associations do
          belongs_to :author, relation: :users, foreign_key: :author_id
          has_many :media_attachments, foreign_key: :attachable_id do
            where(attachable_type: "Page")
          end
        end
      end

      def by_id(id)
        where(id: id)
      end

      def by_slug(slug)
        where(slug: slug)
      end

      def by_type(type)
        where(page_type: type)
      end

      def published
        where(status: "published")
      end

      def in_menu
        where(show_in_menu: true).order(:menu_position)
      end
    end
  end
end
