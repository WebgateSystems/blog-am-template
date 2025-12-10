# frozen_string_literal: true

require_relative "../../services/elasticsearch_service"

module BlogAm
  module Actions
    module Search
      class Index < BlogAm::Action
        include Deps[
          "repos.post_repo",
          "repos.video_repo",
          "repos.photo_repo",
          "repos.partner_repo",
          "repos.site_setting_repo",
          "services.theme_renderer"
        ]

        def handle(request, response)
          locale = set_locale_from_session(request)
          query = request.params[:q].to_s.strip
          type_filter = request.params[:type]

          results = []

          if query.length >= 2
            # Try Elasticsearch first
            results = search_elasticsearch(query, locale, type_filter)

            # Fallback to database search if Elasticsearch fails
            if results.empty? && elasticsearch_unavailable?
              results = search_database(query, locale)
            end
          end

          # Enrich results with full data
          enriched_results = enrich_results(results, locale)

          site_settings = site_setting_repo.all_as_hash
          partners = partner_repo.all_active

          html = theme_renderer.render("search/index", {
                                         locale: locale,
                                         available_locales: ["en", "ua", "ru", "pl"],
                                         site: localize_site_settings(site_settings, locale),
                                         query: query,
                                         type_filter: type_filter,
                                         results: enriched_results,
                                         results_count: enriched_results.size,
                                         partners: partners.map { |p| localize_partner(p, locale) },
                                         current_path: request.path,
                                         body_class: "searchpage"
                                       })

          response.body = html
        end

        private

        def search_elasticsearch(query, locale, type_filter)
          es = BlogAm::Services::ElasticsearchService.new
          return [] unless es.healthy?

          types = type_filter.to_s.empty? ? nil : [type_filter]
          es.search(query, locale: locale, types: types, limit: 30)
        rescue StandardError => e
          puts "[SEARCH] Elasticsearch error: #{e.class} - #{e.message}"
          []
        end

        def elasticsearch_unavailable?
          es = BlogAm::Services::ElasticsearchService.new
          !es.healthy?
        rescue StandardError
          true
        end

        def search_database(query, locale)
          # Fallback: simple database search
          posts = post_repo.search(query, locale: locale, limit: 20)
          posts.map do |post|
            {
              id: post.id,
              type: "post",
              slug: post.slug,
              published_at: post.published_at
            }
          end
        end

        def enrich_results(results, locale)
          results.filter_map do |result|
            # Handle both symbol and string keys
            result_type = result[:type] || result["type"]
            result_id = result[:id] || result["id"]
            result_highlights = result[:highlights] || result["highlights"] || {}

            case result_type.to_s
            when "post"
              post = post_repo.find(result_id)
              next nil unless post

              localize_post(post, locale, result_highlights)
            when "video"
              video = video_repo.find(result_id)
              next nil unless video

              localize_video(video, locale, result_highlights)
            when "photo"
              photo = photo_repo.find(result_id)
              next nil unless photo

              localize_photo(photo, locale, result_highlights)
            end
          end
        end

        def localize_post(post, locale, highlights = nil)
          highlights ||= {}
          title = highlights.dig("title_#{locale}", 0) || extract_locale(post.title, locale)
          lead = highlights.dig("lead_#{locale}", 0) || extract_locale(post.lead, locale)

          {
            "id" => post.id,
            "type" => "post",
            "type_label" => I18n.t("navigation.articles"),
            "slug" => post.slug,
            "url" => "/posts/#{post.slug}",
            "title" => title,
            "subtitle" => extract_locale(post.subtitle, locale),
            "lead" => lead,
            "published_at" => post.published_at&.strftime("%d.%m.%Y"),
            "views_count" => post.views_count || 0,
            "comments_count" => post.comments_count || 0
          }
        end

        def localize_video(video, locale, highlights = nil)
          highlights ||= {}
          title = highlights.dig("title_#{locale}", 0) || extract_locale(video.title, locale)
          description = highlights.dig("description_#{locale}", 0) || extract_locale(video.description, locale)

          {
            "id" => video.id,
            "type" => "video",
            "type_label" => I18n.t("navigation.videos"),
            "slug" => video.slug,
            "url" => "/videos/#{video.slug}",
            "title" => title,
            "subtitle" => extract_locale(video.subtitle, locale),
            "lead" => description,
            "published_at" => video.published_at&.strftime("%d.%m.%Y"),
            "views_count" => video.views_count || 0,
            "comments_count" => video.comments_count || 0
          }
        end

        def localize_photo(photo, locale, highlights = nil)
          highlights ||= {}
          title = highlights.dig("title_#{locale}", 0) || extract_locale(photo.title, locale)
          description = highlights.dig("description_#{locale}", 0) || extract_locale(photo.description, locale)

          {
            "id" => photo.id,
            "type" => "photo",
            "type_label" => I18n.t("navigation.photos"),
            "slug" => photo.slug,
            "url" => "/photos/#{photo.slug}",
            "title" => title,
            "subtitle" => extract_locale(photo.subtitle, locale),
            "lead" => description,
            "published_at" => photo.published_at&.strftime("%d.%m.%Y"),
            "views_count" => photo.views_count || 0,
            "comments_count" => photo.comments_count || 0
          }
        end

        def localize_partner(partner, locale)
          {
            "id" => partner.id,
            "name" => partner.name,
            "slug" => partner.slug,
            "url" => partner.url,
            "logo_svg" => partner.logo_svg,
            "description" => extract_locale(partner.description, locale),
            "position" => partner.position
          }
        end

        def localize_site_settings(settings, locale)
          result = {}
          settings.each do |key, value|
            result[key] = if value.is_a?(Hash) && value.key?(locale)
                            value[locale]
                          elsif value.is_a?(Hash) && value.key?("value")
                            value["value"]
                          else
                            value
                          end
          end
          result
        end

        def extract_locale(value, locale)
          return value unless value.is_a?(Hash)

          value[locale] || value[locale.to_sym] || value["en"] || value[:en] || value.values.first
        end
      end
    end
  end
end
