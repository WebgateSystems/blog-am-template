# frozen_string_literal: true

module BlogAm
  module Relations
    class Videos < BlogAm::DB::Relation
      schema :videos, infer: true do
        associations do
          belongs_to :author, relation: :users, foreign_key: :author_id
          belongs_to :published_by, relation: :users, foreign_key: :published_by_id
          belongs_to :category
          has_many :taggings, foreign_key: :taggable_id do
            where(taggable_type: "Video")
          end
          has_many :comments, foreign_key: :commentable_id do
            where(commentable_type: "Video")
          end
          has_many :media_attachments, foreign_key: :attachable_id do
            where(attachable_type: "Video")
          end
        end
      end

      def by_id(id)
        where(id: id)
      end

      def by_slug(slug)
        where(slug: slug)
      end

      def published
        where(status: "published")
          .where { published_at <= Time.now }
      end

      def drafts
        where(status: "draft")
      end

      def featured
        where(featured: true)
      end

      def not_archived
        where(archived: false)
      end

      def by_provider(provider)
        where(video_provider: provider)
      end

      def recent
        order(Sequel.desc(:published_at))
      end

      def for_listing
        published.not_archived.recent
      end
    end
  end
end
