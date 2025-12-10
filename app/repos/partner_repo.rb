# frozen_string_literal: true

module BlogAm
  module Repos
    class PartnerRepo < BlogAm::DB::Repo
      commands :create, update: :by_pk, delete: :by_pk

      def all_active
        partners.active.ordered.to_a
      end

      def find_by_slug(slug)
        partners.by_slug(slug).one
      end

      def all
        partners.ordered.to_a
      end
    end
  end
end
