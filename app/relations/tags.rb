# frozen_string_literal: true

module BlogAm
  module Relations
    class Tags < BlogAm::DB::Relation
      schema :tags, infer: true do
        associations do
          has_many :taggings
        end
      end

      def by_id(id)
        where(id: id)
      end

      def by_slug(slug)
        where(slug: slug)
      end

      def popular
        order(Sequel.desc(:taggings_count))
      end

      def with_content
        where { taggings_count > 0 } # rubocop:disable Style/NumericPredicate
      end
    end
  end
end
