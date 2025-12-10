# frozen_string_literal: true

ROM::SQL.migration do
  change do
    # Liquid themes storage
    create_table :themes do
      column :id, :uuid, default: Sequel.function(:gen_random_uuid), null: false, primary_key: true

      column :name, String, null: false
      column :slug, String, null: false
      column :description, :text
      column :author, String
      column :version, String, default: "1.0.0"

      # Theme files stored in filesystem or S3, this is metadata
      column :path, String, null: false # Path to theme directory

      # Theme configuration (colors, fonts, etc.)
      column :config, :jsonb, default: Sequel.pg_jsonb({})

      # Preview image
      column :preview_image_data, :jsonb

      # Status
      column :status, String, null: false, default: "inactive" # inactive, active, default
      column :is_system, :boolean, default: false # Built-in themes can't be deleted

      column :created_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP
      column :updated_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP

      index :slug, unique: true
      index :status
    end
  end
end
