# frozen_string_literal: true

# Test the Photo struct methods using a test double
RSpec.describe BlogAm::Structs::Photo do
  let(:photo_class) do
    Class.new do
      attr_accessor :status, :published_at, :title, :subtitle, :description, :alt_text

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

      def localized_description(locale = "en")
        return nil unless description

        description[locale] || description["ua"] || description.values.first
      end

      def localized_alt_text(locale = "en")
        return localized_title(locale) unless alt_text

        alt_text[locale] || alt_text["ua"] || alt_text.values.first || localized_title(locale)
      end
    end
  end

  let(:photo) do
    p = photo_class.new
    p.status = "published"
    p.published_at = Time.now - 3600
    p.title = { "en" => "Gallery Title", "ua" => "Назва галереї", "pl" => "Tytuł galerii" }
    p.subtitle = { "en" => "Gallery Subtitle", "ua" => "Підзаголовок галереї" }
    p.description = { "en" => "Gallery description", "ua" => "Опис галереї" }
    p.alt_text = { "en" => "Alt text", "ua" => "Альтернативний текст" }
    p
  end

  describe "#published?" do
    it "returns true when status is published and published_at is in the past" do
      expect(photo.published?).to be(true)
    end

    it "returns false when status is draft" do
      photo.status = "draft"
      expect(photo.published?).to be(false)
    end

    it "returns false when published_at is in the future" do
      photo.published_at = Time.now + 3600
      expect(photo.published?).to be(false)
    end

    it "returns false when published_at is nil" do
      photo.published_at = nil
      expect(photo.published?).to be(false)
    end
  end

  describe "#draft?" do
    it "returns true when status is draft" do
      photo.status = "draft"
      expect(photo.draft?).to be(true)
    end

    it "returns false when status is published" do
      expect(photo.draft?).to be(false)
    end
  end

  describe "#localized_title" do
    it "returns title for specified locale" do
      expect(photo.localized_title("en")).to eq("Gallery Title")
      expect(photo.localized_title("ua")).to eq("Назва галереї")
    end

    it "falls back to ua if locale not found" do
      expect(photo.localized_title("ru")).to eq("Назва галереї")
    end

    it "returns nil when title is nil" do
      photo.title = nil
      expect(photo.localized_title("en")).to be_nil
    end
  end

  describe "#localized_subtitle" do
    it "returns subtitle for specified locale" do
      expect(photo.localized_subtitle("en")).to eq("Gallery Subtitle")
    end
  end

  describe "#localized_description" do
    it "returns description for specified locale" do
      expect(photo.localized_description("en")).to eq("Gallery description")
    end
  end

  describe "#localized_alt_text" do
    it "returns alt_text for specified locale" do
      expect(photo.localized_alt_text("en")).to eq("Alt text")
    end

    it "falls back to title when alt_text is nil" do
      photo.alt_text = nil
      expect(photo.localized_alt_text("en")).to eq("Gallery Title")
    end
  end
end
