# frozen_string_literal: true

RSpec.describe BlogAm::Repos::PageRepo, type: :repo do
  subject(:repo) { repos[:page] }

  describe "#find" do
    it "finds a page by id" do
      page = build(:page)
      relations[:pages].insert(wrap_jsonb(page))

      result = repo.find(page[:id])
      expect(result).not_to be_nil
      expect(result.id).to eq(page[:id])
    end
  end

  describe "#find_by_slug" do
    it "finds a page by slug" do
      page = build(:page, slug: "about-us")
      relations[:pages].insert(wrap_jsonb(page))

      result = repo.find_by_slug("about-us")
      expect(result).not_to be_nil
      expect(result.slug).to eq("about-us")
    end
  end

  describe "#find_published" do
    it "finds a published page by slug" do
      published = build(:page, slug: "published-page", status: "published")
      draft = build(:page, slug: "draft-page", status: "draft")

      relations[:pages].insert(wrap_jsonb(published))
      relations[:pages].insert(wrap_jsonb(draft))

      result = repo.find_published("published-page")
      expect(result).not_to be_nil
      expect(result.slug).to eq("published-page")

      result = repo.find_published("draft-page")
      expect(result).to be_nil
    end
  end

  describe "#find_by_type" do
    it "finds a page by type" do
      about = build(:page, page_type: "about", slug: "about")
      contact = build(:page, page_type: "contact", slug: "contact")

      relations[:pages].insert(wrap_jsonb(about))
      relations[:pages].insert(wrap_jsonb(contact))

      result = repo.find_by_type("about")
      expect(result).not_to be_nil
      expect(result.page_type).to eq("about")
    end
  end

  describe "#all" do
    it "returns all pages" do
      page1 = build(:page, slug: "page-1")
      page2 = build(:page, slug: "page-2")

      relations[:pages].insert(wrap_jsonb(page1))
      relations[:pages].insert(wrap_jsonb(page2))

      result = repo.all
      expect(result.size).to eq(2)
    end
  end

  describe "#published" do
    it "returns only published pages" do
      published = build(:page, status: "published", slug: "published")
      draft = build(:page, status: "draft", slug: "draft")

      relations[:pages].insert(wrap_jsonb(published))
      relations[:pages].insert(wrap_jsonb(draft))

      result = repo.published
      expect(result.size).to eq(1)
      expect(result.first.status).to eq("published")
    end
  end

  describe "#menu_pages" do
    it "returns pages that should be in menu" do
      in_menu = build(:page, show_in_menu: true, slug: "in-menu")
      not_in_menu = build(:page, show_in_menu: false, slug: "not-in-menu")

      relations[:pages].insert(wrap_jsonb(in_menu))
      relations[:pages].insert(wrap_jsonb(not_in_menu))

      result = repo.menu_pages
      expect(result.size).to eq(1)
      expect(result.first.show_in_menu).to be(true)
    end
  end

  describe "#about_page" do
    it "returns the about page" do
      about = build(:page, page_type: "about", slug: "about")
      relations[:pages].insert(wrap_jsonb(about))

      result = repo.about_page
      expect(result).not_to be_nil
      expect(result.page_type).to eq("about")
    end
  end

  describe "#contact_page" do
    it "returns the contact page" do
      contact = build(:page, page_type: "contact", slug: "contact")
      relations[:pages].insert(wrap_jsonb(contact))

      result = repo.contact_page
      expect(result).not_to be_nil
      expect(result.page_type).to eq("contact")
    end
  end

  describe "#terms_page" do
    it "returns the terms page" do
      terms = build(:page, page_type: "terms", slug: "terms")
      relations[:pages].insert(wrap_jsonb(terms))

      result = repo.terms_page
      expect(result).not_to be_nil
      expect(result.page_type).to eq("terms")
    end
  end

  describe "#privacy_page" do
    it "returns the privacy page" do
      privacy = build(:page, page_type: "privacy", slug: "privacy")
      relations[:pages].insert(wrap_jsonb(privacy))

      result = repo.privacy_page
      expect(result).not_to be_nil
      expect(result.page_type).to eq("privacy")
    end
  end

  describe "#publish" do
    it "publishes a page" do
      page = build(:page, status: "draft", published_at: nil, slug: "to-publish")
      relations[:pages].insert(wrap_jsonb(page))

      repo.publish(page[:id])

      updated = repo.find(page[:id])
      expect(updated.status).to eq("published")
      expect(updated.published_at).not_to be_nil
    end
  end

  private

  def wrap_jsonb(attrs)
    jsonb_fields = [:title, :content, :meta_title, :meta_description]
    result = attrs.dup
    jsonb_fields.each do |field|
      result[field] = Sequel.pg_jsonb(result[field]) if result[field].is_a?(Hash)
    end
    result
  end
end
