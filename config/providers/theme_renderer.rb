# frozen_string_literal: true

# Provider for the ThemeRenderer service
# Configures and registers the Liquid theme renderer

Hanami.app.register_provider(:theme_renderer) do
  prepare do
    require "liquid"
  end

  start do
    require_relative "../../app/services/theme_renderer"

    # Get active theme path from settings or use default
    theme_path = target.root.join("themes", "default")

    renderer = BlogAm::Services::ThemeRenderer.new(
      theme_path: theme_path,
      layouts_path: "layouts",
      partials_path: "partials"
    )

    # Register under the key that matches Deps["services.theme_renderer"]
    target.register "services.theme_renderer", renderer
  end
end
