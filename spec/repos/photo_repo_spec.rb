# frozen_string_literal: true

RSpec.describe BlogAm::Repos::PhotoRepo, type: :repo do
  subject(:repo) { repos[:photo] }

  let(:user_attrs) { build(:user, :admin) }
  let(:category_attrs) { build(:category, category_type: "photos") }

  before do
    relations[:users].insert(user_attrs)
    relations[:categories].insert(wrap_jsonb(category_attrs))
  end

  describe "#all_published" do
    it "returns only published photos" do
      published = build(:photo, author_id: user_attrs[:id], category_id: category_attrs[:id])
      draft = build(:photo, status: "draft", published_at: nil, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:photos].insert(wrap_jsonb(published))
      relations[:photos].insert(wrap_jsonb(draft))

      result = repo.all_published
      expect(result.size).to eq(1)
    end
  end

  describe "#find_by_slug" do
    it "finds a photo gallery by slug" do
      photo = build(:photo, slug: "gallery-1", author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:photos].insert(wrap_jsonb(photo))

      result = repo.find_by_slug("gallery-1")
      expect(result).not_to be_nil
      expect(result.slug).to eq("gallery-1")
    end
  end

  describe "#featured" do
    it "returns the first featured photo gallery" do
      featured = build(:photo, :featured, author_id: user_attrs[:id], category_id: category_attrs[:id])
      normal = build(:photo, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:photos].insert(wrap_jsonb(featured))
      relations[:photos].insert(wrap_jsonb(normal))

      result = repo.featured
      expect(result).not_to be_nil
      expect(result.featured).to be(true)
    end
  end

  describe "#by_tag_id" do
    it "returns photo galleries with specific tag" do
      tag = build(:tag, slug: "war")
      relations[:tags].insert(tag)

      photo = build(:photo, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:photos].insert(wrap_jsonb(photo))

      tagging = {
        id: SecureRandom.uuid,
        tag_id: tag[:id],
        taggable_type: "Photo",
        taggable_id: photo[:id]
      }
      relations[:taggings].insert(tagging)

      result = repo.by_tag_id(tag[:id])
      expect(result.size).to eq(1)
    end

    it "returns empty array when no photos have tag" do
      result = repo.by_tag_id(SecureRandom.uuid)
      expect(result).to eq([])
    end
  end

  describe "#find" do
    it "finds a photo by id" do
      photo = build(:photo, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:photos].insert(wrap_jsonb(photo))

      result = repo.find(photo[:id])
      expect(result).not_to be_nil
      expect(result.id).to eq(photo[:id])
    end

    it "returns nil for non-existent id" do
      result = repo.find(SecureRandom.uuid)
      expect(result).to be_nil
    end
  end

  describe "#find_with_author" do
    it "returns photo with author association" do
      photo = build(:photo, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:photos].insert(wrap_jsonb(photo))

      result = repo.find_with_author(photo[:id])
      expect(result).not_to be_nil
      expect(result.author).not_to be_nil
    end
  end

  describe "#find_published" do
    it "finds a published photo by slug" do
      photo = build(:photo, slug: "published-gallery", author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:photos].insert(wrap_jsonb(photo))

      result = repo.find_published("published-gallery")
      expect(result).not_to be_nil
      expect(result.slug).to eq("published-gallery")
    end

    it "returns nil for draft photos" do
      draft = build(:photo, slug: "draft-gallery", status: "draft", published_at: nil,
                            author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:photos].insert(wrap_jsonb(draft))

      result = repo.find_published("draft-gallery")
      expect(result).to be_nil
    end
  end

  describe "#recent" do
    it "returns recent photos with limit" do
      3.times do |i|
        photo = build(:photo, slug: "gallery-#{i}", author_id: user_attrs[:id], category_id: category_attrs[:id])
        relations[:photos].insert(wrap_jsonb(photo))
      end

      result = repo.recent(limit: 2)
      expect(result.size).to eq(2)
    end
  end

  describe "#count_published" do
    it "returns count of published photos" do
      published = build(:photo, author_id: user_attrs[:id], category_id: category_attrs[:id])
      draft = build(:photo, status: "draft", published_at: nil, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:photos].insert(wrap_jsonb(published))
      relations[:photos].insert(wrap_jsonb(draft))

      expect(repo.count_published).to eq(1)
    end
  end

  describe "#increment_views" do
    it "increments the views count" do
      photo = build(:photo, author_id: user_attrs[:id], category_id: category_attrs[:id], views_count: 10)
      relations[:photos].insert(wrap_jsonb(photo))

      repo.increment_views(photo[:id])

      updated = repo.find(photo[:id])
      expect(updated.views_count).to eq(11)
    end
  end

  describe "#publish" do
    it "publishes a photo gallery" do
      photo = build(:photo, status: "draft", published_at: nil, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:photos].insert(wrap_jsonb(photo))

      repo.publish(photo[:id], published_by_id: user_attrs[:id])

      updated = repo.find(photo[:id])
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
