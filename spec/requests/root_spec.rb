# frozen_string_literal: true

RSpec.describe "Homepage", type: :request do
  before do
    setup_base_data
    create_post(:featured, author_id: @user[:id], category_id: @category[:id])
  end

  describe "GET /" do
    it "returns 200 OK" do
      get "/"
      expect(last_response.status).to eq(200)
    end

    it "renders HTML content" do
      get "/"
      expect(last_response.content_type).to include("text/html")
    end

    it "includes the site structure" do
      get "/"
      expect(last_response.body).to include("html")
      expect(last_response.body).to include("body")
    end
  end
end
