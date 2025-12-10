# frozen_string_literal: true

log "Creating users..."

users = relations[:users]
return unless users.count.zero?

seed_state[:admin_id] = SecureRandom.uuid
seed_state[:author_id] = SecureRandom.uuid

users.insert(
  id: seed_state[:admin_id],
  email: "ayder@gmail.com",
  password_digest: BCrypt::Password.create("Password1"),
  name: "Айдер",
  surname: "Муждабаєв",
  role: "admin",
  status: "active",
  locale: "ua",
  bio: "Журналіст, правозахисник, генеральний директор телеканалу ATR"
)

users.insert(
  id: seed_state[:author_id],
  email: "john@example.com",
  password_digest: BCrypt::Password.create("Password1"),
  name: "John",
  surname: "Doe",
  role: "author",
  status: "active",
  locale: "en"
)

log "  Created #{users.count} users"
