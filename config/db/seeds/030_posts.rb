# frozen_string_literal: true

log "Creating posts..."

posts = relations[:posts]
taggings = relations[:taggings]
tags = relations[:tags]

return unless posts.count.zero?

admin_id = seed_state[:admin_id] || relations[:users].where(email: "ayder@gmail.com").one&.[](:id)
category_ids = seed_state[:category_ids]
tag_ids = seed_state[:tag_ids]

# Load posts data from YAML file for easier editing
posts_data_file = File.join(__dir__, "data", "posts.yml")
if File.exist?(posts_data_file)
  require "yaml"
  posts_data = YAML.load_file(posts_data_file, permitted_classes: [Time, Date, Symbol])
else
  # Fallback to inline data if YAML doesn't exist
  posts_data = load_inline_posts_data
end

def load_inline_posts_data
  [
    # DEMO POST - Секрети психології Путіна (featured)
    {
      slug: "secrets-of-putins-psychology",
      title: {
        "en" => "<span>Secrets</span><br>of Putin's Psychology",
        "ua" => "<span>Секрети</span><br>психології Путіна",
        "ru" => "<span>Секреты</span><br>психологии Путина",
        "pl" => "<span>Sekrety</span><br>psychologii Putina"
      },
      subtitle: {
        "en" => "Putin delivers an ultimatum to Zelensky",
        "ua" => "Путін ставить ультиматум Зеленському",
        "ru" => "Путин ставит ультиматум Зеленскому",
        "pl" => "Putin stawia ultimatum Zełenskiemu"
      },
      lead: {
        "en" => "Today at the press conference of the president, a representative of the TV channelization called \"NASH\" publicly broadcast to Vladimir Zelensky the lie that Lenur Islyamov is allegedly a citizen of Russia.",
        "ua" => "Сьогодні на прес-конференції президента представник телеканалізації під назвою \"НАШ\" публічно транслював Володимиру Зеленському неправду про те, що нібито Ленур Іслямов – громадянин Росії.",
        "ru" => "Поэтому сегодня на пресс-конференции президента представитель телеканализации под названием \"НАШ\" публично протранслировал Владимиру Зеленскому ложь о том, что якобы Ленур Ислямов – гражданин России.",
        "pl" => "Dlatego dziś na konferencji prasowej prezydenta przedstawiciel telekanalizacji o nazwie \"NASZ\" publicznie przekazał Władimirowi Zełenskiemu kłamstwo, że Lenur Isłamow jest rzekomo obywatelem Rosji."
      },
      content: {
        "en" => '<div class="section-article-item__paragraph site-text__bold-24">Today in Kyiv, another press conference of the President of Ukraine Volodymyr Zelensky was held.</div>',
        "ua" => '<div class="section-article-item__paragraph site-text__bold-24">Сьогодні в Києві відбулася чергова прес-конференція президента України Володимира Зеленського.</div>',
        "ru" => '<div class="section-article-item__paragraph site-text__bold-24">Сегодня в Киеве прошла очередная пресс-конференция президента Украины Владимира Зеленского.</div>',
        "pl" => '<div class="section-article-item__paragraph site-text__bold-24">Dziś w Kijowie odbyła się kolejna konferencja prasowa prezydenta Ukrainy Wołodymyra Zełenskiego.</div>'
      },
      featured: true,
      status: "published",
      published_at: Time.new(2020, 10, 14),
      category_slug: "politics",
      tag_slugs: ["krym", "ukraina"],
      source_name: "Blog Ajdera Mużdabajewa",
      source_url: "https://muzhdabaiev.com/posts/secrets-of-putins-psychology"
    }
  ]
end

posts_data.each do |post_data|
  post_data = post_data.transform_keys(&:to_sym)

  id = SecureRandom.uuid
  category_id = category_ids[post_data[:category_slug]]
  post_tag_slugs = post_data[:tag_slugs] || []

  posts.insert(
    id: id,
    slug: post_data[:slug],
    title: Sequel.pg_jsonb(post_data[:title]),
    subtitle: Sequel.pg_jsonb(post_data[:subtitle]),
    lead: Sequel.pg_jsonb(post_data[:lead]),
    content: Sequel.pg_jsonb(post_data[:content]),
    author_id: admin_id,
    category_id: category_id,
    featured: post_data[:featured] || false,
    status: post_data[:status] || "published",
    published_at: post_data[:published_at],
    published_by_id: admin_id,
    source_name: post_data[:source_name],
    source_url: post_data[:source_url]
  )

  seed_state[:post_ids] << id

  # Create taggings
  post_tag_slugs.each do |tag_slug|
    next unless tag_ids[tag_slug]

    taggings.insert(
      id: SecureRandom.uuid,
      tag_id: tag_ids[tag_slug],
      taggable_type: "Post",
      taggable_id: id
    )
    tags.where(id: tag_ids[tag_slug]).update(taggings_count: Sequel[:taggings_count] + 1)
  end
end

log "  Created #{posts.count} posts"
