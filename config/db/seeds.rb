# frozen_string_literal: true

# Seeds for BlogAm - Multilingual blog platform
# Languages: EN (English), UA (Ukrainian), RU (Russian), PL (Polish)
#
# Run with: bundle exec rake db:seed

require "bcrypt"
require "securerandom"

# Helper to log seed progress
def log(message)
  puts "→ #{message}"
end

# Helper to generate slug from text
def slugify(text)
  text.to_s.downcase
    .gsub(/[^\w\s-]/, "")
    .gsub(/[\s_-]+/, "-")
    .gsub(/^-|-$/, "")[0..60]
end

# Get relations - will be used by all seed files
def relations
  @relations ||= {
    users: Hanami.app["relations.users"],
    categories: Hanami.app["relations.categories"],
    tags: Hanami.app["relations.tags"],
    posts: Hanami.app["relations.posts"],
    videos: Hanami.app["relations.videos"],
    photos: Hanami.app["relations.photos"],
    taggings: Hanami.app["relations.taggings"],
    comments: Hanami.app["relations.comments"],
    site_settings: Hanami.app["relations.site_settings"],
    pages: Hanami.app["relations.pages"],
    themes: Hanami.app["relations.themes"],
    partners: Hanami.app["relations.partners"]
  }
end

# Shared state for IDs across seed files
def seed_state
  @seed_state ||= {
    admin_id: nil,
    author_id: nil,
    category_ids: {},
    tag_ids: {},
    post_ids: [],
    video_ids: [],
    photo_ids: []
  }
end

puts "=" * 50
puts "Seeding database..."
puts "=" * 50

# Load all seed files in order
Dir[File.join(__dir__, "seeds", "*.rb")].each do |seed_file|
  load seed_file
end

puts ""
puts "=" * 50
puts "Seeding completed!"
puts "=" * 50
puts ""
puts "Summary:"
puts "  - Users: #{relations[:users].count}"
puts "  - Categories: #{relations[:categories].count}"
puts "  - Tags: #{relations[:tags].count}"
puts "  - Posts: #{relations[:posts].count}"
puts "  - Videos: #{relations[:videos].count}"
puts "  - Photos: #{relations[:photos].count}"
puts "  - Comments: #{relations[:comments].count}"
puts "  - Pages: #{relations[:pages].count}"
puts "  - Site Settings: #{relations[:site_settings].count}"
puts "  - Themes: #{relations[:themes].count}"
puts "  - Partners: #{relations[:partners].count}"
