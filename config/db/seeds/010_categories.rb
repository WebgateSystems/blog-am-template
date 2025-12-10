# frozen_string_literal: true

log "Creating categories..."

categories = relations[:categories]

if categories.count.zero?
  categories_data = [
    {
      slug: "politics",
      name: { "en" => "Politics", "ua" => "Політика", "ru" => "Политика", "pl" => "Polityka" },
      description: { "en" => "Political news and analysis", "ua" => "Політичні новини та аналітика", "ru" => "Политические новости и аналитика", "pl" => "Wiadomości polityczne i analizy" },
      category_type: "posts"
    },
    {
      slug: "crimea",
      name: { "en" => "Crimea", "ua" => "Крим", "ru" => "Крым", "pl" => "Krym" },
      description: { "en" => "News about Crimea", "ua" => "Новини про Крим", "ru" => "Новости о Крыме", "pl" => "Wiadomości o Krymie" },
      category_type: "general"
    },
    {
      slug: "ukraine",
      name: { "en" => "Ukraine", "ua" => "Україна", "ru" => "Украина", "pl" => "Ukraina" },
      description: { "en" => "News about Ukraine", "ua" => "Новини про Україну", "ru" => "Новости об Украине", "pl" => "Wiadomości o Ukrainie" },
      category_type: "general"
    },
    {
      slug: "media",
      name: { "en" => "Media", "ua" => "Медіа", "ru" => "Медиа", "pl" => "Media" },
      description: { "en" => "Media and journalism", "ua" => "Медіа та журналістика", "ru" => "Медиа и журналистика", "pl" => "Media i dziennikarstwo" },
      category_type: "videos"
    }
  ]

  categories_data.each do |cat_data|
    id = SecureRandom.uuid
    categories.insert(
      id: id,
      slug: cat_data[:slug],
      name: Sequel.pg_jsonb(cat_data[:name]),
      description: Sequel.pg_jsonb(cat_data[:description]),
      category_type: cat_data[:category_type]
    )
    seed_state[:category_ids][cat_data[:slug]] = id
  end

  log "  Created #{categories.count} categories"
else
  categories.to_a.each { |c| seed_state[:category_ids][c[:slug]] = c[:id] }
  log "  Categories already exist, skipping..."
end
