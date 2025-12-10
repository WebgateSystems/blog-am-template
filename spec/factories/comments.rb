# frozen_string_literal: true

require "securerandom"

FactoryBot.define do
  factory :comment, class: Hash do
    skip_create

    id { SecureRandom.uuid }
    content { "This is a comment" }
    user_id { nil }
    parent_id { nil }
    commentable_type { "Post" }
    commentable_id { nil }
    guest_name { nil }
    guest_email { nil }
    status { "approved" }
    approved_at { Time.now }
    approved_by_id { nil }

    initialize_with { attributes }

    trait :pending do
      status { "pending" }
      approved_at { nil }
    end

    trait :guest do
      user_id { nil }
      guest_name { "Guest User" }
      guest_email { "guest@example.com" }
    end

    trait :reply do
      # parent_id should be set when using this trait
    end
  end
end
