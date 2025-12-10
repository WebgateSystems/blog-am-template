# frozen_string_literal: true

ROM::SQL.migration do
  change do
    # Polymorphic join table for tags
    # Compatible with Rails' acts-as-taggable pattern
    create_table :taggings do
      column :id, :uuid, default: Sequel.function(:gen_random_uuid), null: false, primary_key: true

      foreign_key :tag_id, :tags, type: :uuid, null: false, on_delete: :cascade

      # Polymorphic association (Rails-compatible)
      column :taggable_type, String, null: false # "Post", "Video", "Photo"
      column :taggable_id, :uuid, null: false

      column :created_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP

      index [:taggable_type, :taggable_id]
      index :tag_id
      index [:tag_id, :taggable_type, :taggable_id], unique: true, name: :index_taggings_unique
    end
  end
end
