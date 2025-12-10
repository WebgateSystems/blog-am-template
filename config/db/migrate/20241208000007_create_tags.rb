# frozen_string_literal: true

ROM::SQL.migration do
  change do
    create_table :tags do
      column :id, :uuid, default: Sequel.function(:gen_random_uuid), null: false, primary_key: true

      column :slug, String, null: false
      column :name, String, null: false # Tags are universal, not translated

      column :taggings_count, Integer, default: 0 # Counter cache

      column :created_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP
      column :updated_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP

      index :slug, unique: true
      index :name
    end
  end
end
