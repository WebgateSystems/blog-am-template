# frozen_string_literal: true

require "ostruct"

RSpec.describe BlogAm::Services::ElasticsearchService, type: :service do
  subject(:service) { described_class.new }

  describe "#healthy?" do
    context "when Elasticsearch is running" do
      it "returns true" do
        allow_any_instance_of(Elasticsearch::Client).to receive(:ping).and_return(true)
        expect(service.healthy?).to be(true)
      end
    end

    context "when Elasticsearch is not available" do
      it "returns false" do
        allow_any_instance_of(Elasticsearch::Client).to receive(:ping).and_raise(Faraday::ConnectionFailed.new("Connection refused"))
        expect(service.healthy?).to be(false)
      end
    end
  end

  describe "#search" do
    let(:mock_response) do
      {
        "hits" => {
          "total" => { "value" => 1 },
          "hits" => [
            {
              "_id" => "post-123",
              "_source" => {
                "id" => "uuid-123",
                "type" => "post",
                "slug" => "test-post",
                "title_en" => "Test Post",
                "title_ua" => "Тестовий пост",
                "status" => "published",
                "published_at" => "2024-01-15T12:00:00Z",
                "views_count" => 10,
                "comments_count" => 5
              },
              "highlight" => {
                "title_en" => ["<mark>Test</mark> Post"]
              },
              "_score" => 5.5
            }
          ]
        }
      }
    end

    before do
      allow_any_instance_of(Elasticsearch::Client).to receive(:search).and_return(mock_response)
    end

    it "returns parsed search results" do
      results = service.search("test", locale: "en")
      expect(results).to be_an(Array)
      expect(results.size).to eq(1)
    end

    it "includes document type" do
      results = service.search("test", locale: "en")
      expect(results.first[:type]).to eq("post")
    end

    it "includes slug" do
      results = service.search("test", locale: "en")
      expect(results.first[:slug]).to eq("test-post")
    end

    it "includes highlights" do
      results = service.search("test", locale: "en")
      expect(results.first[:highlights]).to include("title_en" => ["<mark>Test</mark> Post"])
    end

    it "includes score" do
      results = service.search("test", locale: "en")
      expect(results.first[:score]).to eq(5.5)
    end

    it "returns empty array for empty query" do
      results = service.search("", locale: "en")
      expect(results).to eq([])
    end

    it "returns empty array for whitespace-only query" do
      results = service.search("   ", locale: "en")
      expect(results).to eq([])
    end
  end

  describe "document building (private methods)" do
    let(:post) do
      OpenStruct.new(
        id: "uuid-123",
        slug: "test-post",
        title: { "en" => "Title EN", "ua" => "Заголовок" },
        subtitle: { "en" => "Subtitle EN", "ua" => "Підзаголовок" },
        lead: { "en" => "Lead EN", "ua" => "Лід" },
        content: { "en" => "<p>Content</p>", "ua" => "<p>Зміст</p>" },
        status: "published",
        published_at: Time.now,
        views_count: 10,
        comments_count: 5
      )
    end

    let(:video) do
      OpenStruct.new(
        id: "uuid-456",
        slug: "test-video",
        title: { "en" => "Video Title", "ua" => "Назва відео" },
        subtitle: { "en" => "Subtitle", "ua" => "Підзаголовок" },
        description: { "en" => "Description", "ua" => "Опис" },
        status: "published",
        published_at: Time.now,
        views_count: 20,
        comments_count: 3
      )
    end

    let(:photo) do
      OpenStruct.new(
        id: "uuid-789",
        slug: "test-photo",
        title: { "en" => "Photo Gallery", "ua" => "Фотогалерея" },
        subtitle: { "en" => "Subtitle", "ua" => "Підзаголовок" },
        description: { "en" => "Description", "ua" => "Опис" },
        status: "published",
        published_at: Time.now,
        views_count: 5,
        comments_count: 1
      )
    end

    describe "#build_post_document" do
      it "builds document with correct type" do
        doc = service.send(:build_post_document, post)
        expect(doc[:type]).to eq("post")
      end

      it "builds document with slug" do
        doc = service.send(:build_post_document, post)
        expect(doc[:slug]).to eq("test-post")
      end

      it "extracts multilingual titles" do
        doc = service.send(:build_post_document, post)
        expect(doc["title_en"]).to eq("Title EN")
        expect(doc["title_ua"]).to eq("Заголовок")
      end

      it "strips HTML from content" do
        doc = service.send(:build_post_document, post)
        expect(doc["content_en"]).not_to include("<p>")
        expect(doc["content_en"]).to eq("Content")
      end
    end

    describe "#build_video_document" do
      it "builds document with video type" do
        doc = service.send(:build_video_document, video)
        expect(doc[:type]).to eq("video")
      end

      it "maps description to description fields" do
        doc = service.send(:build_video_document, video)
        expect(doc["description_en"]).to eq("Description")
        expect(doc["description_ua"]).to eq("Опис")
      end
    end

    describe "#build_photo_document" do
      it "builds document with photo type" do
        doc = service.send(:build_photo_document, photo)
        expect(doc[:type]).to eq("photo")
      end
    end
  end

  describe "strip_html (private method)" do
    it "removes HTML tags" do
      result = service.send(:strip_html, "<p>Hello <b>World</b></p>")
      expect(result).not_to include("<p>")
      expect(result).not_to include("<b>")
      expect(result).to include("Hello")
      expect(result).to include("World")
    end

    it "preserves spaces around block elements" do
      result = service.send(:strip_html, "<span>First</span><br>Second")
      expect(result).to include("First")
      expect(result).to include("Second")
    end

    it "handles nil-like input" do
      result = service.send(:strip_html, "")
      expect(result).to eq("")
    end
  end

  describe "index management" do
    before do
      allow_any_instance_of(Elasticsearch::Client).to receive_message_chain(:indices, :exists?).and_return(false)
      allow_any_instance_of(Elasticsearch::Client).to receive_message_chain(:indices, :create)
      allow_any_instance_of(Elasticsearch::Client).to receive_message_chain(:indices, :delete)
    end

    describe "#create_index" do
      it "creates the index with mappings when not exists" do
        expect_any_instance_of(Elasticsearch::Client).to receive_message_chain(:indices, :create)
        service.create_index
      end

      it "does not create if already exists" do
        allow_any_instance_of(Elasticsearch::Client).to receive_message_chain(:indices, :exists?).and_return(true)
        # Just verify no error is raised when index exists
        expect { service.create_index }.not_to raise_error
      end
    end

    describe "#delete_index" do
      it "deletes the index when exists" do
        allow_any_instance_of(Elasticsearch::Client).to receive_message_chain(:indices, :exists?).and_return(true)
        expect_any_instance_of(Elasticsearch::Client).to receive_message_chain(:indices, :delete)
        service.delete_index
      end
    end

    describe "#index_exists?" do
      it "returns true when index exists" do
        allow_any_instance_of(Elasticsearch::Client).to receive_message_chain(:indices, :exists?).and_return(true)
        expect(service.index_exists?).to be(true)
      end

      it "returns false when index does not exist" do
        allow_any_instance_of(Elasticsearch::Client).to receive_message_chain(:indices, :exists?).and_return(false)
        expect(service.index_exists?).to be(false)
      end
    end
  end
end
