# frozen_string_literal: true

RSpec.describe "Photos", type: :request do
  before do
    setup_base_data
    @photo_category = create_category(category_type: "photos", slug: "photos")
  end

  describe "GET /photos" do
    before do
      3.times { |i| create_photo(slug: "gallery-#{i}", author_id: @user[:id], category_id: @photo_category[:id]) }
    end

    it "returns 200 OK" do
      get "/photos"
      expect(last_response.status).to eq(200)
    end

    it "renders HTML" do
      get "/photos"
      expect(last_response.content_type).to include("text/html")
    end
  end

  describe "GET /photos/:slug" do
    before do
      create_photo(
        slug: "test-gallery",
        author_id: @user[:id],
        category_id: @photo_category[:id]
      )
    end

    it "returns 200 OK for existing photo gallery" do
      get "/photos/test-gallery"
      expect(last_response.status).to eq(200)
    end

    it "returns 404 for non-existent gallery" do
      get "/photos/non-existent"
      expect(last_response.status).to eq(404)
    end
  end
end
