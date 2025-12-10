# frozen_string_literal: true

module BlogAm
  module Actions
    module Categories
      class Show < BlogAm::Action
        include Deps[
          "repos.category_repo",
          "repos.post_repo",
          "repos.site_setting_repo",
          "services.theme_renderer"
        ]

        def handle(request, response)
          locale = set_locale_from_session(request)
          slug = request.params[:slug]

          category = category_repo.find_by_slug(slug)

          if category.nil?
            response.status = 404
            response.body = "Category not found"
            return
          end

          posts = post_repo.by_category(category.id, limit: 20)
          site_settings = site_setting_repo.all_as_hash

          html = theme_renderer.render("categories/show", {
                                         locale: locale,
                                         available_locales: ["en", "ua", "ru", "pl"],
                                         site: localize_site_settings(site_settings, locale),
                                         category: localize_category(category, locale),
                                         posts: posts.map { |p| localize_post(p, locale) },
                                         current_path: request.path
                                       })

          response.body = html
        end

        private

        def localize_category(category, locale)
          {
            id: category.id,
            slug: category.slug,
            name: extract_locale(category.name, locale),
            description: extract_locale(category.description, locale)
          }
        end

        def localize_post(post, locale)
          {
            id: post.id,
            slug: post.slug,
            title: extract_locale(post.title, locale),
            lead: extract_locale(post.lead, locale),
            published_at: post.published_at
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
