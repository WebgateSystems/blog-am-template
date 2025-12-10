# frozen_string_literal: true

require "dry/types"

module BlogAm
  module Types
    include Dry.Types()

    # UUID type
    UUID = Types::String.constrained(format: /\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i)

    # Locale type
    Locale = Types::String.enum("en", "uk", "ru", "pl")

    # Status types
    UserStatus = Types::String.enum("active", "suspended", "deleted")
    UserRole = Types::String.enum("user", "author", "admin")

    ContentStatus = Types::String.enum("draft", "pending", "published", "archived")
    CommentStatus = Types::String.enum("pending", "approved", "spam", "deleted")
    ThemeStatus = Types::String.enum("inactive", "active", "default")

    PageType = Types::String.enum("custom", "about", "contact", "terms", "privacy")
    CategoryType = Types::String.enum("general", "posts", "videos", "photos")

    AttachmentType = Types::String.enum("image", "video", "document", "audio")
    VideoProvider = Types::String.enum("youtube", "vimeo", "uploaded", "other")

    # Multilingual JSON structure
    # Example: { "en" => "Hello", "uk" => "Привіт", "ru" => "Привет", "pl" => "Cześć" }
    MultilingualHash = Types::Hash.map(Locale, Types::String.optional)
  end
end
