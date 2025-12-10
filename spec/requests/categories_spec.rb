# frozen_string_literal: true

RSpec.describe "Categories", type: :request do
  before do
    setup_base_data
    @politics = create_category(:politics)
  end

  describe "GET /categories/:slug" do
    before do
      3.times { |i| create_post(slug: "politics-post-#{i}", author_id: @user[:id], category_id: @politics[:id]) }
    end

    it "returns 200 OK for existing category" do
      get "/categories/politics"
      expect(last_response.status).to eq(200)
    end

    it "returns 404 for non-existent category" do
      get "/categories/non-existent"
      expect(last_response.status).to eq(404)
    end

    it "displays posts from the category" do
      get "/categories/politics"
      expect(last_response.body).to include("politics-post")
    end
  end
end
