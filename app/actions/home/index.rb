# frozen_string_literal: true

module BlogAm
  module Actions
    module Home
      class Index < BlogAm::Action
        include Deps[
          "repos.post_repo",
          "repos.video_repo",
          "repos.category_repo",
          "repos.site_setting_repo",
          "repos.partner_repo",
          "services.theme_renderer"
        ]

        def handle(request, response)
          locale = set_locale_from_session(request)

          # Get featured and recent posts
          featured_posts = post_repo.featured_published(limit: 1)
          recent_posts = post_repo.recent_published(limit: 6)
          recent_videos = video_repo.recent_published(limit: 4)
          categories = category_repo.all_with_posts

          # Site settings
          site_settings = site_setting_repo.all_as_hash

          # Partners
          partners = partner_repo.all_active

          # Localize content for Liquid templates
          localized_featured = featured_posts.map { |p| localize_post(p, locale) }
          localized_posts = recent_posts.map { |p| localize_post(p, locale) }
          localized_videos = recent_videos.map { |v| localize_video(v, locale) }
          localized_partners = partners.map { |p| localize_partner(p, locale) }

          # Render with Liquid theme
          html = theme_renderer.render("index", {
                                         locale: locale,
                                         available_locales: ["en", "ua", "ru", "pl"],
                                         site: localize_site_settings(site_settings, locale),
                                         featured_post: localized_featured.first,
                                         posts: localized_posts,
                                         videos: localized_videos,
                                         categories: categories.map { |c| localize_category(c, locale) },
                                         partners: localized_partners,
                                         current_path: request.path,
                                         has_more_posts: post_repo.published_count > 6
                                       })

          response.body = html
        end

        private

        def localize_post(post, locale)
          return nil if post.nil?

          {
            id: post.id,
            slug: post.slug,
            title: extract_locale(post.title, locale),
            subtitle: extract_locale(post.subtitle, locale),
            lead: extract_locale(post.lead, locale),
            content: extract_locale(post.content, locale),
            published_at: post.published_at,
            featured: post.featured,
            views_count: post.views_count,
            author: if post.respond_to?(:author) && post.author
                      {
                        name: post.author.name,
                        surname: post.author.surname
                      }
                    end,
            category: if post.respond_to?(:category) && post.category
                        {
                          slug: post.category.slug,
                          name: extract_locale(post.category.name, locale)
                        }
                      end
          }
        end

        def localize_video(video, locale)
          return nil if video.nil?

          {
            id: video.id,
            slug: video.slug,
            title: extract_locale(video.title, locale),
            subtitle: extract_locale(video.subtitle, locale),
            description: extract_locale(video.description, locale),
            published_at: video.published_at,
            video_url: video.respond_to?(:video_url) ? video.video_url : nil,
            video_provider: video.respond_to?(:video_provider) ? video.video_provider : nil,
            thumbnail_url: extract_thumbnail_url(video)
          }
        end

        def localize_category(category, locale)
          {
            id: category.id,
            slug: category.slug,
            name: extract_locale(category.name, locale),
            description: extract_locale(category.description, locale)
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
          return value unless value.is_a?(Hash)

          # Try requested locale, then fallback to 'en', then first available
          value[locale] || value[locale.to_sym] ||
            value["en"] || value[:en] ||
            value.values.first
        end

        def extract_thumbnail_url(video)
          # For YouTube videos, generate thumbnail URL
          if video.respond_to?(:video_provider) && video.video_provider == "youtube" &&
             video.respond_to?(:video_external_id) && video.video_external_id
            "https://img.youtube.com/vi/#{video.video_external_id}/maxresdefault.jpg"
          elsif video.respond_to?(:thumbnail_data) && video.thumbnail_data
            # Shrine attachment - would need proper URL generation
            nil
          end
        end
      end
    end
  end
end
