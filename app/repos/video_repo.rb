# frozen_string_literal: true

module BlogAm
  module Repos
    class VideoRepo < BlogAm::DB::Repo
      commands :create, update: :by_pk, delete: :by_pk

      struct_namespace BlogAm::Structs

      def find(id)
        videos.by_id(id).one
      end

      def find_by_slug(slug)
        videos.by_slug(slug).one
      end

      def find_with_author(id)
        videos.by_id(id)
          .combine(:author)
          .one
      end

      def find_published(slug)
        videos.by_slug(slug)
          .published
          .not_archived
          .combine(:author, :category)
          .one
      end

      def all_published(limit: nil, offset: 0)
        query = videos.for_listing
          .combine(:author)
          .offset(offset)

        query = query.limit(limit) if limit
        query.to_a
      end

      def featured
        videos.featured
          .published
          .not_archived
          .recent
          .combine(:author)
          .first
      end

      def recent(limit: 10)
        videos.for_listing
          .limit(limit)
          .combine(:author)
          .to_a
      end

      def recent_published(limit: 10, years: [], tags: [])
        query = videos.for_listing

        # Filter by year if specified
        if years.any?
          query = query.where(Sequel.extract(:year, :published_at) => years.map(&:to_i))
        end

        # Filter by tags if specified
        if tags.any?
          # Get video IDs that have the specified tags
          tagged_ids = videos.dataset
            .join(:taggings, taggable_id: :id)
            .join(:tags, id: Sequel[:taggings][:tag_id])
            .where(Sequel[:taggings][:taggable_type] => "Video")
            .where(Sequel[:tags][:name] => tags)
            .select(Sequel[:videos][:id])
            .distinct
            .map(:id)

          query = query.where(id: tagged_ids) if tagged_ids.any?
          query = query.where(id: nil) if tagged_ids.empty? # Return empty if no matches
        end

        query.limit(limit)
          .combine(:author, :category)
          .to_a
      end

      def by_provider(provider, limit: nil)
        query = videos.by_provider(provider)
          .for_listing
          .combine(:author)

        query = query.limit(limit) if limit
        query.to_a
      end

      def count_published
        videos.published.not_archived.count
      end

      def increment_views(id)
        videos.where(id: id).update(views_count: Sequel[:views_count] + 1)
      end

      def publish(id, published_by_id:)
        update(id,
               status: "published",
               published_at: Time.now,
               published_by_id: published_by_id)
      end

      def by_tag_id(tag_id, limit: 50)
        tagged_ids = videos.dataset
          .join(:taggings, taggable_id: :id)
          .where(Sequel[:taggings][:taggable_type] => "Video")
          .where(Sequel[:taggings][:tag_id] => tag_id)
          .select(Sequel[:videos][:id])
          .map(:id)

        return [] if tagged_ids.empty?

        videos.where(id: tagged_ids)
          .for_listing
          .limit(limit)
          .combine(:author, :category)
          .to_a
      end
    end
  end
end
