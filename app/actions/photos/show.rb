# frozen_string_literal: true

module BlogAm
  module Actions
    module Photos
      class Show < BlogAm::Action
        include Deps[
          "repos.photo_repo",
          "repos.tag_repo",
          "repos.comment_repo",
          "repos.partner_repo",
          "repos.site_setting_repo",
          "services.theme_renderer"
        ]

        def handle(request, response)
          locale = set_locale_from_session(request)
          slug = request.params[:slug]

          photo = photo_repo.find_by_slug(slug)

          if photo.nil?
            response.status = 404
            response.body = "Photo not found"
            return
          end

          # Increment views count once per session
          viewed_photos = request.session[:viewed_photos] ||= []
          unless viewed_photos.include?(photo.id)
            photo_repo.increment_views(photo.id)
            viewed_photos << photo.id
            request.session[:viewed_photos] = viewed_photos
            photo = photo_repo.find_by_slug(slug)
          end

          # Load tags
          tags = tag_repo.for_taggable("Photo", photo.id)

          # Load comments
          comments = comment_repo.for_commentable("Photo", photo.id)

          site_settings = site_setting_repo.all_as_hash
          partners = partner_repo.all_active

          html = theme_renderer.render("photos/show", {
                                         locale: locale,
                                         available_locales: ["en", "ua", "ru", "pl"],
                                         site: localize_site_settings(site_settings, locale),
                                         photo: localize_photo(photo, locale, tags),
                                         comments: localize_comments(comments, locale),
                                         partners: partners.map { |p| localize_partner(p, locale) },
                                         current_path: request.path,
                                         body_class: "photopage"
                                       })

          response.body = html
        end

        private

        def localize_photo(photo, locale, tags)
          {
            id: photo.id,
            slug: photo.slug,
            title: extract_locale(photo.title, locale),
            subtitle: extract_locale(photo.respond_to?(:subtitle) ? photo.subtitle : nil, locale),
            description: extract_locale(photo.description, locale),
            published_at: photo.published_at,
            photos_count: photo.respond_to?(:photos_count) ? photo.photos_count : 1,
            comments_count: photo.comments_count || 0,
            views_count: photo.views_count || 0,
            tags: tags.map { |t| { "name" => t[:name], "slug" => t[:slug] } },
            images: extract_images(photo)
          }
        end

        def extract_images(photo)
          # If photo has image_data with multiple images, extract them
          if photo.respond_to?(:image_data) && photo.image_data.is_a?(Hash)
            images = photo.image_data["images"] || []
            images.map { |img| { "url" => img["url"], "alt" => img["alt"] } }
          else
            []
          end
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
