# frozen_string_literal: true

require "securerandom"

FactoryBot.define do
  factory :video, class: Hash do
    skip_create

    id { SecureRandom.uuid }
    sequence(:slug) { |n| "video-#{n}" }
    title { { "en" => "Video Title", "ua" => "Назва відео", "ru" => "Название видео", "pl" => "Tytuł wideo" } }
    subtitle { { "en" => "Subtitle", "ua" => "Підзаголовок", "ru" => "Подзаголовок", "pl" => "Podtytuł" } }
    description { { "en" => "Description", "ua" => "Опис", "ru" => "Описание", "pl" => "Opis" } }
    video_url { "https://www.youtube.com/embed/dQw4w9WgXcQ" }
    video_provider { "youtube" }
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

    trait :vimeo do
      video_url { "https://player.vimeo.com/video/123456789" }
      video_provider { "vimeo" }
    end
  end
end
