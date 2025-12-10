# frozen_string_literal: true

require "securerandom"

FactoryBot.define do
  factory :page, class: Hash do
    skip_create

    id { SecureRandom.uuid }
    sequence(:slug) { |n| "page-#{n}" }
    title { { "en" => "Page Title", "ua" => "Заголовок сторінки", "ru" => "Заголовок страницы", "pl" => "Tytuł strony" } }
    content { { "en" => "<p>Content</p>", "ua" => "<p>Зміст</p>", "ru" => "<p>Содержание</p>", "pl" => "<p>Treść</p>" } }
    page_type { "general" }
    status { "published" }
    published_at { Time.now }
    show_in_menu { true }
    menu_position { 1 }
    author_id { nil }

    initialize_with { attributes }

    trait :about do
      slug { "about" }
      page_type { "about" }
    end

    trait :hidden do
      show_in_menu { false }
    end
  end
end
