# frozen_string_literal: true

module BlogAm
  module Actions
    module Posts
      class Show < BlogAm::Action
        include Deps[
          "repos.post_repo",
          "repos.category_repo",
          "repos.site_setting_repo",
          "repos.partner_repo",
          "repos.tag_repo",
          "repos.comment_repo",
          "services.theme_renderer"
        ]

        def handle(request, response)
          locale = set_locale_from_session(request)
          slug = request.params[:slug]

          post = post_repo.find_by_slug(slug)

          if post.nil?
            response.status = 404
            response.body = "Post not found"
            return
          end

          # Increment views count once per session
          viewed_posts = request.session[:viewed_posts] ||= []
          unless viewed_posts.include?(post.id)
            post_repo.increment_views(post.id)
            viewed_posts << post.id
            request.session[:viewed_posts] = viewed_posts
            # Reload post to get updated views_count
            post = post_repo.find_by_slug(slug)
          end

          # Get related posts
          related_posts = post_repo.related_to(post, limit: 3)
          categories = category_repo.all_with_posts
          site_settings = site_setting_repo.all_as_hash
          partners = partner_repo.all_active

          # Get tags for this post
          post_tags = tag_repo.for_taggable("Post", post.id)

          # Get comments for this post
          comments = comment_repo.for_commentable("Post", post.id)
          comments_count = comment_repo.count_for_commentable("Post", post.id)

          html = theme_renderer.render("post", {
                                         locale: locale,
                                         available_locales: ["en", "ua", "ru", "pl"],
                                         site: localize_site_settings(site_settings, locale),
                                         post: localize_post(post, locale, post_tags, comments_count),
                                         related_posts: related_posts.map { |p| localize_post(p, locale, [], 0) },
                                         categories: categories,
                                         partners: partners.map { |p| localize_partner(p, locale) },
                                         comments: comments.map { |c| localize_comment(c) },
                                         current_path: request.path,
                                         body_class: "articlespage"
                                       })

          response.body = html
        end

        private

        def localize_post(post, locale, tags, comments_count = 0)
          {
            id: post.id,
            slug: post.slug,
            title: extract_locale(post.title, locale),
            subtitle: extract_locale(post.subtitle, locale),
            lead: extract_locale(post.lead, locale),
            content: extract_locale(post.content, locale),
            published_at: post.published_at,
            views_count: post.respond_to?(:views_count) ? post.views_count : 0,
            comments_count: comments_count,
            featured_image_url: post.respond_to?(:featured_image_url) ? post.featured_image_url : nil,
            tags: tags.map { |t| { slug: t[:slug] || t.slug, name: t[:name] || t.name } },
            source_name: extract_source_value(post, :source_name),
            source_url: extract_source_value(post, :source_url)
          }
        end

        def localize_comment(comment)
          # Handle both hash and object
          if comment.is_a?(Hash)
            {
              id: comment[:id],
              content: comment[:content],
              created_at: comment[:created_at],
              user_name: comment[:user_name],
              guest_name: comment[:guest_name],
              replies: (comment[:replies] || []).map { |r| localize_comment(r) }
            }
          else
            {
              id: comment.id,
              content: comment.content,
              created_at: comment.created_at,
              user_name: extract_user_name(comment),
              guest_name: comment.guest_name,
              replies: []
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
                          elsif value.is_a?(Hash) && value.key?(locale.to_s)
                            value[locale.to_s]
                          elsif value.is_a?(Hash) && value.key?("value")
                            value["value"]
                          else
                            value
                          end
          end
          result
        end

        def extract_source_value(post, field)
          return nil unless post.respond_to?(field)

          value = post.send(field)
          return nil if value.nil?
          return nil if value.respond_to?(:empty?) && value.empty?
          return nil if value.is_a?(Hash) && value.empty?

          str = value.to_s.strip
          str.empty? ? nil : str
        end

        def extract_user_name(comment)
          return nil unless comment.respond_to?(:user) && comment.user

          "#{comment.user.name} #{comment.user.surname}"
        end

        def extract_locale(value, locale)
          return value if value.nil?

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
