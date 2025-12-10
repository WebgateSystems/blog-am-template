# frozen_string_literal: true

module BlogAm
  module Repos
    class MediaAttachmentRepo < BlogAm::DB::Repo
      commands :create, update: :by_pk, delete: :by_pk

      def find(id)
        media_attachments.by_id(id).one
      end

      def for_attachable(type, id)
        media_attachments.for_attachable(type, id)
          .ordered
          .to_a
      end

      def images_for(type, id)
        media_attachments.for_attachable(type, id)
          .images
          .ordered
          .to_a
      end

      def videos_for(type, id)
        media_attachments.for_attachable(type, id)
          .videos
          .ordered
          .to_a
      end

      def reorder(ids)
        ids.each_with_index do |id, index|
          update(id, position: index)
        end
      end

      def delete_for_attachable(type, id)
        media_attachments.for_attachable(type, id).delete
      end
    end
  end
end
