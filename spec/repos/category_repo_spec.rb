# frozen_string_literal: true

RSpec.describe BlogAm::Repos::CategoryRepo, type: :repo do
  subject(:repo) { repos[:category] }

  describe "#find" do
    it "finds a category by id" do
      category = build(:category)
      relations[:categories].insert(wrap_jsonb(category))

      result = repo.find(category[:id])
      expect(result).not_to be_nil
      expect(result.id).to eq(category[:id])
    end
  end

  describe "#find_by_slug" do
    it "finds a category by slug" do
      category = build(:category, slug: "technology")
      relations[:categories].insert(wrap_jsonb(category))

      result = repo.find_by_slug("technology")
      expect(result).not_to be_nil
      expect(result.slug).to eq("technology")
    end
  end

  describe "#all_ordered" do
    it "returns all categories ordered by position" do
      cat1 = build(:category, slug: "cat-1", position: 2)
      cat2 = build(:category, slug: "cat-2", position: 1)

      relations[:categories].insert(wrap_jsonb(cat1))
      relations[:categories].insert(wrap_jsonb(cat2))

      result = repo.all_ordered
      expect(result.size).to eq(2)
      expect(result.first.slug).to eq("cat-2")
      expect(result.last.slug).to eq("cat-1")
    end
  end

  describe "#root_categories" do
    it "returns only categories without parent" do
      root = build(:category, slug: "root", parent_id: nil)
      relations[:categories].insert(wrap_jsonb(root))

      child = build(:category, slug: "child", parent_id: root[:id])
      relations[:categories].insert(wrap_jsonb(child))

      result = repo.root_categories
      expect(result.size).to eq(1)
      expect(result.first.slug).to eq("root")
    end
  end

  describe "#by_type" do
    it "returns categories of specific type" do
      posts_cat = build(:category, slug: "posts-cat", category_type: "posts")
      videos_cat = build(:category, slug: "videos-cat", category_type: "videos")

      relations[:categories].insert(wrap_jsonb(posts_cat))
      relations[:categories].insert(wrap_jsonb(videos_cat))

      result = repo.by_type("posts")
      expect(result.size).to eq(1)
      expect(result.first.category_type).to eq("posts")
    end
  end

  describe "#children_of" do
    it "returns child categories of a parent" do
      parent = build(:category, slug: "parent", parent_id: nil)
      relations[:categories].insert(wrap_jsonb(parent))

      child1 = build(:category, slug: "child-1", parent_id: parent[:id])
      child2 = build(:category, slug: "child-2", parent_id: parent[:id])
      other = build(:category, slug: "other", parent_id: nil)

      relations[:categories].insert(wrap_jsonb(child1))
      relations[:categories].insert(wrap_jsonb(child2))
      relations[:categories].insert(wrap_jsonb(other))

      result = repo.children_of(parent[:id])
      expect(result.size).to eq(2)
      expect(result.map(&:slug)).to contain_exactly("child-1", "child-2")
    end
  end

  describe "#all_with_posts" do
    it "returns all categories ordered" do
      cat1 = build(:category, slug: "cat-1", position: 1)
      cat2 = build(:category, slug: "cat-2", position: 2)

      relations[:categories].insert(wrap_jsonb(cat1))
      relations[:categories].insert(wrap_jsonb(cat2))

      result = repo.all_with_posts
      expect(result.size).to eq(2)
    end
  end

  describe "#tree" do
    it "builds a tree structure of categories" do # rubocop:disable RSpec/MultipleExpectations
      root1 = build(:category, slug: "root-1", parent_id: nil, position: 1)
      root2 = build(:category, slug: "root-2", parent_id: nil, position: 2)

      relations[:categories].insert(wrap_jsonb(root1))
      relations[:categories].insert(wrap_jsonb(root2))

      child = build(:category, slug: "child", parent_id: root1[:id], position: 1)
      relations[:categories].insert(wrap_jsonb(child))

      result = repo.tree

      expect(result.size).to eq(2)
      expect(result.first[:category].slug).to eq("root-1")
      expect(result.first[:children].size).to eq(1)
      expect(result.first[:children].first[:category].slug).to eq("child")
      expect(result.last[:category].slug).to eq("root-2")
      expect(result.last[:children]).to be_empty
    end
  end

  private

  def wrap_jsonb(attrs)
    jsonb_fields = [:name, :description]
    result = attrs.dup
    jsonb_fields.each do |field|
      result[field] = Sequel.pg_jsonb(result[field]) if result[field].is_a?(Hash)
    end
    result
  end
end
