# frozen_string_literal: true

ROM::SQL.migration do
  change do
    create_table :categories do
      column :id, :uuid, default: Sequel.function(:gen_random_uuid), null: false, primary_key: true

      foreign_key :parent_id, :categories, type: :uuid, on_delete: :set_null

      column :slug, String, null: false
      column :position, Integer, default: 0

      # JSONB for multilingual content (Mobility-compatible pattern)
      # Structure: { "en": "Politics", "uk": "Політика", "ru": "Политика", "pl": "Polityka" }
      column :name, :jsonb, null: false, default: Sequel.pg_jsonb({})
      column :description, :jsonb, default: Sequel.pg_jsonb({})

      column :category_type, String, default: "general" # general, posts, videos, photos

      column :created_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP
      column :updated_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP

      index :slug, unique: true
      index :parent_id
      index :position
      index :category_type
    end
  end
end
