# frozen_string_literal: true

RSpec.describe "Posts", type: :request do
  before do
    setup_base_data
  end

  describe "GET /posts" do
    before do
      3.times { |i| create_post(slug: "post-#{i}", author_id: @user[:id], category_id: @category[:id]) }
    end

    it "returns 200 OK" do
      get "/posts"
      expect(last_response.status).to eq(200)
    end

    it "renders HTML" do
      get "/posts"
      expect(last_response.content_type).to include("text/html")
    end
  end

  describe "GET /posts/:slug" do
    let!(:post) do
      create_post(
        slug: "test-article",
        author_id: @user[:id],
        category_id: @category[:id],
        title: { "en" => "Test Article", "ua" => "Тестова стаття" }
      )
    end

    it "returns 200 OK for existing post" do
      get "/posts/test-article"
      expect(last_response.status).to eq(200)
    end

    it "returns 404 for non-existent post" do
      get "/posts/non-existent"
      expect(last_response.status).to eq(404)
    end

    it "increments view count" do
      get "/posts/test-article"

      updated = app["relations.posts"].where(slug: "test-article").first
      expect(updated[:views_count]).to eq(1)
    end

    it "does not increment views on repeated requests in same session" do
      get "/posts/test-article"
      get "/posts/test-article"

      updated = app["relations.posts"].where(slug: "test-article").first
      expect(updated[:views_count]).to eq(1)
    end
  end

  describe "pagination" do
    before do
      25.times do |i|
        create_post(
          slug: "post-#{i.to_s.rjust(2, "0")}",
          author_id: @user[:id],
          category_id: @category[:id],
          published_at: Time.now - (i * 3600)
        )
      end
    end

    it "returns paginated results" do
      get "/posts"
      expect(last_response.status).to eq(200)
    end

    it "accepts page parameter" do
      get "/posts?page=2"
      expect(last_response.status).to eq(200)
    end
  end
end
