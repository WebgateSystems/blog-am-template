# frozen_string_literal: true

require "database_cleaner-sequel"

# Clean the database around db-tagged examples
RSpec.configure do |config|
  config.before(:suite) do
    # Get the actual Sequel database connection from Hanami
    db = Hanami.app["db.gateway"].connection
    DatabaseCleaner[:sequel, db: db].strategy = :transaction
    DatabaseCleaner[:sequel, db: db].clean_with(:truncation)
  end

  config.around(:each, :db) do |example|
    db = Hanami.app["db.gateway"].connection
    DatabaseCleaner[:sequel, db: db].cleaning do
      example.run
    end
  end
end
