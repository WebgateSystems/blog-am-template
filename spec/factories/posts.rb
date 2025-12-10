# frozen_string_literal: true

require "securerandom"

FactoryBot.define do
  factory :post, class: Hash do
    skip_create

    id { SecureRandom.uuid }
    sequence(:slug) { |n| "post-#{n}" }
    title { { "en" => "Post Title", "ua" => "Заголовок", "ru" => "Заголовок", "pl" => "Tytuł" } }
    subtitle { { "en" => "Subtitle", "ua" => "Підзаголовок", "ru" => "Подзаголовок", "pl" => "Podtytuł" } }
    lead { { "en" => "Lead text", "ua" => "Лід", "ru" => "Лид", "pl" => "Lead" } }
    content { { "en" => "<p>Content</p>", "ua" => "<p>Зміст</p>", "ru" => "<p>Содержание</p>", "pl" => "<p>Treść</p>" } }
    author_id { nil }
    category_id { nil }
    featured { false }
    archived { false }
    status { "published" }
    published_at { Time.now }
    views_count { 0 }
    comments_count { 0 }
    source_name { nil }
    source_url { nil }

    initialize_with { attributes }

    trait :featured do
      featured { true }
    end

    trait :draft do
      status { "draft" }
      published_at { nil }
    end

    trait :archived do
      archived { true }
    end

    trait :with_source do
      source_name { "Українська правда" }
      source_url { "https://www.pravda.com.ua/example" }
    end
  end
end
