# frozen_string_literal: true

require "securerandom"

FactoryBot.define do
  factory :partner, class: Hash do
    skip_create

    id { SecureRandom.uuid }
    sequence(:name) { |n| "Partner #{n}" }
    sequence(:slug) { |n| "partner-#{n}" }
    url { "https://example.com" }
    logo_svg { '<svg width="100" height="50"><text x="10" y="30">Logo</text></svg>' }
    description { { "en" => "Partner description", "ua" => "Опис партнера", "ru" => "Описание партнера", "pl" => "Opis partnera" } }
    sequence(:position) { |n| n }
    active { true }

    initialize_with { attributes }

    trait :inactive do
      active { false }
    end
  end
end
