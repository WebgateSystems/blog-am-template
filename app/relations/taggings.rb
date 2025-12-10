# frozen_string_literal: true

module BlogAm
  module Relations
    class Taggings < BlogAm::DB::Relation
      schema :taggings, infer: true do
        associations do
          belongs_to :tag
        end
      end

      def by_tag(tag_id)
        where(tag_id: tag_id)
      end

      def for_posts
        where(taggable_type: "Post")
      end

      def for_videos
        where(taggable_type: "Video")
      end

      def for_photos
        where(taggable_type: "Photo")
      end

      def for_taggable(type, id)
        where(taggable_type: type, taggable_id: id)
      end
    end
  end
end
