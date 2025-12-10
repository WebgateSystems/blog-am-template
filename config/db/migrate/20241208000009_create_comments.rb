# frozen_string_literal: true

ROM::SQL.migration do
  change do
    create_table :comments do
      column :id, :uuid, default: Sequel.function(:gen_random_uuid), null: false, primary_key: true

      foreign_key :user_id, :users, type: :uuid, on_delete: :set_null # Can be null for guest comments
      foreign_key :parent_id, :comments, type: :uuid, on_delete: :cascade # For nested comments

      # Polymorphic association (Rails-compatible)
      column :commentable_type, String, null: false # "Post", "Video", "Photo"
      column :commentable_id, :uuid, null: false

      # Guest info (when user_id is null)
      column :guest_name, String
      column :guest_email, String

      # Content (JSONB for multilingual if needed, but usually single-language)
      column :content, :text, null: false

      # Moderation
      column :status, String, null: false, default: "pending" # pending, approved, spam, deleted
      column :approved_at, DateTime
      foreign_key :approved_by_id, :users, type: :uuid, on_delete: :set_null

      # Metadata
      column :ip_address, String
      column :user_agent, String

      column :created_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP
      column :updated_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP

      index [:commentable_type, :commentable_id]
      index :user_id
      index :parent_id
      index :status
      index :created_at
    end
  end
end
