# frozen_string_literal: true

log "Creating tags..."

tags = relations[:tags]

if tags.count.zero?
  tags_data = [
    { slug: "krym", name: "Krym" },
    { slug: "ukraina", name: "Ukraina" },
    { slug: "atr", name: "ATR" },
    { slug: "putin", name: "Putin" },
    { slug: "zelenskyy", name: "Zelenskyy" },
    { slug: "war", name: "War" },
    { slug: "freedom", name: "Freedom" },
    { slug: "dzhemilev", name: "Dzhemilev" },
    { slug: "covid", name: "COVID" },
    { slug: "pandemia", name: "Pandemia" },
    { slug: "politics", name: "Politics" }
  ]

  tags_data.each do |tag_data|
    id = SecureRandom.uuid
    tags.insert(id: id, slug: tag_data[:slug], name: tag_data[:name])
    seed_state[:tag_ids][tag_data[:slug]] = id
  end

  log "  Created #{tags.count} tags"
else
  tags.to_a.each { |t| seed_state[:tag_ids][t[:slug]] = t[:id] }
  log "  Tags already exist, skipping..."
end
