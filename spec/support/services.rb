# frozen_string_literal: true

# Tag service specs as :db if they need database
RSpec.configure do |config|
  config.include(Module.new do
    def app
      Hanami.app
    end
  end, type: :service)
end
