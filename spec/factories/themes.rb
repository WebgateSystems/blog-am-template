# frozen_string_literal: true

require "securerandom"

FactoryBot.define do
  factory :theme, class: Hash do
    skip_create

    id { SecureRandom.uuid }
    sequence(:slug) { |n| "theme-#{n}" }
    name { "Default Theme" }
    description { "A default theme" }
    version { "1.0.0" }
    author { "System" }
    status { "inactive" }
    is_system { false }
    path { "themes/default" }

    initialize_with { attributes }

    trait :active do
      status { "active" }
    end

    trait :default do
      status { "default" }
      slug { "default" }
      is_system { true }
    end

    trait :system do
      is_system { true }
    end
  end
end
