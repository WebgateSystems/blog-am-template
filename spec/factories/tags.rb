# frozen_string_literal: true

require "securerandom"

FactoryBot.define do
  factory :tag, class: Hash do
    skip_create

    id { SecureRandom.uuid }
    sequence(:slug) { |n| "tag-#{n}" }
    sequence(:name) { |n| "Tag #{n}" }
    taggings_count { 0 }

    initialize_with { attributes }

    trait :popular do
      taggings_count { 100 }
    end
  end
end
