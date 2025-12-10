# frozen_string_literal: true

ROM::SQL.migration do
  change do
    alter_table :posts do
      add_column :source_url, String
      add_column :source_name, String
    end
  end
end
