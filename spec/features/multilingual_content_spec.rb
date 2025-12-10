# frozen_string_literal: true

RSpec.describe "Multilingual content", type: :feature do
  before do
    setup_base_data

    # Create a post with all translations
    create_post(
      slug: "multilingual-post",
      author_id: @user[:id],
      category_id: @category[:id],
      title: {
        "en" => "English Title",
        "ua" => "Українська назва",
        "ru" => "Русский заголовок",
        "pl" => "Polski tytuł"
      },
      content: {
        "en" => "<p>English content</p>",
        "ua" => "<p>Український вміст</p>",
        "ru" => "<p>Русское содержание</p>",
        "pl" => "<p>Polska treść</p>"
      }
    )
  end

  describe "viewing content in different languages" do
    it "shows English content by default" do
      get "/posts/multilingual-post"
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include("English")
    end

    it "shows Ukrainian content when locale is UA" do
      get "/locale/ua"
      follow_redirect!

      get "/posts/multilingual-post"
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include("Українська")
    end

    it "shows Russian content when locale is RU" do
      get "/locale/ru"
      follow_redirect!

      get "/posts/multilingual-post"
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include("Русский")
    end

    it "shows Polish content when locale is PL" do
      get "/locale/pl"
      follow_redirect!

      get "/posts/multilingual-post"
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include("Polski")
    end
  end

  describe "locale persistence" do
    it "maintains locale across page navigation" do
      # Set locale to Ukrainian
      get "/locale/ua"
      follow_redirect!

      # Navigate to posts page
      get "/posts"
      expect(last_response.status).to eq(200)

      # Navigate to post detail
      get "/posts/multilingual-post"
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include("Українська")
    end
  end
end
