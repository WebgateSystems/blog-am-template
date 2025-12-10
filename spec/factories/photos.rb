# frozen_string_literal: true

require "securerandom"

FactoryBot.define do
  factory :photo, class: Hash do
    skip_create

    id { SecureRandom.uuid }
    sequence(:slug) { |n| "photo-#{n}" }
    title { { "en" => "Photo Gallery", "ua" => "Фотогалерея", "ru" => "Фотогалерея", "pl" => "Galeria zdjęć" } }
    subtitle { { "en" => "Subtitle", "ua" => "Підзаголовок", "ru" => "Подзаголовок", "pl" => "Podtytuł" } }
    description { { "en" => "Description", "ua" => "Опис", "ru" => "Описание", "pl" => "Opis" } }
    author_id { nil }
    category_id { nil }
    featured { false }
    archived { false }
    status { "published" }
    published_at { Time.now }
    views_count { 0 }
    comments_count { 0 }

    initialize_with { attributes }

    trait :featured do
      featured { true }
    end
  end
end
