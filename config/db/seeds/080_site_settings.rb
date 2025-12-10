# frozen_string_literal: true

log "Creating site settings..."

site_settings = relations[:site_settings]

return unless site_settings.count.zero?

default_settings = [
  # General
  { key: "site_name", value: { "en" => "Ayder Muzhdabaiev", "ua" => "Айдер Муждабаєв", "ru" => "Айдер Муждабаев", "pl" => "Ajder Mużdabajew" }, category: "general", value_type: "json" },
  { key: "site_tagline", value: { "en" => "Journalist", "ua" => "Журналіст", "ru" => "Журналист", "pl" => "Dziennikarz" }, category: "general", value_type: "json" },
  { key: "default_locale", value: "ua", category: "general", value_type: "string" },
  { key: "available_locales", value: ["en", "ua", "ru", "pl"], category: "general", value_type: "json" },
  { key: "posts_per_page", value: 10, category: "general", value_type: "integer" },
  { key: "comments_enabled", value: true, category: "general", value_type: "boolean" },
  { key: "comments_moderation", value: true, category: "general", value_type: "boolean" },

  # SEO
  { key: "site_description", value: { "en" => "Personal blog of Ayder Muzhdabaiev", "ua" => "Особистий блог Айдера Муждабаєва", "ru" => "Личный блог Айдера Муждабаева", "pl" => "Osobisty blog Ajdera Muzhdabajewa" }, category: "seo", value_type: "json" },
  { key: "analytics_id", value: "", category: "seo", value_type: "string" },

  # Social media - Ayder Muzhdabaev official profiles
  { key: "facebook_url", value: "https://www.facebook.com/aider.muzhdabaiev", category: "social", value_type: "string" },
  { key: "youtube_url", value: "https://www.youtube.com/@AyderMuzhdabaev", category: "social", value_type: "string" },
  { key: "instagram_url", value: "https://www.instagram.com/aydermuzhdabaev/", category: "social", value_type: "string" },
  { key: "threads_url", value: "https://www.threads.com/@aydermuzhdabaev", category: "social", value_type: "string" },
  { key: "bluesky_url", value: "https://bsky.app/profile/ayder.bsky.social", category: "social", value_type: "string" },

  # Appearance
  { key: "active_theme", value: "default", category: "appearance", value_type: "string" }
]

default_settings.each do |setting|
  json_value = case setting[:value]
               when Hash, Array then setting[:value]
               else { "value" => setting[:value] }
               end

  site_settings.insert(
    id: SecureRandom.uuid,
    key: setting[:key],
    value: Sequel.pg_jsonb(json_value),
    category: setting[:category],
    value_type: setting[:value_type]
  )
end

log "  Created #{site_settings.count} site settings"
