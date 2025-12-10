# frozen_string_literal: true

module BlogAm
  module Actions
    module Pages
      class Show < BlogAm::Action
        include Deps[
          "repos.page_repo",
          "repos.site_setting_repo",
          "repos.partner_repo",
          "services.theme_renderer"
        ]

        def handle(request, response)
          locale = set_locale_from_session(request)
          slug = request.params[:slug]

          page = page_repo.find_by_slug(slug)

          if page.nil?
            response.status = 404
            response.body = "Page not found"
            return
          end

          site_settings = site_setting_repo.all_as_hash
          partners = partner_repo.all_active

          html = theme_renderer.render("page", {
                                         locale: locale,
                                         available_locales: ["en", "ua", "ru", "pl"],
                                         site: localize_site_settings(site_settings, locale),
                                         page: localize_page(page, locale),
                                         partners: partners.map { |p| localize_partner(p, locale) },
                                         current_path: request.path
                                       })

          response.body = html
        end

        private

        def localize_page(page, locale)
          {
            id: page.id,
            slug: page.slug,
            title: extract_locale(page.title, locale),
            content: extract_locale(page.content, locale),
            page_type: page.page_type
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

          value[locale] || value[locale.to_sym] ||
            value["en"] || value[:en] ||
            value.values.first
        end
      end
    end
  end
end
