# frozen_string_literal: true

group :server do
  guard "puma",
        port: ENV.fetch("HANAMI_PORT", 2300),
        environment: ENV.fetch("HANAMI_ENV", "development") do
    # Hot reload: Guard watches these files and restarts Puma when they change
    # See: https://guides.hanamirb.org/app/code-reloading/
    watch(%r{^(app|config|lib|slices)(/[^/]+)*.(rb|erb|haml|slim)$}i)
  end
end
