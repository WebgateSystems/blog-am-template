# frozen_string_literal: true

require "liquid"

module BlogAm
  module Services
    # Service for rendering Liquid templates from themes
    # Provides a framework-agnostic way to render themes that can be used
    # in both Hanami and Rails
    class ThemeRenderer
      ALLOWED_TAGS = [
        "assign", "capture", "case", "comment", "cycle", "decrement",
        "for", "if", "ifchanged", "include", "increment", "raw",
        "tablerow", "unless"
      ].freeze

      def initialize(theme_path: nil, layouts_path: "layouts", partials_path: "partials")
        # Default to themes/default if no path provided
        theme_path ||= Hanami.app.root.join("themes", "default")
        @theme_path = Pathname.new(theme_path)
        @layouts_path = layouts_path
        @partials_path = partials_path
        @file_system = ThemeFileSystem.new(@theme_path, @partials_path)
        @environment = build_liquid_environment
      end

      # Render raw Liquid template string
      # @param template_string [String] Liquid template code
      # @param assigns [Hash] Variables to pass to the template
      # @return [String] Rendered HTML
      def render_string(template_string, assigns = {})
        render_liquid(template_string, assigns)
      end

      # Render a template with the given assigns
      # @param template_name [String] Name of the template (e.g., "index", "post")
      # @param assigns [Hash] Variables to pass to the template
      # @param layout [String, nil] Layout to wrap the content (nil for no layout)
      # @return [String] Rendered HTML
      def render(template_name, assigns = {}, layout: "application")
        template_content = read_template(template_name)
        content = render_liquid(template_content, assigns)

        if layout
          layout_content = read_layout(layout)
          render_liquid(layout_content, assigns.merge("content" => content))
        else
          content
        end
      end

      # Render a partial
      # @param partial_name [String] Name of the partial (e.g., "header", "footer")
      # @param assigns [Hash] Variables to pass to the partial
      # @return [String] Rendered HTML
      def render_partial(partial_name, assigns = {})
        partial_content = read_partial(partial_name)
        render_liquid(partial_content, assigns)
      end

      # Check if a template exists
      def template_exists?(template_name)
        template_path(template_name).exist?
      end

      # Check if a layout exists
      def layout_exists?(layout_name)
        layout_path(layout_name).exist?
      end

      private

      def build_liquid_environment
        Liquid::Environment.build do |environment|
          environment.file_system = @file_system
          environment.error_mode = :strict

          # Register custom filters
          environment.register_filter(BlogFilters)
          environment.register_filter(UrlFilters)
          environment.register_filter(I18nFilters)
          environment.register_filter(DateFilters)
          environment.register_filter(AssetFilters)
        end
      end

      def render_liquid(content, assigns)
        template = Liquid::Template.parse(content, environment: @environment)
        # Don't use strict_variables in development - allows easier debugging
        template.render(prepare_assigns(assigns))
      rescue Liquid::Error => e
        handle_liquid_error(e)
      end

      def read_template(name)
        path = template_path(name)
        raise TemplateNotFound, "Template not found: #{name}" unless path.exist?

        path.read
      end

      def read_layout(name)
        path = layout_path(name)
        raise LayoutNotFound, "Layout not found: #{name}" unless path.exist?

        path.read
      end

      def read_partial(name)
        path = partial_path(name)
        raise PartialNotFound, "Partial not found: #{name}" unless path.exist?

        path.read
      end

      def template_path(name)
        @theme_path.join("#{name}.liquid")
      end

      def layout_path(name)
        @theme_path.join(@layouts_path, "#{name}.liquid")
      end

      def partial_path(name)
        @theme_path.join(@partials_path, "#{name}.liquid")
      end

      def prepare_assigns(hash)
        hash.transform_keys(&:to_s).transform_values do |value|
          convert_value(value)
        end
      end

      def convert_value(value)
        case value
        when Hash
          prepare_assigns(value)
        when Array
          value.map { |v| convert_value(v) }
        when ->(v) { v.respond_to?(:to_h) && !v.is_a?(String) }
          # Convert structs/objects to hashes for Liquid
          struct_to_hash(value)
        else
          value
        end
      end

      def struct_to_hash(struct)
        return struct unless struct.respond_to?(:to_h)

        hash = struct.to_h
        hash.transform_keys(&:to_s).transform_values do |value|
          convert_value(value)
        end
      end

      def handle_liquid_error(error)
        if Hanami.env == "development"
          "<div class='liquid-error'>Liquid Error: #{error.message}</div>"
        else
          Hanami.app["logger"].error("Liquid rendering error: #{error.message}")
          ""
        end
      end

      # Custom errors
      class TemplateNotFound < StandardError; end
      class LayoutNotFound < StandardError; end
      class PartialNotFound < StandardError; end
    end

    # File system for Liquid's include tag
    class ThemeFileSystem
      def initialize(theme_path, partials_path)
        @theme_path = theme_path
        @partials_path = partials_path
      end

      def read_template_file(template_path)
        full_path = @theme_path.join(@partials_path, "#{template_path}.liquid")

        raise Liquid::FileSystemError, "Template not found: #{template_path}" unless full_path.exist?

        full_path.read
      end
    end

    # Custom Liquid filters for the blog
    module BlogFilters
      def truncate_words(input, words = 20, truncate_string = "...")
        return "" if input.nil?

        wordlist = input.to_s.split
        return input if wordlist.length <= words

        wordlist[0...words].join(" ") + truncate_string
      end

      def strip_html(input)
        input.to_s
          .gsub(%r{<br\s*/?>}i, " ") # <br> -> space
          .gsub(%r{</?(div|p|h[1-6]|li|tr|td|th|blockquote|span)[^>]*>}i, " ") # block/span tags -> space
          .gsub(/<[^>]*>/, "")                 # remove other tags
          .gsub(/\s+/, " ")                    # normalize whitespace
          .strip
      end

      def reading_time(input, words_per_minute = 200)
        return "1 min" if input.nil?

        words = strip_html(input).split.length
        minutes = (words.to_f / words_per_minute).ceil
        "#{minutes} min"
      end

      def markdown(input)
        # Placeholder - would use a markdown parser in production
        input.to_s
      end

      def excerpt(input, length = 200)
        text = strip_html(input.to_s)
        return text if text.length <= length

        "#{text[0...length].gsub(/\s+\S*$/, "")}..."
      end
    end

    module UrlFilters
      def post_url(slug)
        "/posts/#{slug}"
      end

      def video_url(slug)
        "/videos/#{slug}"
      end

      def photo_url(slug)
        "/photos/#{slug}"
      end

      def tag_url(slug)
        "/tags/#{slug}"
      end

      def category_url(slug)
        "/categories/#{slug}"
      end

      def page_url(slug)
        "/pages/#{slug}"
      end

      def search_url
        "/search"
      end

      def asset_url(path)
        "/assets/#{path}"
      end

      def image_url(path)
        "/uploads/images/#{path}"
      end
    end

    module I18nFilters
      def t(key)
        I18n.t(key, default: key.to_s)
      rescue StandardError
        # Return key if translation fails
        key.to_s
      end

      def localize(input, format = :default)
        return "" if input.nil?

        I18n.l(input, format: format)
      rescue I18n::MissingTranslationData
        input.to_s
      end

      def locale
        I18n.locale.to_s
      end
    end

    module DateFilters
      def date_format(input, format = "%d.%m.%Y")
        return "" if input.nil?

        case input
        when Time, DateTime, Date
          input.strftime(format)
        when String
          Time.parse(input).strftime(format)
        else
          input.to_s
        end
      rescue ArgumentError
        input.to_s
      end

      def time_ago(input)
        return "" if input.nil?

        time = input.is_a?(Time) ? input : Time.parse(input.to_s)
        seconds = (Time.now - time).to_i

        case seconds
        when 0..59 then "just now"
        when 60..3599 then "#{seconds / 60} minutes ago"
        when 3600..86_399 then "#{seconds / 3600} hours ago"
        when 86_400..604_799 then "#{seconds / 86_400} days ago"
        else date_format(input)
        end
      rescue ArgumentError
        input.to_s
      end
    end

    module AssetFilters
      def theme_asset(path)
        "/themes/#{@context["theme_slug"] || "default"}/assets/#{path}"
      end

      def stylesheet_tag(path)
        %(<link rel="stylesheet" href="#{theme_asset(path)}">)
      end

      def javascript_tag(path)
        %(<script src="#{theme_asset(path)}"></script>)
      end

      def image_tag(path, alt = "")
        %(<img src="#{theme_asset(path)}" alt="#{alt}">)
      end
    end
  end
end
