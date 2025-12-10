# frozen_string_literal: true

require "rack/test"

RSpec.shared_context "with feature helpers" do
  let(:app) { Hanami.app }
end

RSpec.configure do |config|
  config.include Rack::Test::Methods, type: :feature
  config.include_context "with feature helpers", type: :feature

  # Tag feature specs as :db to enable database cleaning
  config.define_derived_metadata(type: :feature) do |metadata|
    metadata[:db] = true
  end
end
