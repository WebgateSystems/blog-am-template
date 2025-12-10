# frozen_string_literal: true

ROM::SQL.migration do
  change do
    # Static pages (About, Contact, Terms of Use, etc.)
    create_table :pages do
      column :id, :uuid, default: Sequel.function(:gen_random_uuid), null: false, primary_key: true

      foreign_key :author_id, :users, type: :uuid, on_delete: :set_null

      column :slug, String, null: false

      # JSONB for multilingual content
      column :title, :jsonb, null: false, default: Sequel.pg_jsonb({})
      column :content, :jsonb, default: Sequel.pg_jsonb({})
      column :meta_description, :jsonb, default: Sequel.pg_jsonb({})

      column :featured_image_data, :jsonb

      # Page type for special pages
      column :page_type, String, default: "custom" # custom, about, contact, terms, privacy

      column :status, String, null: false, default: "draft" # draft, published
      column :published_at, DateTime

      # Menu settings
      column :show_in_menu, :boolean, default: false
      column :menu_position, Integer, default: 0
      column :menu_title, :jsonb, default: Sequel.pg_jsonb({})

      column :created_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP
      column :updated_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP

      index :slug, unique: true
      index :page_type
      index :status
      index :show_in_menu
    end
  end
end
