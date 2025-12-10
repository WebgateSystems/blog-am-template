# frozen_string_literal: true

# Database rake tasks
# DATABASE_URL is set automatically from config/settings/*.yml in Rakefile

def hanami_db(*args)
  db_url = ENV.fetch("DATABASE_URL")
  puts "📦 Database: #{db_url.split("/").last}"

  Bundler.with_unbundled_env do
    Dir.chdir(File.expand_path("../..", __dir__)) do
      system({ "DATABASE_URL" => db_url }, "bundle", "exec", "hanami", "db", *args) ||
        abort("Failed: hanami db #{args.join(" ")}")
    end
  end
end

namespace :db do
  desc "Create the database"
  task(:create) { hanami_db("create") }

  desc "Drop the database"
  task(:drop) { hanami_db("drop") }

  desc "Run pending migrations"
  task(:migrate) { hanami_db("migrate") }

  desc "Rollback the last migration"
  task(:rollback) { hanami_db("rollback") }

  desc "Load seed data"
  task(:seed) { hanami_db("seed") }

  desc "Reset database (drop, create, migrate, seed)"
  task reset: [:drop, :create, :migrate, :seed]

  desc "Setup database (create, migrate, seed)"
  task setup: [:create, :migrate, :seed]

  desc "Recreate database (drop, create, migrate, seed)"
  task recreate: [:drop, :create, :migrate, :seed]

  desc "Show DATABASE_URL"
  task(:url) { puts ENV.fetch("DATABASE_URL", nil) }
end

task migrate: "db:migrate"
task seed: "db:seed"
