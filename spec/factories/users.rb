# frozen_string_literal: true

require "bcrypt"
require "securerandom"

FactoryBot.define do
  factory :user, class: Hash do
    skip_create

    id { SecureRandom.uuid }
    email { "user_#{SecureRandom.hex(4)}@example.com" }
    password_digest { BCrypt::Password.create("Password1") }
    name { "John" }
    surname { "Doe" }
    role { "author" }
    status { "active" }
    locale { "en" }
    bio { nil }

    initialize_with { attributes }

    trait :admin do
      role { "admin" }
      email { "admin@example.com" }
    end

    trait :author do
      role { "author" }
    end

    trait :inactive do
      status { "inactive" }
    end
  end
end
