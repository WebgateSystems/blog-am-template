# frozen_string_literal: true

RSpec.describe BlogAm::Repos::PostRepo, type: :repo do
  subject(:repo) { repos[:post] }

  let(:user_attrs) { build(:user, :admin) }
  let(:category_attrs) { build(:category, :politics) }

  before do
    relations[:users].insert(user_attrs)
    relations[:categories].insert(wrap_jsonb(category_attrs))
  end

  describe "#all_published" do
    it "returns only published posts" do
      published = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])
      draft = build(:post, :draft, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:posts].insert(wrap_jsonb(published))
      relations[:posts].insert(wrap_jsonb(draft))

      result = repo.all_published
      expect(result.size).to eq(1)
      expect(result.first.status).to eq("published")
    end

    it "excludes archived posts" do
      published = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])
      archived = build(:post, :archived, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:posts].insert(wrap_jsonb(published))
      relations[:posts].insert(wrap_jsonb(archived))

      result = repo.all_published
      expect(result.size).to eq(1)
    end

    it "orders by published_at descending" do
      old_post = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id],
                              published_at: Time.now - 3600)
      new_post = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id],
                              published_at: Time.now)

      relations[:posts].insert(wrap_jsonb(old_post))
      relations[:posts].insert(wrap_jsonb(new_post))

      result = repo.all_published
      expect(result.first.id).to eq(new_post[:id])
    end
  end

  describe "#find_by_slug" do
    it "finds a post by slug" do
      post = build(:post, slug: "test-slug", author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:posts].insert(wrap_jsonb(post))

      result = repo.find_by_slug("test-slug")
      expect(result).not_to be_nil
      expect(result.slug).to eq("test-slug")
    end

    it "returns nil for non-existent slug" do
      result = repo.find_by_slug("non-existent")
      expect(result).to be_nil
    end
  end

  describe "#featured" do
    it "returns the first featured post" do
      featured = build(:post, :featured, author_id: user_attrs[:id], category_id: category_attrs[:id])
      normal = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:posts].insert(wrap_jsonb(featured))
      relations[:posts].insert(wrap_jsonb(normal))

      result = repo.featured
      expect(result).not_to be_nil
      expect(result.featured).to be(true)
    end
  end

  describe "#by_category" do
    it "returns posts from specific category" do
      other_category = build(:category, slug: "other")
      relations[:categories].insert(wrap_jsonb(other_category))

      post1 = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])
      post2 = build(:post, author_id: user_attrs[:id], category_id: other_category[:id])

      relations[:posts].insert(wrap_jsonb(post1))
      relations[:posts].insert(wrap_jsonb(post2))

      result = repo.by_category(category_attrs[:id])
      expect(result.size).to eq(1)
      expect(result.first.category_id).to eq(category_attrs[:id])
    end
  end

  describe "#increment_views" do
    it "increments the views count" do
      post = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id], views_count: 5)
      relations[:posts].insert(wrap_jsonb(post))

      repo.increment_views(post[:id])

      updated = repo.find_by_slug(post[:slug])
      expect(updated.views_count).to eq(6)
    end
  end

  describe "#search" do
    it "searches posts by title" do
      post1 = build(:post,
                    author_id: user_attrs[:id],
                    category_id: category_attrs[:id],
                    title: { "en" => "Secrets of Putin", "ua" => "Секрети Путіна" })
      post2 = build(:post,
                    author_id: user_attrs[:id],
                    category_id: category_attrs[:id],
                    title: { "en" => "Other post", "ua" => "Інший пост" })

      relations[:posts].insert(wrap_jsonb(post1))
      relations[:posts].insert(wrap_jsonb(post2))

      result = repo.search("secrets", locale: "en")
      expect(result.size).to eq(1)
      expect(result.first.id).to eq(post1[:id])
    end

    it "searches posts by content" do
      post = build(:post,
                   author_id: user_attrs[:id],
                   category_id: category_attrs[:id],
                   content: { "en" => "The war in Ukraine continues" })

      relations[:posts].insert(wrap_jsonb(post))

      result = repo.search("Ukraine", locale: "en")
      expect(result.size).to eq(1)
    end
  end

  describe "#by_tag_id" do
    it "returns posts with specific tag" do
      tag = build(:tag, slug: "ukraine", name: "Ukraine")
      relations[:tags].insert(tag)

      post = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:posts].insert(wrap_jsonb(post))

      relations[:taggings].insert(
        id: SecureRandom.uuid,
        tag_id: tag[:id],
        taggable_type: "Post",
        taggable_id: post[:id]
      )

      result = repo.by_tag_id(tag[:id])
      expect(result.size).to eq(1)
      expect(result.first.id).to eq(post[:id])
    end

    it "returns empty array when no posts have tag" do
      result = repo.by_tag_id(SecureRandom.uuid)
      expect(result).to eq([])
    end
  end

  describe "#find" do
    it "finds a post by id" do
      post = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:posts].insert(wrap_jsonb(post))

      result = repo.find(post[:id])
      expect(result).not_to be_nil
      expect(result.id).to eq(post[:id])
    end

    it "returns nil for non-existent id" do
      result = repo.find(SecureRandom.uuid)
      expect(result).to be_nil
    end
  end

  describe "#find_with_author" do
    it "returns post with author association" do
      post = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:posts].insert(wrap_jsonb(post))

      result = repo.find_with_author(post[:id])
      expect(result).not_to be_nil
      expect(result.author).not_to be_nil
    end
  end

  describe "#find_published" do
    it "finds a published post by slug" do
      post = build(:post, slug: "published-post", author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:posts].insert(wrap_jsonb(post))

      result = repo.find_published("published-post")
      expect(result).not_to be_nil
      expect(result.slug).to eq("published-post")
    end

    it "returns nil for draft posts" do
      draft = build(:post, :draft, slug: "draft-post", author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:posts].insert(wrap_jsonb(draft))

      result = repo.find_published("draft-post")
      expect(result).to be_nil
    end
  end

  describe "#recent_published" do
    it "returns recent published posts" do
      3.times do |i|
        post = build(:post, slug: "post-#{i}", author_id: user_attrs[:id], category_id: category_attrs[:id])
        relations[:posts].insert(wrap_jsonb(post))
      end

      result = repo.recent_published(limit: 2)
      expect(result.size).to eq(2)
    end
  end

  describe "#featured_published" do
    it "returns featured published posts" do
      featured = build(:post, :featured, author_id: user_attrs[:id], category_id: category_attrs[:id])
      normal = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:posts].insert(wrap_jsonb(featured))
      relations[:posts].insert(wrap_jsonb(normal))

      result = repo.featured_published(limit: 5)
      expect(result.size).to eq(1)
      expect(result.first.featured).to be(true)
    end
  end

  describe "#published_count" do
    it "returns count of published posts" do
      published = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])
      draft = build(:post, :draft, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:posts].insert(wrap_jsonb(published))
      relations[:posts].insert(wrap_jsonb(draft))

      expect(repo.published_count).to eq(1)
    end
  end

  describe "#count_published" do
    it "returns count of published non-archived posts" do
      published = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])
      archived = build(:post, :archived, author_id: user_attrs[:id], category_id: category_attrs[:id])

      relations[:posts].insert(wrap_jsonb(published))
      relations[:posts].insert(wrap_jsonb(archived))

      expect(repo.count_published).to eq(1)
    end
  end

  describe "#by_author" do
    it "returns posts by specific author" do
      other_user = build(:user, email: "other@example.com")
      relations[:users].insert(other_user)

      post1 = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])
      post2 = build(:post, author_id: other_user[:id], category_id: category_attrs[:id])

      relations[:posts].insert(wrap_jsonb(post1))
      relations[:posts].insert(wrap_jsonb(post2))

      result = repo.by_author(user_attrs[:id])
      expect(result.size).to eq(1)
      expect(result.first.author_id).to eq(user_attrs[:id])
    end
  end

  describe "#publish" do
    it "publishes a post" do
      post = build(:post, :draft, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:posts].insert(wrap_jsonb(post))

      repo.publish(post[:id], published_by_id: user_attrs[:id])

      updated = repo.find(post[:id])
      expect(updated.status).to eq("published")
      expect(updated.published_at).not_to be_nil
    end
  end

  describe "#recent" do
    it "returns recent posts with limit" do
      5.times do |i|
        post = build(:post, slug: "post-#{i}", author_id: user_attrs[:id], category_id: category_attrs[:id])
        relations[:posts].insert(wrap_jsonb(post))
      end

      result = repo.recent(limit: 3)
      expect(result.size).to eq(3)
    end
  end

  private

  def wrap_jsonb(attrs)
    jsonb_fields = [:name, :title, :subtitle, :lead, :content, :keywords, :description]
    result = attrs.dup
    jsonb_fields.each do |field|
      result[field] = Sequel.pg_jsonb(result[field]) if result[field].is_a?(Hash)
    end
    result
  end
end
