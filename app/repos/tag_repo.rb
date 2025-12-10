# frozen_string_literal: true

module BlogAm
  module Repos
    class TagRepo < BlogAm::DB::Repo
      commands :create, update: :by_pk, delete: :by_pk

      def find(id)
        tags.by_id(id).one
      end

      def find_by_slug(slug)
        tags.by_slug(slug).one
      end

      def find_or_create_by_slug(slug, attrs = {})
        existing = find_by_slug(slug)
        return existing if existing

        create(attrs.merge(slug: slug))
      end

      def all
        tags.to_a
      end

      def all_with_content
        tags.with_content.order(:slug).to_a
      end

      def popular(limit: 20)
        tags.popular
          .with_content
          .limit(limit)
          .to_a
      end

      def for_taggable(type, id)
        tags.dataset
          .join(:taggings, tag_id: :id)
          .where(Sequel[:taggings][:taggable_type] => type, Sequel[:taggings][:taggable_id] => id)
          .select_all(:tags)
          .to_a
          .map { |row| { id: row[:id], slug: row[:slug], name: row[:name] } }
      end

      # Get tags for multiple taggables at once (batch loading)
      def for_taggables(type, ids)
        return {} if ids.empty?

        result = {}
        ids.each { |id| result[id] = [] }

        # Use raw SQL join to get tags with their taggable_id
        tags.dataset
          .join(:taggings, tag_id: :id)
          .where(Sequel[:taggings][:taggable_type] => type)
          .where(Sequel[:taggings][:taggable_id] => ids)
          .select_all(:tags)
          .select_append(Sequel[:taggings][:taggable_id])
          .to_a
          .each do |row|
          result[row[:taggable_id]] ||= []
          result[row[:taggable_id]] << {
            id: row[:id],
            slug: row[:slug],
            name: row[:name]
          }
        end

        result
      end

      # Get all unique years from content (for filters)
      def content_years(_type = nil)
        # This would need to query the actual content tables
        # For now return common years
        (2020..Time.now.year).to_a.reverse
      end

      def increment_count(id)
        tags.where(id: id).update(taggings_count: Sequel[:taggings_count] + 1)
      end

      def decrement_count(id)
        tags.where(id: id).update(taggings_count: Sequel[:taggings_count] - 1)
      end
    end
  end
end
