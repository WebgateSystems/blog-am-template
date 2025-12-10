# frozen_string_literal: true

RSpec.describe "Videos", type: :request do
  before do
    setup_base_data
    @video_category = create_category(:videos, slug: "videos")
  end

  describe "GET /videos" do
    before do
      3.times { |i| create_video(slug: "video-#{i}", author_id: @user[:id], category_id: @video_category[:id]) }
    end

    it "returns 200 OK" do
      get "/videos"
      expect(last_response.status).to eq(200)
    end

    it "renders HTML" do
      get "/videos"
      expect(last_response.content_type).to include("text/html")
    end
  end

  describe "GET /videos/:slug" do
    before do
      create_video(
        slug: "test-video",
        author_id: @user[:id],
        category_id: @video_category[:id],
        video_url: "https://www.youtube.com/embed/abc123",
        video_provider: "youtube"
      )
    end

    it "returns 200 OK for existing video" do
      get "/videos/test-video"
      expect(last_response.status).to eq(200)
    end

    it "returns 404 for non-existent video" do
      get "/videos/non-existent"
      expect(last_response.status).to eq(404)
    end

    it "includes video embed" do
      get "/videos/test-video"
      expect(last_response.body).to include("youtube")
    end
  end

  describe "filtering" do
    let!(:interviews_cat) { create_category(:videos, slug: "interviews") }
    let!(:docs_cat) { create_category(:videos, slug: "documentaries") }

    before do
      create_video(slug: "interview-1", author_id: @user[:id], category_id: interviews_cat[:id])
      create_video(slug: "doc-1", author_id: @user[:id], category_id: docs_cat[:id])
    end

    it "filters by category" do
      get "/videos?category=interviews"
      expect(last_response.status).to eq(200)
    end
  end
end
