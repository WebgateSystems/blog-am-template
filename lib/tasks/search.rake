# frozen_string_literal: true

namespace :search do
  def elasticsearch_service
    require_relative "../../app/services/elasticsearch_service"
    @elasticsearch_service ||= BlogAm::Services::ElasticsearchService.new
  end

  desc "Check Elasticsearch connection"
  task :status do
    require "hanami/prepare"

    es = elasticsearch_service

    if es.healthy?
      puts "✓ Elasticsearch is running"

      if es.index_exists?
        stats = es.stats
        doc_count = begin
          stats.dig("indices", BlogAm::Services::ElasticsearchService::INDEX_NAME, "primaries", "docs",
                    "count")
        rescue StandardError
          "unknown"
        end
        puts "✓ Index '#{BlogAm::Services::ElasticsearchService::INDEX_NAME}' exists (#{doc_count} documents)"
      else
        puts "✗ Index '#{BlogAm::Services::ElasticsearchService::INDEX_NAME}' does not exist"
        puts "  Run: bundle exec rake search:setup"
      end
    else
      es_host = defined?(AppConfig) ? AppConfig.elasticsearch&.host : nil
      puts "✗ Elasticsearch is not available"
      puts "  Make sure Elasticsearch is running on #{es_host || "http://localhost:9200"}"
    end
  end

  desc "Create Elasticsearch index with mappings"
  task :setup do
    require "hanami/prepare"

    es = elasticsearch_service

    unless es.healthy?
      puts "✗ Elasticsearch is not available"
      exit 1
    end

    if es.index_exists?
      puts "Index already exists. Use 'rake search:recreate' to recreate it."
      exit 0
    end

    es.create_index
    puts "✓ Index created successfully"
  end

  desc "Delete Elasticsearch index"
  task :drop do
    require "hanami/prepare"

    es = elasticsearch_service

    unless es.healthy?
      puts "✗ Elasticsearch is not available"
      exit 1
    end

    es.delete_index
    puts "✓ Index deleted"
  end

  desc "Recreate Elasticsearch index (drop + create)"
  task recreate: [:drop, :setup]

  desc "Reindex all content to Elasticsearch"
  task :reindex do
    require "hanami/prepare"

    es = elasticsearch_service

    unless es.healthy?
      puts "✗ Elasticsearch is not available"
      exit 1
    end

    unless es.index_exists?
      puts "Index does not exist. Creating..."
      es.create_index
    end

    # Load all published content
    post_repo = Hanami.app["repos.post_repo"]
    video_repo = Hanami.app["repos.video_repo"]
    photo_repo = Hanami.app["repos.photo_repo"]

    posts = post_repo.all_published
    videos = video_repo.all_published
    photos = photo_repo.all_published

    puts "Found:"
    puts "  - #{posts.size} posts"
    puts "  - #{videos.size} videos"
    puts "  - #{photos.size} photos"
    puts ""

    es.index_all(posts: posts, videos: videos, photos: photos)
    puts ""
    puts "✓ Reindexing complete!"
  end

  desc "Full setup: recreate index and reindex all content"
  task rebuild: [:recreate, :reindex]

  desc "Test search with a query"
  task :test, [:query] do |_t, args|
    require "hanami/prepare"

    query = args[:query] || "ukraina"

    es = elasticsearch_service

    unless es.healthy?
      puts "✗ Elasticsearch is not available"
      exit 1
    end

    puts "Searching for: '#{query}'"
    puts "-" * 40

    results = es.search(query, locale: "ua", limit: 10)

    if results.empty?
      puts "No results found"
    else
      results.each_with_index do |result, i|
        puts "#{i + 1}. [#{result[:type].upcase}] #{result[:slug]}"
        puts "   Score: #{result[:score].round(2)}"
        if result[:highlights]&.any?
          result[:highlights].each do |field, snippets|
            puts "   #{field}: #{snippets.first}"
          end
        end
        puts ""
      end
    end
  end
end
