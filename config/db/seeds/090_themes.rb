# frozen_string_literal: true

log "Creating themes..."

themes = relations[:themes]

return unless themes.count.zero?

themes.insert(
  id: SecureRandom.uuid,
  name: "Default",
  slug: "default",
  description: "Default blog theme based on the original Ayder Muzhdabaiev blog design",
  author: "LibreMedia",
  version: "1.0.0",
  path: "themes/default",
  config: Sequel.pg_jsonb({
                            primary_color: "#000000",
                            accent_color: "#ff0000",
                            font_family: "Fira Sans Extra Condensed",
                            layout: "wide"
                          }),
  status: "default",
  is_system: true
)

log "  Created #{themes.count} themes"
