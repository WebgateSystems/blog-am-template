# frozen_string_literal: true

ROM::SQL.migration do
  change do
    # Site-wide settings
    create_table :site_settings do
      column :id, :uuid, default: Sequel.function(:gen_random_uuid), null: false, primary_key: true

      column :key, String, null: false
      column :value, :jsonb # Can store any type of value

      # Categorization
      column :category, String, default: "general" # general, appearance, seo, social, etc.

      # Metadata
      column :description, String
      column :value_type, String, default: "string" # string, integer, boolean, json, text

      column :created_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP
      column :updated_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP

      index :key, unique: true
      index :category
    end
  end
end
