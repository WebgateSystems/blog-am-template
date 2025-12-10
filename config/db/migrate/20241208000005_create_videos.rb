# frozen_string_literal: true

ROM::SQL.migration do
  change do
    create_table :videos do
      column :id, :uuid, default: Sequel.function(:gen_random_uuid), null: false, primary_key: true

      foreign_key :author_id, :users, type: :uuid, null: false, on_delete: :restrict
      foreign_key :category_id, :categories, type: :uuid, on_delete: :set_null

      column :slug, String, null: false

      # JSONB for multilingual content
      column :title, :jsonb, null: false, default: Sequel.pg_jsonb({})
      column :subtitle, :jsonb, default: Sequel.pg_jsonb({})
      column :description, :jsonb, default: Sequel.pg_jsonb({})

      # Video data
      column :video_data, :jsonb # Shrine attachment for uploaded videos
      column :video_url, String # External URL (YouTube, Vimeo, etc.)
      column :video_provider, String # youtube, vimeo, uploaded, etc.
      column :video_external_id, String # YouTube ID, Vimeo ID, etc.
      column :duration, Integer # Duration in seconds

      column :thumbnail_data, :jsonb # Shrine attachment

      # Flags
      column :featured, :boolean, default: false
      column :archived, :boolean, default: false

      # Publication workflow
      column :status, String, null: false, default: "draft"
      column :published_at, DateTime
      foreign_key :published_by_id, :users, type: :uuid, on_delete: :set_null

      # Metadata
      column :views_count, Integer, default: 0
      column :comments_count, Integer, default: 0

      # External source
      column :external_source, String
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
      index :video_provider
    end
  end
end
