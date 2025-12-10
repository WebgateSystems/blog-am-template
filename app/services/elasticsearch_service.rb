# frozen_string_literal: true

require "elasticsearch"

module BlogAm
  module Services
    class ElasticsearchService
      INDEX_NAME = "blog_am_content"
      AVAILABLE_LOCALES = ["en", "ua", "ru", "pl"].freeze

      def initialize
        @client = Elasticsearch::Client.new(
          url: elasticsearch_url,
          log: elasticsearch_log?
        )
      end

      # === Index Management ===

      def create_index
        return if index_exists?

        @client.indices.create(
          index: INDEX_NAME,
          body: {
            settings: index_settings,
            mappings: index_mappings
          }
        )
        puts "→ Created Elasticsearch index: #{INDEX_NAME}"
      end

      def delete_index
        return unless index_exists?

        @client.indices.delete(index: INDEX_NAME)
        puts "→ Deleted Elasticsearch index: #{INDEX_NAME}"
      end

      def index_exists?
        @client.indices.exists?(index: INDEX_NAME)
      end

      def recreate_index
        delete_index
        create_index
      end

      # === Indexing ===

      def index_post(post)
        document = build_post_document(post)
        index_document(document)
      end

      def index_video(video)
        document = build_video_document(video)
        index_document(document)
      end

      def index_photo(photo)
        document = build_photo_document(photo)
        index_document(document)
      end

      def remove_document(type, id)
        doc_id = "#{type}_#{id}"
        @client.delete(index: INDEX_NAME, id: doc_id, ignore: [404])
      rescue Elasticsearch::Transport::Transport::Errors::NotFound
        # Ignore if document doesn't exist
      end

      def index_all(posts:, videos:, photos:)
        total = posts.size + videos.size + photos.size
        puts "→ Indexing #{total} documents..."

        indexed = 0

        posts.each do |post|
          index_post(post)
          indexed += 1
          print "\r  Posts: #{indexed}/#{posts.size}"
        end
        puts ""

        videos.each do |video|
          index_video(video)
          indexed += 1
          print "\r  Videos: #{indexed - posts.size}/#{videos.size}"
        end
        puts ""

        photos.each do |photo|
          index_photo(photo)
          indexed += 1
          print "\r  Photos: #{indexed - posts.size - videos.size}/#{photos.size}"
        end
        puts ""

        puts "→ Indexed #{total} documents successfully"
      end

      # === Search ===

      def search(query, locale: "ua", types: nil, limit: 20)
        return [] if query.to_s.strip.empty?

        search_body = build_search_query(query, locale, types, limit)

        response = @client.search(
          index: INDEX_NAME,
          body: search_body
        )

        parse_search_results(response)
      rescue Elasticsearch::Transport::Transport::Errors::NotFound
        []
      rescue StandardError => e
        puts "[ES] Search error: #{e.class} - #{e.message}"
        []
      end

      # === Health Check ===

      def healthy?
        @client.ping
      rescue StandardError
        false
      end

      def stats
        return nil unless index_exists?

        @client.indices.stats(index: INDEX_NAME)
      rescue StandardError
        nil
      end

      private

      def elasticsearch_url
        return "http://localhost:9200" unless defined?(AppConfig)

        AppConfig.elasticsearch&.host || "http://localhost:9200"
      end

      def elasticsearch_log?
        return false unless defined?(AppConfig)

        AppConfig.elasticsearch&.log || false
      end

      def index_settings
        {
          number_of_shards: 1,
          number_of_replicas: 0,
          analysis: {
            analyzer: {
              # Universal analyzer for all languages including Cyrillic
              multilang_analyzer: {
                type: "custom",
                tokenizer: "standard",
                filter: ["lowercase"]
              }
            }
          }
        }
      end

      def index_mappings
        locale_fields = {}
        AVAILABLE_LOCALES.each do |locale|
          locale_fields["title_#{locale}"] = { type: "text", analyzer: "multilang_analyzer" }
          locale_fields["subtitle_#{locale}"] = { type: "text", analyzer: "multilang_analyzer" }
          locale_fields["lead_#{locale}"] = { type: "text", analyzer: "multilang_analyzer" }
          locale_fields["content_#{locale}"] = { type: "text", analyzer: "multilang_analyzer" }
          locale_fields["description_#{locale}"] = { type: "text", analyzer: "multilang_analyzer" }
        end

        {
          properties: {
            id: { type: "keyword" },
            type: { type: "keyword" },
            slug: { type: "keyword" },
            status: { type: "keyword" },
            published_at: { type: "date" },
            views_count: { type: "integer" },
            comments_count: { type: "integer" },
            tags: { type: "keyword" }
          }.merge(locale_fields)
        }
      end

      def build_post_document(post)
        doc = {
          id: post.id,
          type: "post",
          slug: post.slug,
          status: post.status,
          published_at: post.published_at&.iso8601,
          views_count: post.views_count || 0,
          comments_count: post.comments_count || 0
        }

        # Add localized fields
        add_localized_field(doc, "title", post.title)
        add_localized_field(doc, "subtitle", post.subtitle)
        add_localized_field(doc, "lead", post.lead)
        add_localized_field(doc, "content", post.content)

        doc
      end

      def build_video_document(video)
        doc = {
          id: video.id,
          type: "video",
          slug: video.slug,
          status: video.status,
          published_at: video.published_at&.iso8601,
          views_count: video.views_count || 0,
          comments_count: video.comments_count || 0
        }

        add_localized_field(doc, "title", video.title)
        add_localized_field(doc, "subtitle", video.subtitle)
        add_localized_field(doc, "description", video.description)

        doc
      end

      def build_photo_document(photo)
        doc = {
          id: photo.id,
          type: "photo",
          slug: photo.slug,
          status: photo.status,
          published_at: photo.published_at&.iso8601,
          views_count: photo.views_count || 0,
          comments_count: photo.comments_count || 0
        }

        add_localized_field(doc, "title", photo.title)
        add_localized_field(doc, "subtitle", photo.subtitle)
        add_localized_field(doc, "description", photo.description)

        doc
      end

      def add_localized_field(doc, field_name, value)
        return unless value.is_a?(Hash)

        AVAILABLE_LOCALES.each do |locale|
          field_value = value[locale] || value[locale.to_sym]
          # Strip HTML tags for better search
          doc["#{field_name}_#{locale}"] = strip_html(field_value.to_s) if field_value
        end
      end

      def strip_html(text)
        # Replace block-level tags with space, inline tags with nothing special
        text.gsub(%r{<br\s*/?>}i, " ") # <br> -> space
          .gsub(%r{</?(div|p|h[1-6]|li|tr|td|th|blockquote)[^>]*>}i, " ") # block tags -> space
          .gsub(/<[^>]*>/, "")                 # remove other tags
          .gsub(/\s+/, " ")                    # normalize whitespace
          .strip
      end

      def index_document(document)
        doc_id = "#{document[:type]}_#{document[:id]}"
        @client.index(
          index: INDEX_NAME,
          id: doc_id,
          body: document
        )
      end

      def build_search_query(query, locale, types, limit)
        # Fields to search in current locale + all locales as fallback
        search_fields = [
          "title_#{locale}^3",      # Title has highest priority
          "subtitle_#{locale}^2",   # Subtitle second
          "lead_#{locale}^1.5",     # Lead third
          "content_#{locale}",      # Content normal
          "description_#{locale}"   # Description normal
        ]

        # Add all locale fields with lower boost
        AVAILABLE_LOCALES.each do |loc|
          next if loc == locale

          search_fields += [
            "title_#{loc}^1.5",
            "subtitle_#{loc}",
            "lead_#{loc}",
            "content_#{loc}^0.5",
            "description_#{loc}^0.5"
          ]
        end

        query_body = {
          size: limit,
          query: {
            bool: {
              must: {
                multi_match: {
                  query: query,
                  fields: search_fields,
                  type: "best_fields",
                  fuzziness: "AUTO",
                  prefix_length: 2
                }
              },
              filter: [
                { term: { status: "published" } }
              ]
            }
          },
          sort: [
            { _score: { order: "desc" } },
            { published_at: { order: "desc" } }
          ],
          highlight: {
            fields: {
              "title_#{locale}" => {},
              "lead_#{locale}" => {},
              "content_#{locale}" => { fragment_size: 150, number_of_fragments: 2 }
            },
            pre_tags: ["<mark>"],
            post_tags: ["</mark>"]
          }
        }

        # Filter by type if specified
        if types && !types.empty?
          query_body[:query][:bool][:filter] << { terms: { type: Array(types) } }
        end

        query_body
      end

      def parse_search_results(response)
        hits = response.dig("hits", "hits") || []

        hits.map do |hit|
          source = hit["_source"]
          highlight = hit["highlight"] || {}

          {
            id: source["id"],
            type: source["type"],
            slug: source["slug"],
            score: hit["_score"],
            published_at: source["published_at"] ? Time.parse(source["published_at"]) : nil,
            views_count: source["views_count"],
            comments_count: source["comments_count"],
            # Return highlighted versions if available
            highlights: highlight
          }
        end
      end
    end
  end
end
