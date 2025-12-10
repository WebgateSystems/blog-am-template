# frozen_string_literal: true

module BlogAm
  module Actions
    module Videos
      class Index < BlogAm::Action
        include Deps[
          "repos.video_repo",
          "repos.site_setting_repo",
          "repos.partner_repo",
          "repos.tag_repo",
          "services.theme_renderer"
        ]

        def handle(request, response)
          locale = set_locale_from_session(request)

          # Get filter params from URL
          filter_years = Array(request.params[:year]).compact.reject(&:empty?)
          filter_tags = Array(request.params[:tag]).compact.reject(&:empty?)

          # Fetch videos with filters applied
          videos = video_repo.recent_published(limit: 20, years: filter_years, tags: filter_tags)
          site_settings = site_setting_repo.all_as_hash
          partners = partner_repo.all_active

          # Get all tags for filter dropdown
          all_tags = tag_repo.all_with_content

          # Get tags for all videos (batch load)
          video_ids = videos.map(&:id)
          video_tags = tag_repo.for_taggables("Video", video_ids)

          # Get available years for filter
          years = tag_repo.content_years("Video")

          html = theme_renderer.render("videos/index", {
                                         locale: locale,
                                         available_locales: ["en", "ua", "ru", "pl"],
                                         site: localize_site_settings(site_settings, locale),
                                         videos: videos.map { |v| localize_video(v, locale, video_tags[v.id] || []) },
                                         partners: partners.map { |p| localize_partner(p, locale) },
                                         tags: all_tags.map { |t| localize_tag(t, locale) },
                                         years: years,
                                         selected_years: filter_years,
                                         selected_tags: filter_tags,
                                         current_path: request.path,
                                         body_class: "videopage"
                                       })

          response.body = html
        end

        private

        def localize_video(video, locale, tags)
          {
            id: video.id,
            slug: video.slug,
            title: extract_locale(video.title, locale),
            subtitle: extract_locale(video.subtitle, locale),
            description: extract_locale(video.description, locale),
            published_at: video.published_at,
            views_count: video.respond_to?(:views_count) ? video.views_count : 0,
            video_url: video.respond_to?(:video_url) ? video.video_url : nil,
            video_provider: video.respond_to?(:video_provider) ? video.video_provider : nil,
            tags: tags.map { |t| { slug: t[:slug], name: t[:name] } }
          }
        end

        def localize_tag(tag, _locale)
          # Tags are universal, not translated
          {
            slug: tag.respond_to?(:slug) ? tag.slug : tag[:slug],
            name: tag.respond_to?(:name) ? tag.name : tag[:name]
          }
        end

        def localize_partner(partner, locale)
          {
            id: partner.id,
            name: partner.name,
            slug: partner.slug,
            url: partner.url,
            logo_svg: partner.logo_svg,
            description: extract_locale(partner.description, locale),
            position: partner.position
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
          # Handle JSON string
          if value.is_a?(String) && value.start_with?("{")
            begin
              value = JSON.parse(value.gsub("=>", ":")) # Handle Ruby hash string format
            rescue JSON::ParserError
              return value
            end
          end

          # Handle Hash-like objects (including Sequel::Postgres::JSONBHash)
          return value unless value.respond_to?(:[])
          return value if value.is_a?(String) || value.is_a?(Numeric)

          # Try both string and symbol keys
          locale_str = locale.to_s
          locale_sym = locale.to_sym
          result = value[locale_str] || value[locale_sym] || value["en"] || value[:en]
          result || (value.respond_to?(:values) ? value.values.first : value.to_s)
        end
      end
    end
  end
end
