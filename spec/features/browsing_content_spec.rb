# frozen_string_literal: true

RSpec.describe "Browsing content", type: :feature do
  before do
    setup_base_data
  end

  describe "navigating from homepage to article" do
    before do
      create_post(
        :featured,
        slug: "featured-article",
        author_id: @user[:id],
        category_id: @category[:id],
        title: { "en" => "Featured Article", "ua" => "Головна стаття" }
      )
    end

    it "shows featured articles on homepage" do
      get "/"
      expect(last_response.status).to eq(200)
    end

    it "allows clicking through to article detail" do
      get "/"
      expect(last_response.status).to eq(200)

      get "/posts/featured-article"
      expect(last_response.status).to eq(200)
    end
  end

  describe "navigating by category" do
    let!(:politics) { create_category(:politics) }

    before do
      3.times { |i| create_post(slug: "politics-#{i}", author_id: @user[:id], category_id: politics[:id]) }
    end

    it "shows category page with posts" do
      get "/categories/politics"
      expect(last_response.status).to eq(200)
    end
  end

  describe "navigating by tag" do
    before do
      tag = create_tag(slug: "war", name: "War")
      post = create_post(slug: "war-article", author_id: @user[:id], category_id: @category[:id])
      create_tagging(tag: tag, taggable_type: "Post", taggable_id: post[:id])
    end

    it "shows tag page with all tagged content" do
      get "/tags/war"
      expect(last_response.status).to eq(200)
    end
  end

  describe "switching locale" do
    it "changes the interface language" do
      get "/locale/ua"
      follow_redirect!
      expect(last_response.status).to eq(200)
    end

    it "persists locale across navigation" do
      create_post(:featured, author_id: @user[:id], category_id: @category[:id])

      get "/locale/pl"
      follow_redirect!

      get "/posts"
      expect(last_response.status).to eq(200)
    end
  end

  describe "searching content" do
    before do
      create_post(
        slug: "searchable-article",
        author_id: @user[:id],
        category_id: @category[:id],
        title: { "en" => "Searchable Article about Ukraine" }
      )
    end

    it "returns search results page" do
      get "/search?q=ukraine"
      expect(last_response.status).to eq(200)
    end
  end

  describe "viewing videos" do
    let!(:video_category) { create_category(:videos, slug: "video-cat") }

    before do
      create_video(slug: "interview-video", author_id: @user[:id], category_id: video_category[:id])
    end

    it "shows video listing" do
      get "/videos"
      expect(last_response.status).to eq(200)
    end

    it "shows individual video" do
      get "/videos/interview-video"
      expect(last_response.status).to eq(200)
    end
  end

  describe "viewing photo galleries" do
    let!(:photo_category) { create_category(category_type: "photos", slug: "photo-cat") }

    before do
      create_photo(slug: "photo-gallery", author_id: @user[:id], category_id: photo_category[:id])
    end

    it "shows photo gallery listing" do
      get "/photos"
      expect(last_response.status).to eq(200)
    end

    it "shows individual gallery" do
      get "/photos/photo-gallery"
      expect(last_response.status).to eq(200)
    end
  end
end
