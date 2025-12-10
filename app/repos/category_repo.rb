# frozen_string_literal: true

module BlogAm
  module Repos
    class CategoryRepo < BlogAm::DB::Repo
      commands :create, update: :by_pk, delete: :by_pk

      def find(id)
        categories.by_id(id).one
      end

      def find_by_slug(slug)
        categories.by_slug(slug).one
      end

      def all_ordered
        categories.ordered.to_a
      end

      def root_categories
        categories.root_categories.ordered.to_a
      end

      def by_type(type)
        categories.by_type(type).ordered.to_a
      end

      def children_of(parent_id)
        categories.where(parent_id: parent_id).ordered.to_a
      end

      def all_with_posts
        categories.ordered.to_a
      end

      def tree
        all = categories.ordered.to_a
        build_tree(all, nil)
      end

      private

      def build_tree(all, parent_id)
        all.select { |c| c.parent_id == parent_id }.map do |category|
          {
            category: category,
            children: build_tree(all, category.id)
          }
        end
      end
    end
  end
end
