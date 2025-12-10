# frozen_string_literal: true

ROM::SQL.migration do
  change do
    create_table :posts do
      column :id, :uuid, default: Sequel.function(:gen_random_uuid), null: false, primary_key: true

      foreign_key :author_id, :users, type: :uuid, null: false, on_delete: :restrict
      foreign_key :category_id, :categories, type: :uuid, on_delete: :set_null

      column :slug, String, null: false

      # JSONB for multilingual content
      # Structure: { "en": "Title", "uk": "Заголовок", ... }
      column :title, :jsonb, null: false, default: Sequel.pg_jsonb({})
      column :subtitle, :jsonb, default: Sequel.pg_jsonb({})
      column :lead, :jsonb, default: Sequel.pg_jsonb({}) # Short intro/summary
      column :content, :jsonb, default: Sequel.pg_jsonb({}) # Main content (HTML/Markdown)
      column :keywords, :jsonb, default: Sequel.pg_jsonb({}) # SEO keywords

      column :featured_image_data, :jsonb # Shrine attachment
      column :og_image_data, :jsonb # Open Graph image

      # Flags
      column :featured, :boolean, default: false # "TOP" article
      column :archived, :boolean, default: false

      # Publication workflow
      column :status, String, null: false, default: "draft" # draft, pending, published, archived
      column :published_at, DateTime
      foreign_key :published_by_id, :users, type: :uuid, on_delete: :set_null

      # Metadata
      column :views_count, Integer, default: 0
      column :comments_count, Integer, default: 0

      # External source (for FB imports etc.)
      column :external_source, String # facebook, twitter, etc.
      column :external_id, String
      column :external_date, String

      column :created_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP
      column :updated_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP

      index :slug, unique: true
      index :author_id
      index :category_id
      index :status
      index :featured
      index :published_at
      index [:external_source, :external_id], unique: true, where: Sequel.lit("external_source IS NOT NULL")
    end
  end
end
