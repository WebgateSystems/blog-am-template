# frozen_string_literal: true

module BlogAm
  module Actions
    module Tags
      class Show < BlogAm::Action
        include Deps[
          "repos.tag_repo",
          "repos.post_repo",
          "repos.video_repo",
          "repos.photo_repo",
          "repos.partner_repo",
          "repos.site_setting_repo",
          "services.theme_renderer"
        ]

        def handle(request, response)
          locale = set_locale_from_session(request)
          slug = request.params[:slug]

          tag = tag_repo.find_by_slug(slug)

          if tag.nil?
            response.status = 404
            response.body = "Tag not found"
            return
          end

          # Pobierz wszystkie materiały z tym tagiem
          posts = post_repo.by_tag_id(tag.id)
          videos = video_repo.by_tag_id(tag.id)
          photos = photo_repo.by_tag_id(tag.id)
          partners = partner_repo.all_active

          site_settings = site_setting_repo.all_as_hash

          html = theme_renderer.render("tags/show", {
                                         locale: locale,
                                         available_locales: ["en", "ua", "ru", "pl"],
                                         site: localize_site_settings(site_settings, locale),
                                         tag: localize_tag(tag, locale),
                                         posts: posts.map { |p| localize_post(p, locale) },
                                         videos: videos.map { |v| localize_video(v, locale) },
                                         photos: photos.map { |p| localize_photo(p, locale) },
                                         partners: partners.map { |p| localize_partner(p, locale) },
                                         total_count: posts.size + videos.size + photos.size,
                                         current_path: request.path,
                                         body_class: "tagpage"
                                       })

          response.body = html
        end

        private

        def localize_tag(tag, _locale)
          {
            "id" => tag.id,
            "slug" => tag.slug,
            "name" => tag.name # tagi nie są tłumaczone
          }
        end

        def localize_post(post, locale)
          {
            "id" => post.id,
            "slug" => post.slug,
            "title" => extract_locale(post.title, locale),
            "subtitle" => extract_locale(post.subtitle, locale),
            "lead" => extract_locale(post.lead, locale),
            "published_at" => post.published_at&.strftime("%d.%m.%Y"),
            "views_count" => post.views_count || 0,
            "comments_count" => post.comments_count || 0,
            "type" => "post"
          }
        end

        def localize_video(video, locale)
          {
            "id" => video.id,
            "slug" => video.slug,
            "title" => extract_locale(video.title, locale),
            "subtitle" => extract_locale(video.subtitle, locale),
            "description" => extract_locale(video.description, locale),
            "published_at" => video.published_at&.strftime("%d.%m.%Y"),
            "views_count" => video.views_count || 0,
            "comments_count" => video.comments_count || 0,
            "type" => "video"
          }
        end

        def localize_photo(photo, locale)
          {
            "id" => photo.id,
            "slug" => photo.slug,
            "title" => extract_locale(photo.title, locale),
            "subtitle" => extract_locale(photo.subtitle, locale),
            "description" => extract_locale(photo.description, locale),
            "published_at" => photo.published_at&.strftime("%d.%m.%Y"),
            "views_count" => photo.views_count || 0,
            "comments_count" => photo.comments_count || 0,
            "type" => "photo"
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
