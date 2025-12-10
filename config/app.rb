# frozen_string_literal: true

require "hanami"

module BlogAm
  class App < Hanami::App
    # Logger configuration
    if Hanami.env?(:test)
      # Suppress SQL logging in tests for cleaner output
      config.logger.level = :error
    else
      config.logger.stream = $stdout
    end

    # Middleware
    config.middleware.use :body_parser, :json

    # Serve theme assets (static files from themes directory)
    config.middleware.use Rack::Static,
                          urls: ["/themes"],
                          root: "."

    # Actions configuration
    config.actions.format :html
    config.actions.sessions = :cookie, {
      key: "blog_am.session",
      secret: ENV.fetch("SESSION_SECRET") { "dev-secret-key-change-in-production" * 2 },
      expire_after: 86_400 * 30 # 30 days
    }

    # Serve assets in development
    config.assets.serve = true if Hanami.env?(:development)
  end
end
