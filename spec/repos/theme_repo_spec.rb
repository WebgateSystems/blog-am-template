# frozen_string_literal: true

RSpec.describe BlogAm::Repos::ThemeRepo, type: :repo do
  subject(:repo) { repos[:theme] }

  describe "#find" do
    it "finds a theme by id" do
      theme = build(:theme)
      relations[:themes].insert(theme)

      result = repo.find(theme[:id])
      expect(result).not_to be_nil
      expect(result.id).to eq(theme[:id])
    end
  end

  describe "#find_by_slug" do
    it "finds a theme by slug" do
      theme = build(:theme, slug: "custom-theme")
      relations[:themes].insert(theme)

      result = repo.find_by_slug("custom-theme")
      expect(result).not_to be_nil
      expect(result.slug).to eq("custom-theme")
    end
  end

  describe "#all" do
    it "returns all themes" do
      theme1 = build(:theme, slug: "theme-1")
      theme2 = build(:theme, slug: "theme-2")

      relations[:themes].insert(theme1)
      relations[:themes].insert(theme2)

      result = repo.all
      expect(result.size).to eq(2)
    end
  end

  describe "#active_theme" do
    it "returns the active theme" do
      active = build(:theme, status: "active", slug: "active-theme")
      inactive = build(:theme, status: "inactive", slug: "inactive-theme")

      relations[:themes].insert(active)
      relations[:themes].insert(inactive)

      result = repo.active_theme
      expect(result.status).to eq("active")
    end

    it "returns default theme when no active theme exists" do
      default = build(:theme, status: "default", slug: "default-theme")
      inactive = build(:theme, status: "inactive", slug: "inactive-theme")

      relations[:themes].insert(default)
      relations[:themes].insert(inactive)

      result = repo.active_theme
      expect(result.status).to eq("default")
    end
  end

  describe "#default_theme" do
    it "returns the default theme" do
      default = build(:theme, status: "default", slug: "default")
      active = build(:theme, status: "active", slug: "active")

      relations[:themes].insert(default)
      relations[:themes].insert(active)

      result = repo.default_theme
      expect(result.status).to eq("default")
    end
  end

  describe "#system_themes" do
    it "returns only system themes" do
      system = build(:theme, is_system: true, slug: "system")
      custom = build(:theme, is_system: false, slug: "custom")

      relations[:themes].insert(system)
      relations[:themes].insert(custom)

      result = repo.system_themes
      expect(result.size).to eq(1)
      expect(result.first.is_system).to be(true)
    end
  end

  describe "#custom_themes" do
    it "returns only custom themes" do
      system = build(:theme, is_system: true, slug: "system")
      custom = build(:theme, is_system: false, slug: "custom")

      relations[:themes].insert(system)
      relations[:themes].insert(custom)

      result = repo.custom_themes
      expect(result.size).to eq(1)
      expect(result.first.is_system).to be(false)
    end
  end

  describe "#activate" do
    it "activates a theme and deactivates others" do
      theme1 = build(:theme, status: "active", slug: "theme-1")
      theme2 = build(:theme, status: "inactive", slug: "theme-2")

      relations[:themes].insert(theme1)
      relations[:themes].insert(theme2)

      repo.activate(theme2[:id])

      updated1 = repo.find(theme1[:id])
      updated2 = repo.find(theme2[:id])

      expect(updated1.status).to eq("inactive")
      expect(updated2.status).to eq("active")
    end
  end

  describe "#set_as_default" do
    it "sets a theme as default and unsets others" do
      theme1 = build(:theme, status: "default", slug: "theme-1")
      theme2 = build(:theme, status: "inactive", slug: "theme-2")

      relations[:themes].insert(theme1)
      relations[:themes].insert(theme2)

      repo.set_as_default(theme2[:id])

      updated1 = repo.find(theme1[:id])
      updated2 = repo.find(theme2[:id])

      expect(updated1.status).to eq("inactive")
      expect(updated2.status).to eq("default")
    end
  end
end
