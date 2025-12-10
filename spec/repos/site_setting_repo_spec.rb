# frozen_string_literal: true

RSpec.describe BlogAm::Repos::SiteSettingRepo, type: :repo do
  subject(:repo) { repos[:site_setting] }

  describe "#find" do
    it "finds a setting by id" do
      setting = build(:site_setting)
      relations[:site_settings].insert(wrap_jsonb(setting))

      result = repo.find(setting[:id])
      expect(result).not_to be_nil
      expect(result.id).to eq(setting[:id])
    end
  end

  describe "#get" do
    it "returns the value for a key" do
      setting = build(:site_setting, key: "site_title", value: { "en" => "My Blog" })
      relations[:site_settings].insert(wrap_jsonb(setting))

      result = repo.get("site_title")
      expect(result).to eq({ "en" => "My Blog" })
    end

    it "returns nil for non-existent key" do
      result = repo.get("nonexistent_key")
      expect(result).to be_nil
    end
  end

  describe "#set" do
    it "creates a new setting if key does not exist" do
      repo.set("new_setting", { "en" => "New Value" }, category: "general")

      result = repo.get("new_setting")
      expect(result).to eq({ "en" => "New Value" })
    end

    it "updates existing setting if key exists" do
      setting = build(:site_setting, key: "existing_key", value: { "en" => "Old Value" })
      relations[:site_settings].insert(wrap_jsonb(setting))

      repo.set("existing_key", { "en" => "Updated Value" })

      result = repo.get("existing_key")
      expect(result).to eq({ "en" => "Updated Value" })
    end
  end

  describe "#all" do
    it "returns all settings" do
      setting1 = build(:site_setting, key: "setting1")
      setting2 = build(:site_setting, key: "setting2")

      relations[:site_settings].insert(wrap_jsonb(setting1))
      relations[:site_settings].insert(wrap_jsonb(setting2))

      result = repo.all
      expect(result.size).to eq(2)
    end
  end

  describe "#by_category" do
    it "returns settings for a specific category" do
      general = build(:site_setting, key: "general_setting", category: "general")
      seo = build(:site_setting, key: "seo_setting", category: "seo")

      relations[:site_settings].insert(wrap_jsonb(general))
      relations[:site_settings].insert(wrap_jsonb(seo))

      result = repo.by_category("general")
      expect(result.size).to eq(1)
      expect(result.first.category).to eq("general")
    end
  end

  describe "#as_hash" do
    it "returns all settings as a hash" do
      setting1 = build(:site_setting, key: "key1", value: { "en" => "value1" })
      setting2 = build(:site_setting, key: "key2", value: { "en" => "value2" })

      relations[:site_settings].insert(wrap_jsonb(setting1))
      relations[:site_settings].insert(wrap_jsonb(setting2))

      result = repo.as_hash
      expect(result).to be_a(Hash)
      expect(result["key1"]).to eq({ "en" => "value1" })
      expect(result["key2"]).to eq({ "en" => "value2" })
    end
  end

  describe "#all_as_hash" do
    it "is an alias for as_hash" do
      setting = build(:site_setting, key: "test_key", value: { "en" => "test_value" })
      relations[:site_settings].insert(wrap_jsonb(setting))

      result = repo.all_as_hash
      expect(result).to eq(repo.as_hash)
    end
  end

  describe "#general_settings" do
    it "returns settings with general category" do
      general = build(:site_setting, key: "general", category: "general")
      other = build(:site_setting, key: "other", category: "appearance")

      relations[:site_settings].insert(wrap_jsonb(general))
      relations[:site_settings].insert(wrap_jsonb(other))

      result = repo.general_settings
      expect(result.size).to eq(1)
      expect(result.first.category).to eq("general")
    end
  end

  describe "#appearance_settings" do
    it "returns settings with appearance category" do
      appearance = build(:site_setting, key: "appearance", category: "appearance")
      other = build(:site_setting, key: "other", category: "general")

      relations[:site_settings].insert(wrap_jsonb(appearance))
      relations[:site_settings].insert(wrap_jsonb(other))

      result = repo.appearance_settings
      expect(result.size).to eq(1)
      expect(result.first.category).to eq("appearance")
    end
  end

  describe "#seo_settings" do
    it "returns settings with seo category" do
      seo = build(:site_setting, key: "seo", category: "seo")
      other = build(:site_setting, key: "other", category: "general")

      relations[:site_settings].insert(wrap_jsonb(seo))
      relations[:site_settings].insert(wrap_jsonb(other))

      result = repo.seo_settings
      expect(result.size).to eq(1)
      expect(result.first.category).to eq("seo")
    end
  end

  private

  def wrap_jsonb(attrs)
    result = attrs.dup
    result[:value] = Sequel.pg_jsonb(result[:value]) if result[:value].is_a?(Hash)
    result
  end
end
