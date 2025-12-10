# frozen_string_literal: true

log "Creating photos..."

photos = relations[:photos]
taggings = relations[:taggings]
tags = relations[:tags]

return unless photos.count.zero?

admin_id = seed_state[:admin_id] || relations[:users].where(email: "ayder@gmail.com").one&.[](:id)
category_ids = seed_state[:category_ids]
tag_ids = seed_state[:tag_ids]

photos_data = [
  {
    slug: "military-realism-blitzkrieg-1",
    title: {
      "en" => "We will not assess the military realism of this \"blitzkrieg\"",
      "ua" => "Не будемо оцінювати військову реалістичність цього \"бліцкригу\"",
      "ru" => "Не будем оценивать военную реалистичность этого \"блицкрига\"",
      "pl" => "Nie będziemy oceniać realizmu wojskowego tego \"blitzkriegu\""
    },
    subtitle: {
      "en" => "Military realism",
      "ua" => "Військова реалістичність",
      "ru" => "Военная реалистичность",
      "pl" => "Realizm wojskowy"
    },
    description: {
      "en" => "Military realism of the blitzkrieg threat analysis",
      "ua" => "Військова реалістичність аналізу загрози блискавичної війни",
      "ru" => "Военная реалистичность анализа угрозы блицкрига",
      "pl" => "Realizm wojskowy analizy zagrożenia blitzkriegiem"
    },
    featured: true,
    status: "published",
    published_at: Time.new(2015, 5, 15),
    category_slug: "crimea",
    tag_slugs: ["krym", "ukraina", "covid", "pandemia"]
  },
  {
    slug: "military-realism-blitzkrieg-2",
    title: {
      "en" => "We will not assess the military realism",
      "ua" => "Не будемо оцінювати військову реалістичність",
      "ru" => "Не будем оценивать военную реалистичность",
      "pl" => "Nie będziemy oceniać realizmu wojskowego"
    },
    subtitle: {
      "en" => "Military realism",
      "ua" => "Військова реалістичність",
      "ru" => "Военная реалистичность",
      "pl" => "Realizm wojskowy"
    },
    description: {
      "en" => "Military realism analysis",
      "ua" => "Аналіз військової реалістичності",
      "ru" => "Анализ военной реалистичности",
      "pl" => "Analiza realizmu wojskowego"
    },
    featured: false,
    status: "published",
    published_at: Time.new(2016, 5, 15),
    category_slug: "crimea",
    tag_slugs: ["krym", "ukraina", "politics", "pandemia"]
  },
  {
    slug: "military-realism-3",
    title: {
      "en" => "We will not assess the military",
      "ua" => "Не будемо оцінювати військову",
      "ru" => "Не будем оценивать военную",
      "pl" => "Nie będziemy oceniać wojska"
    },
    subtitle: {
      "en" => "Military realism",
      "ua" => "Військова реалістичність",
      "ru" => "Военная реалистичность",
      "pl" => "Realizm wojskowy"
    },
    description: {
      "en" => "Military analysis",
      "ua" => "Військовий аналіз",
      "ru" => "Военный анализ",
      "pl" => "Analiza wojskowa"
    },
    featured: false,
    status: "published",
    published_at: Time.new(2017, 5, 15),
    category_slug: "ukraine",
    tag_slugs: ["war", "freedom"]
  }
]

photos_data.each do |photo_data|
  id = SecureRandom.uuid
  category_id = category_ids[photo_data[:category_slug]]
  photo_tag_slugs = photo_data[:tag_slugs] || []

  photos.insert(
    id: id,
    slug: photo_data[:slug],
    title: Sequel.pg_jsonb(photo_data[:title]),
    subtitle: Sequel.pg_jsonb(photo_data[:subtitle]),
    description: Sequel.pg_jsonb(photo_data[:description]),
    author_id: admin_id,
    category_id: category_id,
    featured: photo_data[:featured],
    status: photo_data[:status],
    published_at: photo_data[:published_at],
    published_by_id: admin_id
  )

  seed_state[:photo_ids] << id

  # Create taggings
  photo_tag_slugs.each do |tag_slug|
    next unless tag_ids[tag_slug]

    taggings.insert(
      id: SecureRandom.uuid,
      tag_id: tag_ids[tag_slug],
      taggable_type: "Photo",
      taggable_id: id
    )
    tags.where(id: tag_ids[tag_slug]).update(taggings_count: Sequel[:taggings_count] + 1)
  end
end

log "  Created #{photos.count} photos"
