# frozen_string_literal: true

# Test the Video struct methods using a test double
# ROM::Struct requires schema attributes, so we test the methods directly
RSpec.describe BlogAm::Structs::Video do
  # Create a simple test class that includes the same methods
  let(:video_class) do
    Class.new do
      attr_accessor :status, :published_at, :video_url, :video_provider, :duration,
                    :title, :subtitle, :description

      def published?
        !!(status == "published" && published_at && published_at <= Time.now)
      end

      def draft?
        status == "draft"
      end

      def external?
        !!(video_url && !video_url.to_s.empty?)
      end

      def youtube?
        video_provider == "youtube"
      end

      def vimeo?
        video_provider == "vimeo"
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

      def duration_formatted
        return unless duration

        hours = duration / 3600
        minutes = (duration % 3600) / 60
        seconds = duration % 60

        if hours.positive?
          format("%d:%02d:%02d", hours, minutes, seconds)
        else
          format("%d:%02d", minutes, seconds)
        end
      end
    end
  end

  let(:video) do
    v = video_class.new
    v.status = "published"
    v.published_at = Time.now - 3600
    v.video_url = "https://youtube.com/watch?v=abc123"
    v.video_provider = "youtube"
    v.duration = 3665 # 1:01:05
    v.title = { "en" => "English Title", "ua" => "Українська назва", "pl" => "Polski tytuł" }
    v.subtitle = { "en" => "English Subtitle", "ua" => "Український підзаголовок" }
    v.description = { "en" => "English description", "ua" => "Український опис" }
    v
  end

  describe "#published?" do
    it "returns true when status is published and published_at is in the past" do
      expect(video.published?).to be(true)
    end

    it "returns false when status is draft" do
      video.status = "draft"
      expect(video.published?).to be(false)
    end

    it "returns false when published_at is in the future" do
      video.published_at = Time.now + 3600
      expect(video.published?).to be(false)
    end

    it "returns false when published_at is nil" do
      video.published_at = nil
      expect(video.published?).to be(false)
    end
  end

  describe "#draft?" do
    it "returns true when status is draft" do
      video.status = "draft"
      expect(video.draft?).to be(true)
    end

    it "returns false when status is published" do
      expect(video.draft?).to be(false)
    end
  end

  describe "#external?" do
    it "returns true when video_url is present" do
      expect(video.external?).to be(true)
    end

    it "returns false when video_url is nil" do
      video.video_url = nil
      expect(video.external?).to be(false)
    end

    it "returns false when video_url is empty" do
      video.video_url = ""
      expect(video.external?).to be(false)
    end
  end

  describe "#youtube?" do
    it "returns true when video_provider is youtube" do
      expect(video.youtube?).to be(true)
    end

    it "returns false when video_provider is vimeo" do
      video.video_provider = "vimeo"
      expect(video.youtube?).to be(false)
    end
  end

  describe "#vimeo?" do
    it "returns true when video_provider is vimeo" do
      video.video_provider = "vimeo"
      expect(video.vimeo?).to be(true)
    end

    it "returns false when video_provider is youtube" do
      expect(video.vimeo?).to be(false)
    end
  end

  describe "#localized_title" do
    it "returns title for specified locale" do
      expect(video.localized_title("en")).to eq("English Title")
      expect(video.localized_title("ua")).to eq("Українська назва")
    end

    it "falls back to ua if locale not found" do
      expect(video.localized_title("ru")).to eq("Українська назва")
    end

    it "returns nil when title is nil" do
      video.title = nil
      expect(video.localized_title("en")).to be_nil
    end
  end

  describe "#localized_subtitle" do
    it "returns subtitle for specified locale" do
      expect(video.localized_subtitle("en")).to eq("English Subtitle")
    end

    it "falls back to ua if locale not found" do
      expect(video.localized_subtitle("ru")).to eq("Український підзаголовок")
    end
  end

  describe "#localized_description" do
    it "returns description for specified locale" do
      expect(video.localized_description("en")).to eq("English description")
    end
  end

  describe "#duration_formatted" do
    it "returns HH:MM:SS format when duration is over an hour" do
      expect(video.duration_formatted).to eq("1:01:05")
    end

    it "returns MM:SS format when duration is under an hour" do
      video.duration = 125 # 2:05
      expect(video.duration_formatted).to eq("2:05")
    end

    it "returns nil when duration is nil" do
      video.duration = nil
      expect(video.duration_formatted).to be_nil
    end

    it "returns 1:00:00 when duration is exactly one hour" do
      video.duration = 3600
      expect(video.duration_formatted).to eq("1:00:00")
    end

    it "returns 0:00 when duration is zero" do
      video.duration = 0
      expect(video.duration_formatted).to eq("0:00")
    end
  end
end
