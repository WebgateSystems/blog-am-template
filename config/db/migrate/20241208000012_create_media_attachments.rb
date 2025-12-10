# frozen_string_literal: true

ROM::SQL.migration do
  change do
    # Separate table for additional media attachments (galleries, multiple images in posts, etc.)
    create_table :media_attachments do
      column :id, :uuid, default: Sequel.function(:gen_random_uuid), null: false, primary_key: true

      # Polymorphic association
      column :attachable_type, String, null: false # "Post", "Video", "Photo", "Comment"
      column :attachable_id, :uuid, null: false

      column :attachment_type, String, null: false, default: "image" # image, video, document, audio

      # File data (Shrine)
      column :file_data, :jsonb, null: false

      # Metadata
      column :title, :jsonb, default: Sequel.pg_jsonb({}) # Multilingual
      column :alt_text, :jsonb, default: Sequel.pg_jsonb({})
      column :caption, :jsonb, default: Sequel.pg_jsonb({})

      column :position, Integer, default: 0 # For ordering in galleries

      column :created_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP
      column :updated_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP

      index [:attachable_type, :attachable_id]
      index :attachment_type
      index :position
    end
  end
end
