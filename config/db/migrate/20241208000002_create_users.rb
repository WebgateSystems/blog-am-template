# frozen_string_literal: true

ROM::SQL.migration do
  change do
    create_table :users do
      column :id, :uuid, default: Sequel.function(:gen_random_uuid), null: false, primary_key: true

      column :email, String, null: false, unique: true
      column :password_digest, String, null: false

      column :name, String
      column :surname, String
      column :bio, :text
      column :avatar_data, :jsonb # Shrine attachment

      column :role, String, null: false, default: "user" # user, author, admin
      column :locale, String, default: "uk" # Preferred locale
      column :timezone, String, default: "Europe/Kyiv"

      column :status, String, null: false, default: "active" # active, suspended, deleted
      column :last_login_at, DateTime
      column :last_login_ip, String

      column :created_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP
      column :updated_at, DateTime, null: false, default: Sequel::CURRENT_TIMESTAMP

      index :email, unique: true
      index :role
      index :status
    end
  end
end
