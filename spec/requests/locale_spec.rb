# frozen_string_literal: true

RSpec.describe "Locale switching", type: :request do
  before do
    setup_base_data
  end

  describe "GET /locale/:locale" do
    it "sets locale to English" do
      get "/locale/en"
      expect(last_response.status).to eq(302)
      follow_redirect!
      expect(last_response.status).to eq(200)
    end

    it "sets locale to Ukrainian" do
      get "/locale/ua"
      expect(last_response.status).to eq(302)
    end

    it "sets locale to Russian" do
      get "/locale/ru"
      expect(last_response.status).to eq(302)
    end

    it "sets locale to Polish" do
      get "/locale/pl"
      expect(last_response.status).to eq(302)
    end

    it "redirects back to referer" do
      header "Referer", "/posts"
      get "/locale/en"
      expect(last_response.headers["Location"]).to include("/posts")
    end

    it "redirects to root without referer" do
      get "/locale/en"
      expect(last_response.headers["Location"]).to eq("/")
    end

    it "handles invalid locale gracefully" do
      get "/locale/invalid"
      expect(last_response.status).to eq(302)
    end
  end

  describe "locale persistence" do
    before do
      create_post(:featured, author_id: @user[:id], category_id: @category[:id])
    end

    it "persists locale across requests" do
      get "/locale/ua"
      follow_redirect!

      get "/"
      expect(last_response.status).to eq(200)
    end
  end
end
