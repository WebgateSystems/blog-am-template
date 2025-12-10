# frozen_string_literal: true

require "securerandom"

FactoryBot.define do
  factory :site_setting, class: Hash do
    skip_create

    id { SecureRandom.uuid }
    sequence(:key) { |n| "setting_#{n}" }
    value { { "value" => "test" } }
    category { "general" }
    value_type { "string" }

    initialize_with { attributes }

    trait :json do
      value_type { "json" }
      value { { "en" => "English", "ua" => "Українська" } }
    end

    trait :boolean do
      value_type { "boolean" }
      value { { "value" => true } }
    end
  end
end
