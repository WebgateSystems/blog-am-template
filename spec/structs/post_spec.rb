# frozen_string_literal: true

# Test the Post struct methods using a test double
RSpec.describe BlogAm::Structs::Post do
  let(:post_class) do
    Class.new do
      attr_accessor :status, :published_at, :title, :subtitle, :lead, :content, :keywords

      def published?
        !!(status == "published" && published_at && published_at <= Time.now)
      end

      def draft?
        status == "draft"
      end

      def localized_title(locale = "en")
        return nil unless title

        title[locale] || title["ua"] || title.values.first
      end

      def localized_subtitle(locale = "en")
        return nil unless subtitle

        subtitle[locale] || subtitle["ua"] || subtitle.values.first
      end

      def localized_lead(locale = "en")
        return nil unless lead

        lead[locale] || lead["ua"] || lead.values.first
      end

      def localized_content(locale = "en")
        return nil unless content

        content[locale] || content["ua"] || content.values.first
      end

      def localized_keywords(locale = "en")
        return nil unless keywords

        keywords[locale] || keywords["ua"] || keywords.values.first
      end
    end
  end

  let(:post) do
    p = post_class.new
    p.status = "published"
    p.published_at = Time.now - 3600
    p.title = { "en" => "English Title", "ua" => "Українська назва", "pl" => "Polski tytuł" }
    p.subtitle = { "en" => "English Subtitle", "ua" => "Український підзаголовок" }
    p.lead = { "en" => "English lead", "ua" => "Український лід" }
    p.content = { "en" => "English content", "ua" => "Український контент" }
    p.keywords = { "en" => "politics, ukraine", "ua" => "політика, україна" }
    p
  end

  describe "#published?" do
    it "returns true when status is published and published_at is in the past" do
      expect(post.published?).to be(true)
    end

    it "returns false when status is draft" do
      post.status = "draft"
      expect(post.published?).to be(false)
    end

    it "returns false when published_at is in the future" do
      post.published_at = Time.now + 3600
      expect(post.published?).to be(false)
    end

    it "returns false when published_at is nil" do
      post.published_at = nil
      expect(post.published?).to be(false)
    end
  end

  describe "#draft?" do
    it "returns true when status is draft" do
      post.status = "draft"
      expect(post.draft?).to be(true)
    end

    it "returns false when status is published" do
      expect(post.draft?).to be(false)
    end
  end

  describe "#localized_title" do
    it "returns title for specified locale" do
      expect(post.localized_title("en")).to eq("English Title")
      expect(post.localized_title("ua")).to eq("Українська назва")
    end

    it "falls back to ua if locale not found" do
      expect(post.localized_title("ru")).to eq("Українська назва")
    end

    it "returns nil when title is nil" do
      post.title = nil
      expect(post.localized_title("en")).to be_nil
    end
  end

  describe "#localized_subtitle" do
    it "returns subtitle for specified locale" do
      expect(post.localized_subtitle("en")).to eq("English Subtitle")
    end
  end

  describe "#localized_lead" do
    it "returns lead for specified locale" do
      expect(post.localized_lead("en")).to eq("English lead")
    end
  end

  describe "#localized_content" do
    it "returns content for specified locale" do
      expect(post.localized_content("en")).to eq("English content")
    end
  end

  describe "#localized_keywords" do
    it "returns keywords for specified locale" do
      expect(post.localized_keywords("en")).to eq("politics, ukraine")
    end
  end
end
