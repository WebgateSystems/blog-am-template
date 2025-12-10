# frozen_string_literal: true

RSpec.describe BlogAm::Repos::VideoRepo, type: :repo do
  subject(:repo) { repos[:video] }

  let(:user_attrs) { build(:user, :admin) }
  let(:category_attrs) { build(:category, :videos) }

  before do
    relations[:users].insert(user_attrs)
    relations[:categories].insert(wrap_jsonb(category_attrs))
  end

  describe "#all_published" do
    it "returns only published videos" do
      published = build(:video, author_id: user_attrs[:id], category_id: category_attrs[:id])
      draft = build(:video, status: "draft", published_at: nil, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:videos].insert(wrap_jsonb(published))
      relations[:videos].insert(wrap_jsonb(draft))

      result = repo.all_published
      expect(result.size).to eq(1)
    end
  end

  describe "#find_by_slug" do
    it "finds a video by slug" do
      video = build(:video, slug: "test-video", author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:videos].insert(wrap_jsonb(video))

      result = repo.find_by_slug("test-video")
      expect(result).not_to be_nil
      expect(result.slug).to eq("test-video")
    end
  end

  describe "#featured" do
    it "returns the first featured video" do
      featured = build(:video, :featured, author_id: user_attrs[:id], category_id: category_attrs[:id])
      normal = build(:video, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:videos].insert(wrap_jsonb(featured))
      relations[:videos].insert(wrap_jsonb(normal))

      result = repo.featured
      expect(result).not_to be_nil
      expect(result.featured).to be(true)
    end
  end

  describe "#by_tag_id" do
    it "returns videos with specific tag" do
      tag = build(:tag, slug: "ukraine")
      relations[:tags].insert(tag)

      video = build(:video, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:videos].insert(wrap_jsonb(video))

      tagging = {
        id: SecureRandom.uuid,
        tag_id: tag[:id],
        taggable_type: "Video",
        taggable_id: video[:id]
      }
      relations[:taggings].insert(tagging)

      result = repo.by_tag_id(tag[:id])
      expect(result.size).to eq(1)
      expect(result.first.id).to eq(video[:id])
    end
  end

  describe "#increment_views" do
    it "increments the views count" do
      video = build(:video, author_id: user_attrs[:id], category_id: category_attrs[:id], views_count: 10)
      relations[:videos].insert(wrap_jsonb(video))

      repo.increment_views(video[:id])

      updated = repo.find_by_slug(video[:slug])
      expect(updated.views_count).to eq(11)
    end
  end

  describe "#find" do
    it "finds a video by id" do
      video = build(:video, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:videos].insert(wrap_jsonb(video))

      result = repo.find(video[:id])
      expect(result).not_to be_nil
      expect(result.id).to eq(video[:id])
    end

    it "returns nil for non-existent id" do
      result = repo.find(SecureRandom.uuid)
      expect(result).to be_nil
    end
  end

  describe "#find_with_author" do
    it "returns video with author association" do
      video = build(:video, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:videos].insert(wrap_jsonb(video))

      result = repo.find_with_author(video[:id])
      expect(result).not_to be_nil
      expect(result.author).not_to be_nil
    end
  end

  describe "#find_published" do
    it "finds a published video by slug" do
      published = build(:video, slug: "published-video", author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:videos].insert(wrap_jsonb(published))

      result = repo.find_published("published-video")
      expect(result).not_to be_nil
      expect(result.slug).to eq("published-video")
    end

    it "returns nil for draft videos" do
      draft = build(:video, slug: "draft-video", status: "draft", published_at: nil, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:videos].insert(wrap_jsonb(draft))

      result = repo.find_published("draft-video")
      expect(result).to be_nil
    end
  end

  describe "#recent" do
    it "returns recent videos with limit" do
      3.times do |i|
        video = build(:video, slug: "video-#{i}", author_id: user_attrs[:id], category_id: category_attrs[:id])
        relations[:videos].insert(wrap_jsonb(video))
      end

      result = repo.recent(limit: 2)
      expect(result.size).to eq(2)
    end
  end

  describe "#count_published" do
    it "returns count of published videos" do
      published = build(:video, author_id: user_attrs[:id], category_id: category_attrs[:id])
      draft = build(:video, status: "draft", published_at: nil, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:videos].insert(wrap_jsonb(published))
      relations[:videos].insert(wrap_jsonb(draft))

      expect(repo.count_published).to eq(1)
    end
  end

  describe "#publish" do
    it "publishes a video" do
      video = build(:video, status: "draft", published_at: nil, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:videos].insert(wrap_jsonb(video))

      repo.publish(video[:id], published_by_id: user_attrs[:id])

      updated = repo.find(video[:id])
      expect(updated.status).to eq("published")
      expect(updated.published_at).not_to be_nil
    end
  end

  private

  def wrap_jsonb(attrs)
    jsonb_fields = [:name, :title, :subtitle, :description]
    result = attrs.dup
    jsonb_fields.each do |field|
      result[field] = Sequel.pg_jsonb(result[field]) if result[field].is_a?(Hash)
    end
    result
  end
end
