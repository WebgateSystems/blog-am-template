# frozen_string_literal: true

require "securerandom"

FactoryBot.define do
  factory :category, class: Hash do
    skip_create

    id { SecureRandom.uuid }
    sequence(:slug) { |n| "category-#{n}" }
    name { { "en" => "Category", "ua" => "Категорія", "ru" => "Категория", "pl" => "Kategoria" } }
    description { { "en" => "Description", "ua" => "Опис", "ru" => "Описание", "pl" => "Opis" } }
    category_type { "posts" }

    initialize_with { attributes }

    trait :politics do
      slug { "politics" }
      name { { "en" => "Politics", "ua" => "Політика", "ru" => "Политика", "pl" => "Polityka" } }
    end

    trait :videos do
      category_type { "videos" }
    end
  end
end
