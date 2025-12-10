# frozen_string_literal: true

require "rack/test"

RSpec.shared_context "with Rack::Test" do
  # Define the app for Rack::Test requests
  let(:app) { Hanami.app }
end

RSpec.configure do |config|
  config.include Rack::Test::Methods, type: :request
  config.include_context "with Rack::Test", type: :request

  # Tag request specs as :db to enable database cleaning
  config.define_derived_metadata(type: :request) do |metadata|
    metadata[:db] = true
  end
end
