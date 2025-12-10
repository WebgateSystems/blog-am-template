# frozen_string_literal: true

RSpec.describe "Tags", type: :request do
  before do
    setup_base_data
  end

  describe "GET /tags/:slug" do
    let!(:tag) { create_tag(slug: "ukraine", name: "Ukraine") }

    before do
      post = create_post(slug: "ukraine-article", author_id: @user[:id], category_id: @category[:id])
      create_tagging(tag: tag, taggable_type: "Post", taggable_id: post[:id])
    end

    it "returns 200 OK for existing tag" do
      get "/tags/ukraine"
      expect(last_response.status).to eq(200)
    end

    it "returns 404 for non-existent tag" do
      get "/tags/non-existent"
      expect(last_response.status).to eq(404)
    end

    it "displays tagged content" do
      get "/tags/ukraine"
      expect(last_response.body).to include("Ukraine")
    end
  end
end
