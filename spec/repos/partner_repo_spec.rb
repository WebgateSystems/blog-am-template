# frozen_string_literal: true

RSpec.describe BlogAm::Repos::PartnerRepo, type: :repo do
  subject(:repo) { repos[:partner] }

  describe "#all_active" do
    it "returns only active partners" do
      active = build(:partner, name: "Active Partner")
      inactive = build(:partner, :inactive, name: "Inactive Partner")

      relations[:partners].insert(wrap_jsonb(active))
      relations[:partners].insert(wrap_jsonb(inactive))

      result = repo.all_active
      expect(result.size).to eq(1)
      expect(result.first.name).to eq("Active Partner")
    end

    it "orders by position" do
      p1 = build(:partner, name: "Third", position: 3)
      p2 = build(:partner, name: "First", position: 1)
      p3 = build(:partner, name: "Second", position: 2)

      relations[:partners].insert(wrap_jsonb(p1))
      relations[:partners].insert(wrap_jsonb(p2))
      relations[:partners].insert(wrap_jsonb(p3))

      result = repo.all_active
      expect(result.map(&:name)).to eq(["First", "Second", "Third"])
    end
  end

  describe "#find_by_slug" do
    it "finds a partner by slug" do
      partner = build(:partner, slug: "cnn", name: "CNN")
      relations[:partners].insert(wrap_jsonb(partner))

      result = repo.find_by_slug("cnn")
      expect(result).not_to be_nil
      expect(result.name).to eq("CNN")
    end

    it "returns nil for non-existent slug" do
      result = repo.find_by_slug("non-existent")
      expect(result).to be_nil
    end
  end

  describe "#all" do
    it "returns all partners ordered by position" do
      active = build(:partner, name: "Active", position: 1)
      inactive = build(:partner, :inactive, name: "Inactive", position: 2)

      relations[:partners].insert(wrap_jsonb(active))
      relations[:partners].insert(wrap_jsonb(inactive))

      result = repo.all
      expect(result.size).to eq(2)
      expect(result.map(&:name)).to eq(["Active", "Inactive"])
    end
  end

  private

  def wrap_jsonb(attrs)
    jsonb_fields = [:description]
    result = attrs.dup
    jsonb_fields.each do |field|
      result[field] = Sequel.pg_jsonb(result[field]) if result[field].is_a?(Hash)
    end
    result
  end
end
