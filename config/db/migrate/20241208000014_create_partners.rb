# frozen_string_literal: true

ROM::SQL.migration do
  change do
    create_table :partners do
      # UUID primary key for security
      column :id, :uuid, default: Sequel.function(:uuid_generate_v4), primary_key: true

      # Partner info
      column :name, String, null: false
      column :slug, String, null: false, unique: true
      column :url, String
      column :logo_svg, :text  # SVG logo stored as text
      column :logo_url, String # Alternative: URL to external logo

      # Multilingual description (JSONB for Mobility-like pattern)
      column :description, :jsonb, default: Sequel.pg_jsonb({})

      # Display settings
      column :position, Integer, default: 0
      column :active, :boolean, default: true

      # Timestamps (Rails convention)
      column :created_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP
      column :updated_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP
    end

    # Indexes
    add_index :partners, :slug, unique: true
    add_index :partners, :position
    add_index :partners, :active
  end
end
