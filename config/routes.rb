# frozen_string_literal: true

module BlogAm
  class Routes < Hanami::Routes
    # Blog routes
    root to: "home.index"

    # Posts
    get "/posts", to: "posts.index"
    get "/posts/", to: "posts.index"
    get "/posts/:slug", to: "posts.show"

    # Videos
    get "/videos", to: "videos.index"
    get "/videos/", to: "videos.index"
    get "/videos/:slug", to: "videos.show"

    # Photos
    get "/photos", to: "photos.index"
    get "/photos/", to: "photos.index"
    get "/photos/:slug", to: "photos.show"

    # Categories
    get "/categories/:slug", to: "categories.show"

    # Tags
    get "/tags/:slug", to: "tags.show"

    # Pages (about, contact, etc.)
    get "/pages/:slug", to: "pages.show"

    # Language switcher
    get "/locale/:locale", to: "locale.switch"

    # Search
    get "/search", to: "search.index"
  end
end
