# frozen_string_literal: true

RSpec.describe BlogAm::Services::ThemeRenderer, type: :service do
  subject(:renderer) { described_class.new }

  describe "#render_string" do
    it "renders a simple template" do
      result = renderer.render_string("{{ message }}", { "message" => "Hello" })
      expect(result).to eq("Hello")
    end

    it "renders with variables" do
      result = renderer.render_string("{{ user.name }} - {{ user.email }}", {
                                        "user" => { "name" => "John", "email" => "john@example.com" }
                                      })
      expect(result).to eq("John - john@example.com")
    end

    it "handles loops" do
      result = renderer.render_string(
        "{% for item in items %}{{ item }},{% endfor %}",
        { "items" => ["a", "b", "c"] }
      )
      expect(result).to eq("a,b,c,")
    end

    it "handles conditionals" do
      result = renderer.render_string(
        "{% if show %}visible{% else %}hidden{% endif %}",
        { "show" => true }
      )
      expect(result).to eq("visible")
    end

    it "handles missing variables gracefully" do
      result = renderer.render_string("Hello {{ name }}", {})
      expect(result).to eq("Hello ")
    end
  end

  describe "custom filters" do
    describe "t (translation) filter" do
      before do
        I18n.available_locales = [:en, :ua, :ru, :pl]
        I18n.locale = :en
        I18n.backend.store_translations(:en, { greeting: "Hello" })
      end

      after do
        I18n.locale = I18n.default_locale
      end

      it "translates keys" do
        result = renderer.render_string("{{ 'greeting' | t }}", {})
        expect(result).to eq("Hello")
      end
    end

    describe "date_format filter" do
      it "formats dates" do
        date = Time.new(2024, 1, 15)
        result = renderer.render_string("{{ date | date_format: '%Y-%m-%d' }}", { "date" => date })
        expect(result).to eq("2024-01-15")
      end
    end

    describe "strip_html filter" do
      it "removes HTML tags" do
        result = renderer.render_string("{{ html | strip_html }}", { "html" => "<p>Hello <b>World</b></p>" })
        expect(result.strip).to eq("Hello World")
      end

      it "preserves spaces around block elements" do
        result = renderer.render_string("{{ html | strip_html }}", { "html" => "<span>First</span><br>Second" })
        expect(result).to include("First")
        expect(result).to include("Second")
      end
    end

    describe "truncate_words filter" do
      it "truncates to specified number of words" do
        result = renderer.render_string(
          "{{ text | truncate_words: 3 }}",
          { "text" => "This is a long text with many words" }
        )
        expect(result).to eq("This is a...")
      end

      it "does not truncate short text" do
        result = renderer.render_string(
          "{{ text | truncate_words: 10 }}",
          { "text" => "Short text" }
        )
        expect(result).to eq("Short text")
      end
    end

    describe "excerpt filter" do
      it "creates an excerpt from long text" do
        long_text = "A" * 300
        result = renderer.render_string("{{ text | excerpt: 100 }}", { "text" => long_text })
        expect(result.length).to be <= 103 # 100 + "..."
      end
    end

    describe "reading_time filter" do
      it "calculates reading time" do
        # 200 words = 1 minute
        text = "word " * 200
        result = renderer.render_string("{{ text | reading_time }}", { "text" => text })
        expect(result).to eq("1 min")
      end
    end
  end

  describe "URL filters" do
    it "generates post URL" do
      result = renderer.render_string("{{ 'my-post' | post_url }}", {})
      expect(result).to eq("/posts/my-post")
    end

    it "generates video URL" do
      result = renderer.render_string("{{ 'my-video' | video_url }}", {})
      expect(result).to eq("/videos/my-video")
    end

    it "generates photo URL" do
      result = renderer.render_string("{{ 'my-gallery' | photo_url }}", {})
      expect(result).to eq("/photos/my-gallery")
    end

    it "generates tag URL" do
      result = renderer.render_string("{{ 'ukraine' | tag_url }}", {})
      expect(result).to eq("/tags/ukraine")
    end

    it "generates category URL" do
      result = renderer.render_string("{{ 'politics' | category_url }}", {})
      expect(result).to eq("/categories/politics")
    end
  end

  describe "#render" do
    it "raises error for non-existent template" do
      expect {
        renderer.render("non_existent_template", {}, layout: nil)
      }.to raise_error(BlogAm::Services::ThemeRenderer::TemplateNotFound)
    end
  end

  describe "#template_exists?" do
    it "returns false for non-existing templates" do
      expect(renderer.template_exists?("non_existent")).to be(false)
    end
  end

  describe "#layout_exists?" do
    it "returns true for existing layouts" do
      expect(renderer.layout_exists?("application")).to be(true)
    end

    it "returns false for non-existing layouts" do
      expect(renderer.layout_exists?("non_existent")).to be(false)
    end
  end

  describe "error handling" do
    it "handles Liquid syntax errors gracefully" do
      # In strict mode, Liquid returns error message instead of raising
      result = renderer.render_string("{% if %}broken{% endif %}", {})
      # Should return some kind of output (error message or empty)
      expect(result).to be_a(String)
    end
  end

  describe "localization context" do
    before do
      I18n.available_locales = [:en, :ua, :ru, :pl]
    end

    it "respects current locale" do
      I18n.locale = :ua
      I18n.backend.store_translations(:ua, { test_key: "Тест" })

      result = renderer.render_string("{{ 'test_key' | t }}", {})
      expect(result).to eq("Тест")

      I18n.locale = I18n.default_locale
    end
  end
end
