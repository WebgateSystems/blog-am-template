# frozen_string_literal: true

module BlogAm
  module Relations
    class Partners < BlogAm::DB::Relation
      schema(:partners, infer: true)

      def active
        where(active: true)
      end

      def ordered
        order(:position)
      end

      def by_slug(slug)
        where(slug: slug)
      end
    end
  end
end
