# frozen_string_literal: true

module BlogAm
  module Relations
    class MediaAttachments < BlogAm::DB::Relation
      schema :media_attachments, infer: true

      def by_id(id)
        where(id: id)
      end

      def images
        where(attachment_type: "image")
      end

      def videos
        where(attachment_type: "video")
      end

      def documents
        where(attachment_type: "document")
      end

      def for_attachable(type, id)
        where(attachable_type: type, attachable_id: id)
      end

      def ordered
        order(:position, :created_at)
      end
    end
  end
end
