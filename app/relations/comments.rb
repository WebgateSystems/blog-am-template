# frozen_string_literal: true

module BlogAm
  module Relations
    class Comments < BlogAm::DB::Relation
      schema :comments, infer: true do
        associations do
          belongs_to :user
          belongs_to :approved_by, relation: :users, foreign_key: :approved_by_id
          belongs_to :parent, relation: :comments, foreign_key: :parent_id
          has_many :replies, relation: :comments, foreign_key: :parent_id
        end
      end

      def by_id(id)
        where(id: id)
      end

      def approved
        where(status: "approved")
      end

      def pending
        where(status: "pending")
      end

      def root_comments
        where(parent_id: nil)
      end

      def for_posts
        where(commentable_type: "Post")
      end

      def for_videos
        where(commentable_type: "Video")
      end

      def for_photos
        where(commentable_type: "Photo")
      end

      def for_commentable(type, id)
        where(commentable_type: type, commentable_id: id)
      end

      def recent
        order(Sequel.desc(:created_at))
      end
    end
  end
end
