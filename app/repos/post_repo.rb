# frozen_string_literal: true

module BlogAm
  module Repos
    class PostRepo < BlogAm::DB::Repo
      commands :create, update: :by_pk, delete: :by_pk

      struct_namespace BlogAm::Structs

      def find(id)
        posts.by_id(id).one
      end

      def find_by_slug(slug)
        posts.by_slug(slug).combine(:author, :category).one
      end

      def find_with_author(id)
        posts.by_id(id)
          .combine(:author)
          .one
      end

      def find_published(slug)
        posts.by_slug(slug)
          .published
          .not_archived
          .combine(:author, :category)
          .one
      end

      def all_published(limit: nil, offset: 0)
        query = posts.for_listing
          .combine(:author)
          .offset(offset)

        query = query.limit(limit) if limit
        query.to_a
      end

      def featured_published(limit: 1)
        posts.featured
          .published
          .not_archived
          .recent
          .combine(:author, :category)
          .limit(limit)
          .to_a
      end

      def recent_published(limit: 10)
        posts.for_listing
          .limit(limit)
          .combine(:author, :category)
          .to_a
      end

      def published_paginated(page: 1, per_page: 10, years: [], tags: [])
        offset = (page - 1) * per_page
        query = posts.for_listing

        # Filter by year if specified
        if years.any?
          query = query.where(Sequel.extract(:year, :published_at) => years.map(&:to_i))
        end

        # Filter by tags if specified
        if tags.any?
          tagged_ids = posts.dataset
            .join(:taggings, taggable_id: :id)
            .join(:tags, id: Sequel[:taggings][:tag_id])
            .where(Sequel[:taggings][:taggable_type] => "Post")
            .where(Sequel[:tags][:name] => tags)
            .select(Sequel[:posts][:id])
            .distinct
            .map(:id)

          query = query.where(id: tagged_ids) if tagged_ids.any?
          query = query.where(id: nil) if tagged_ids.empty?
        end

        query.offset(offset)
          .limit(per_page)
          .combine(:author, :category)
          .to_a
      end

      def published_count_filtered(years: [], tags: [])
        query = posts.published.not_archived

        if years.any?
          query = query.where(Sequel.extract(:year, :published_at) => years.map(&:to_i))
        end

        if tags.any?
          tagged_ids = posts.dataset
            .join(:taggings, taggable_id: :id)
            .join(:tags, id: Sequel[:taggings][:tag_id])
            .where(Sequel[:taggings][:taggable_type] => "Post")
            .where(Sequel[:tags][:name] => tags)
            .select(Sequel[:posts][:id])
            .distinct
            .map(:id)

          query = query.where(id: tagged_ids) if tagged_ids.any?
          return 0 if tagged_ids.empty?
        end

        query.count
      end

      def published_count
        posts.published.not_archived.count
      end

      def featured
        posts.featured
          .published
          .not_archived
          .recent
          .combine(:author)
          .first
      end

      def recent(limit: 10)
        posts.for_listing
          .limit(limit)
          .combine(:author)
          .to_a
      end

      def by_category(category_id, limit: nil)
        query = posts.where(category_id: category_id)
          .for_listing
          .combine(:author)

        query = query.limit(limit) if limit
        query.to_a
      end

      def by_author(author_id, limit: nil)
        query = posts.by_author(author_id)
          .for_listing
          .combine(:author)

        query = query.limit(limit) if limit
        query.to_a
      end

      def drafts_by_author(author_id)
        posts.by_author(author_id)
          .drafts
          .recent
          .to_a
      end

      def count_published
        posts.published.not_archived.count
      end

      def related_to(post, limit: 3)
        # Get posts in the same category, excluding current post
        posts.where(category_id: post.category_id)
          .exclude(id: post.id)
          .published
          .not_archived
          .recent
          .limit(limit)
          .combine(:author)
          .to_a
      end

      def search(query, locale: "uk", limit: 20)
        # Simple JSONB search - can be enhanced with full-text search later
        posts.for_listing
          .where(Sequel.lit("title->>? ILIKE ? OR content->>? ILIKE ?",
                            locale, "%#{query}%", locale, "%#{query}%"))
          .limit(limit)
          .combine(:author)
          .to_a
      end

      def increment_views(id)
        posts.where(id: id).update(views_count: Sequel[:views_count] + 1)
      end

      def publish(id, published_by_id:)
        update(id,
               status: "published",
               published_at: Time.now,
               published_by_id: published_by_id)
      end

      def by_tag_id(tag_id, limit: 50)
        tagged_ids = posts.dataset
          .join(:taggings, taggable_id: :id)
          .where(Sequel[:taggings][:taggable_type] => "Post")
          .where(Sequel[:taggings][:tag_id] => tag_id)
          .select(Sequel[:posts][:id])
          .map(:id)

        return [] if tagged_ids.empty?

        posts.where(id: tagged_ids)
          .for_listing
          .limit(limit)
          .combine(:author, :category)
          .to_a
      end
    end
  end
end
