# frozen_string_literal: true

module BlogAm
  module Repos
    class TaggingRepo < BlogAm::DB::Repo
      commands :create, delete: :by_pk

      def find(id)
        taggings.where(id: id).one
      end

      def for_taggable(type, id)
        taggings.for_taggable(type, id)
          .combine(:tag)
          .to_a
      end

      def tag_ids_for(type, id)
        taggings.for_taggable(type, id)
          .pluck(:tag_id)
      end

      def create_for_taggable(type, id, tag_id)
        create(
          taggable_type: type,
          taggable_id: id,
          tag_id: tag_id
        )
      end

      def delete_for_taggable(type, id)
        taggings.for_taggable(type, id).delete
      end

      def delete_tag_from_taggable(type, id, tag_id)
        taggings.for_taggable(type, id)
          .where(tag_id: tag_id)
          .delete
      end

      def exists?(type, id, tag_id)
        taggings.for_taggable(type, id)
          .where(tag_id: tag_id)
          .exist?
      end
    end
  end
end
