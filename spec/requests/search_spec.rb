# frozen_string_literal: true

RSpec.describe "Search", type: :request do
  before do
    setup_base_data

    # Create searchable content
    create_post(
      slug: "secrets-of-putin",
      author_id: @user[:id],
      category_id: @category[:id],
      title: { "en" => "Secrets of Putin's Psychology", "ua" => "Секрети психології Путіна", "ru" => "Секреты психологии Путина" },
      content: { "en" => "Article about Putin", "ua" => "Стаття про Путіна", "ru" => "Статья о Путине" }
    )
  end

  describe "GET /search" do
    it "returns 200 OK" do
      get "/search?q=putin"
      expect(last_response.status).to eq(200)
    end

    it "renders HTML" do
      get "/search?q=putin"
      expect(last_response.content_type).to include("text/html")
    end

    it "returns results page without query" do
      get "/search"
      expect(last_response.status).to eq(200)
    end

    context "with PostgreSQL fallback" do
      before do
        allow_any_instance_of(BlogAm::Services::ElasticsearchService)
          .to receive(:healthy?).and_return(false)
      end

      it "falls back to PostgreSQL search" do
        get "/search?q=secrets"
        expect(last_response.status).to eq(200)
      end
    end

    context "with type filter" do
      it "accepts type filter parameter" do
        get "/search?q=putin&type=post"
        expect(last_response.status).to eq(200)
      end
    end

    context "multilingual search" do
      before do
        allow_any_instance_of(BlogAm::Services::ElasticsearchService)
          .to receive(:healthy?).and_return(false)
      end

      it "searches in English" do
        get "/search?q=secrets"
        expect(last_response.status).to eq(200)
      end

      it "searches in Ukrainian" do
        # URI encode Cyrillic characters
        get "/search?q=#{URI.encode_www_form_component("секрети")}"
        expect(last_response.status).to eq(200)
      end

      it "searches in Russian" do
        # URI encode Cyrillic characters
        get "/search?q=#{URI.encode_www_form_component("секреты")}"
        expect(last_response.status).to eq(200)
      end
    end
  end
end
