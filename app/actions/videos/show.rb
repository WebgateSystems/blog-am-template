# frozen_string_literal: true

module BlogAm
  module Actions
    module Videos
      class Show < BlogAm::Action
        include Deps[
          "repos.video_repo",
          "repos.tag_repo",
          "repos.comment_repo",
          "repos.partner_repo",
          "repos.site_setting_repo",
          "services.theme_renderer"
        ]

        def handle(request, response)
          locale = set_locale_from_session(request)
          slug = request.params[:slug]

          video = video_repo.find_by_slug(slug)

          if video.nil?
            response.status = 404
            response.body = "Video not found"
            return
          end

          # Increment views count once per session
          viewed_videos = request.session[:viewed_videos] ||= []
          unless viewed_videos.include?(video.id)
            video_repo.increment_views(video.id)
            viewed_videos << video.id
            request.session[:viewed_videos] = viewed_videos
            video = video_repo.find_by_slug(slug)
          end

          # Load tags
          tags = tag_repo.for_taggable("Video", video.id)

          # Load comments
          comments = comment_repo.for_commentable("Video", video.id)

          site_settings = site_setting_repo.all_as_hash
          partners = partner_repo.all_active

          html = theme_renderer.render("videos/show", {
                                         locale: locale,
                                         available_locales: ["en", "ua", "ru", "pl"],
                                         site: localize_site_settings(site_settings, locale),
                                         video: localize_video(video, locale, tags),
                                         comments: localize_comments(comments, locale),
                                         partners: partners.map { |p| localize_partner(p, locale) },
                                         current_path: request.path,
                                         body_class: "videopage"
                                       })

          response.body = html
        end

        private

        def localize_video(video, locale, tags = [])
          {
            id: video.id,
            slug: video.slug,
            title: extract_locale(video.title, locale),
            subtitle: extract_locale(video.subtitle, locale),
            description: extract_locale(video.description, locale),
            content: extract_locale(video.respond_to?(:content) ? video.content : nil, locale),
            published_at: video.published_at,
            video_url: video.respond_to?(:video_url) ? video.video_url : nil,
            video_provider: video.respond_to?(:video_provider) ? video.video_provider : nil,
            comments_count: video.comments_count || 0,
            views_count: video.views_count || 0,
            tags: tags.map { |t| { "name" => t[:name], "slug" => t[:slug] } }
          }
        end

        def localize_comments(comments, _locale)
          comments.map do |comment|
            {
              id: comment.id,
              author_name: comment.author_name,
              content: comment.content,
              created_at: comment.created_at,
              replies: if comment.respond_to?(:replies) && comment.replies
                         comment.replies.map do |r|
                           {
                             id: r.id,
                             author_name: r.author_name,
                             content: r.content,
                             created_at: r.created_at
                           }
                         end
                       else
                         []
                       end
            }
          end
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

          value[locale] || value[locale.to_sym] || value["en"] || value[:en] || value.values.first
        end
      end
    end
  end
end
