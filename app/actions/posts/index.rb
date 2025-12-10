# frozen_string_literal: true

module BlogAm
  module Actions
    module Posts
      class Index < BlogAm::Action
        include Deps[
          "repos.post_repo",
          "repos.site_setting_repo",
          "repos.partner_repo",
          "repos.tag_repo",
          "services.theme_renderer"
        ]

        def handle(request, response)
          locale = set_locale_from_session(request)
          page = (request.params[:page] || 1).to_i
          per_page = 10

          # Get filter params from URL
          filter_years = Array(request.params[:year]).compact.reject(&:empty?)
          filter_tags = Array(request.params[:tag]).compact.reject(&:empty?)

          posts = post_repo.published_paginated(page: page, per_page: per_page, years: filter_years, tags: filter_tags)
          total_posts = post_repo.published_count_filtered(years: filter_years, tags: filter_tags)
          site_settings = site_setting_repo.all_as_hash
          partners = partner_repo.all_active

          # Get all tags for filter dropdown
          all_tags = tag_repo.all_with_content

          # Get tags for all posts (batch load)
          post_ids = posts.map(&:id)
          post_tags = tag_repo.for_taggables("Post", post_ids)

          # Get available years for filter
          years = tag_repo.content_years("Post")

          html = theme_renderer.render("posts/index", {
                                         locale: locale,
                                         available_locales: ["en", "ua", "ru", "pl"],
                                         site: localize_site_settings(site_settings, locale),
                                         posts: posts.map { |p| localize_post(p, locale, post_tags[p.id] || []) },
                                         partners: partners.map { |p| localize_partner(p, locale) },
                                         tags: all_tags.map { |t| localize_tag(t, locale) },
                                         years: years,
                                         selected_years: filter_years,
                                         selected_tags: filter_tags,
                                         pagination: {
                                           current_page: page,
                                           per_page: per_page,
                                           total: total_posts,
                                           total_pages: [(total_posts.to_f / per_page).ceil, 1].max
                                         },
                                         current_path: request.path,
                                         body_class: "articlespage"
                                       })

          response.body = html
        end

        private

        def localize_post(post, locale, tags)
          {
            id: post.id,
            slug: post.slug,
            title: extract_locale(post.title, locale),
            subtitle: extract_locale(post.subtitle, locale),
            lead: extract_locale(post.lead, locale),
            published_at: post.published_at,
            views_count: post.respond_to?(:views_count) ? post.views_count : 0,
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
              value = JSON.parse(value.gsub("=>", ":"))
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
