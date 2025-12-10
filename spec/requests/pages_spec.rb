# frozen_string_literal: true

RSpec.describe "Pages", type: :request do
  before do
    setup_base_data
  end

  describe "GET /pages/:slug" do
    context "about page" do
      before do
        create_page(:about, author_id: @user[:id])
      end

      it "returns 200 OK" do
        get "/pages/about"
        expect(last_response.status).to eq(200)
      end

      it "renders HTML" do
        get "/pages/about"
        expect(last_response.content_type).to include("text/html")
      end
    end

    context "non-existent page" do
      it "returns 404" do
        get "/pages/non-existent"
        expect(last_response.status).to eq(404)
      end
    end

    context "draft page" do
      before do
        create_page(slug: "draft-page", status: "draft", author_id: @user[:id])
      end

      it "currently shows draft pages (no status filter implemented)" do
        # NOTE: Current implementation doesn't filter by status
        # This test documents current behavior
        get "/pages/draft-page"
        expect(last_response.status).to eq(200)
      end
    end
  end
end
