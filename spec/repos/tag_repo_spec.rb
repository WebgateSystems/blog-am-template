# frozen_string_literal: true

RSpec.describe BlogAm::Repos::TagRepo, type: :repo do
  subject(:repo) { repos[:tag] }

  describe "#find_by_slug" do
    it "finds a tag by slug" do
      tag = build(:tag, slug: "ukraine", name: "Ukraine")
      relations[:tags].insert(tag)

      result = repo.find_by_slug("ukraine")
      expect(result).not_to be_nil
      expect(result.slug).to eq("ukraine")
      expect(result.name).to eq("Ukraine")
    end

    it "returns nil for non-existent slug" do
      result = repo.find_by_slug("non-existent")
      expect(result).to be_nil
    end
  end

  describe "#all" do
    it "returns all tags" do
      3.times { |i| relations[:tags].insert(build(:tag, slug: "tag-#{i}", name: "Tag #{i}")) }

      result = repo.all
      expect(result.size).to eq(3)
    end
  end

  describe "#popular" do
    it "returns tags with content ordered by taggings_count" do
      # Tags need to have taggings_count > 0 to appear in popular (with_content scope)
      relations[:tags].insert(build(:tag, slug: "unpopular", name: "Unpopular", taggings_count: 1))
      relations[:tags].insert(build(:tag, slug: "popular", name: "Popular", taggings_count: 100))
      relations[:tags].insert(build(:tag, slug: "medium", name: "Medium", taggings_count: 50))

      result = repo.popular(limit: 3)
      expect(result.first.slug).to eq("popular")
      expect(result.last.slug).to eq("unpopular")
    end

    it "respects the limit" do
      5.times { |i| relations[:tags].insert(build(:tag, slug: "tag-#{i}", taggings_count: i + 1)) }

      result = repo.popular(limit: 2)
      expect(result.size).to eq(2)
    end
  end

  describe "#for_taggable" do
    let(:user_attrs) { build(:user, :admin) }
    let(:category_attrs) { build(:category) }

    before do
      relations[:users].insert(user_attrs)
      relations[:categories].insert(wrap_jsonb(category_attrs))
    end

    it "returns tags for a specific post" do
      tag1 = build(:tag, slug: "politics", name: "Politics")
      tag2 = build(:tag, slug: "war", name: "War")
      relations[:tags].insert(tag1)
      relations[:tags].insert(tag2)

      post = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:posts].insert(wrap_jsonb(post))

      relations[:taggings].insert(id: SecureRandom.uuid, tag_id: tag1[:id], taggable_type: "Post", taggable_id: post[:id])
      relations[:taggings].insert(id: SecureRandom.uuid, tag_id: tag2[:id], taggable_type: "Post", taggable_id: post[:id])

      result = repo.for_taggable("Post", post[:id])
      expect(result.size).to eq(2)
      expect(result.map { |t| t[:slug] }).to contain_exactly("politics", "war")
    end
  end

  describe "#find" do
    it "finds a tag by id" do
      tag = build(:tag, slug: "test-tag", name: "Test Tag")
      relations[:tags].insert(tag)

      result = repo.find(tag[:id])
      expect(result).not_to be_nil
      expect(result.id).to eq(tag[:id])
    end

    it "returns nil for non-existent id" do
      result = repo.find(SecureRandom.uuid)
      expect(result).to be_nil
    end
  end

  describe "#find_or_create_by_slug" do
    it "returns existing tag if found" do
      tag = build(:tag, slug: "existing-tag", name: "Existing")
      relations[:tags].insert(tag)

      result = repo.find_or_create_by_slug("existing-tag", name: "Different Name")
      expect(result.id).to eq(tag[:id])
      expect(result.name).to eq("Existing")
    end

    it "creates new tag if not found" do
      result = repo.find_or_create_by_slug("new-tag", name: "New Tag")
      expect(result).not_to be_nil
      expect(result.slug).to eq("new-tag")
      expect(result.name).to eq("New Tag")
    end
  end

  describe "#all_with_content" do
    it "returns only tags with content" do
      with_content = build(:tag, slug: "with-content", taggings_count: 5)
      without_content = build(:tag, slug: "without-content", taggings_count: 0)

      relations[:tags].insert(with_content)
      relations[:tags].insert(without_content)

      result = repo.all_with_content
      expect(result.size).to eq(1)
      expect(result.first.slug).to eq("with-content")
    end
  end

  describe "#for_taggables" do
    let(:user_attrs) { build(:user, :admin) }
    let(:category_attrs) { build(:category) }

    before do
      relations[:users].insert(user_attrs)
      relations[:categories].insert(wrap_jsonb(category_attrs))
    end

    it "returns tags for multiple posts" do
      tag1 = build(:tag, slug: "tag1", name: "Tag 1")
      tag2 = build(:tag, slug: "tag2", name: "Tag 2")
      relations[:tags].insert(tag1)
      relations[:tags].insert(tag2)

      post1 = build(:post, slug: "post-1", author_id: user_attrs[:id], category_id: category_attrs[:id])
      post2 = build(:post, slug: "post-2", author_id: user_attrs[:id], category_id: category_attrs[:id])
      relations[:posts].insert(wrap_jsonb(post1))
      relations[:posts].insert(wrap_jsonb(post2))

      relations[:taggings].insert(id: SecureRandom.uuid, tag_id: tag1[:id], taggable_type: "Post", taggable_id: post1[:id])
      relations[:taggings].insert(id: SecureRandom.uuid, tag_id: tag2[:id], taggable_type: "Post", taggable_id: post2[:id])

      result = repo.for_taggables("Post", [post1[:id], post2[:id]])
      expect(result.keys).to contain_exactly(post1[:id], post2[:id])
      expect(result[post1[:id]].size).to eq(1)
      expect(result[post2[:id]].size).to eq(1)
    end

    it "returns empty hash for empty ids array" do
      result = repo.for_taggables("Post", [])
      expect(result).to eq({})
    end
  end

  describe "#content_years" do
    it "returns array of years" do
      result = repo.content_years
      expect(result).to be_an(Array)
      expect(result).to include(Time.now.year)
    end
  end

  describe "#increment_count" do
    it "increments taggings_count" do
      tag = build(:tag, slug: "counter-tag", taggings_count: 5)
      relations[:tags].insert(tag)

      repo.increment_count(tag[:id])

      updated = repo.find(tag[:id])
      expect(updated.taggings_count).to eq(6)
    end
  end

  describe "#decrement_count" do
    it "decrements taggings_count" do
      tag = build(:tag, slug: "counter-tag", taggings_count: 5)
      relations[:tags].insert(tag)

      repo.decrement_count(tag[:id])

      updated = repo.find(tag[:id])
      expect(updated.taggings_count).to eq(4)
    end
  end

  private

  def wrap_jsonb(attrs)
    jsonb_fields = [:name, :title, :subtitle, :description, :lead, :content]
    result = attrs.dup
    jsonb_fields.each do |field|
      result[field] = Sequel.pg_jsonb(result[field]) if result[field].is_a?(Hash)
    end
    result
  end
end
