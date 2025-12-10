# frozen_string_literal: true

# Server and console rake tasks
# DATABASE_URL is set automatically from config/settings/*.yml in Rakefile

desc "Start development server (port 2300)"
task :server, [:port] do |_t, args|
  db_url = ENV.fetch("DATABASE_URL")
  port = args[:port] || 2300

  Bundler.with_unbundled_env do
    Dir.chdir(File.expand_path("../..", __dir__)) do
      exec({ "DATABASE_URL" => db_url }, "bundle", "exec", "puma", "-p", port.to_s)
    end
  end
end

task s: :server

desc "Start Hanami console"
task :console do
  db_url = ENV.fetch("DATABASE_URL")

  Bundler.with_unbundled_env do
    Dir.chdir(File.expand_path("../..", __dir__)) do
      exec({ "DATABASE_URL" => db_url }, "bundle", "exec", "hanami", "console")
    end
  end
end

task c: :console

desc "Show routes"
task :routes do
  db_url = ENV.fetch("DATABASE_URL")

  Bundler.with_unbundled_env do
    Dir.chdir(File.expand_path("../..", __dir__)) do
      system({ "DATABASE_URL" => db_url }, "bundle", "exec", "hanami", "routes")
    end
  end
end
