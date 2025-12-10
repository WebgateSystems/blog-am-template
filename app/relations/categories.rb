# frozen_string_literal: true

module BlogAm
  module Relations
    class Categories < BlogAm::DB::Relation
      schema :categories, infer: true do
        associations do
          belongs_to :parent, relation: :categories, foreign_key: :parent_id
          has_many :children, relation: :categories, foreign_key: :parent_id
          has_many :posts
          has_many :videos
          has_many :photos
        end
      end

      def by_id(id)
        where(id: id)
      end

      def by_slug(slug)
        where(slug: slug)
      end

      def root_categories
        where(parent_id: nil)
      end

      def by_type(type)
        where(category_type: type)
      end

      def ordered
        order(:position, :id)
      end
    end
  end
end
