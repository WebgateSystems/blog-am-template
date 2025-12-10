# frozen_string_literal: true

require "bcrypt"

RSpec.describe BlogAm::Repos::UserRepo, type: :repo do
  subject(:repo) { repos[:user] }

  describe "#find" do
    it "finds a user by id" do
      user = build(:user)
      relations[:users].insert(user)

      result = repo.find(user[:id])
      expect(result).not_to be_nil
      expect(result.id).to eq(user[:id])
    end

    it "returns nil for non-existent id" do
      result = repo.find(SecureRandom.uuid)
      expect(result).to be_nil
    end
  end

  describe "#find_by_email" do
    it "finds a user by email" do
      user = build(:user, email: "test@example.com")
      relations[:users].insert(user)

      result = repo.find_by_email("test@example.com")
      expect(result).not_to be_nil
      expect(result.email).to eq("test@example.com")
    end

    it "returns nil for non-existent email" do
      result = repo.find_by_email("nonexistent@example.com")
      expect(result).to be_nil
    end
  end

  describe "#all_active" do
    it "returns only active users" do
      active = build(:user, status: "active")
      inactive = build(:user, status: "inactive")

      relations[:users].insert(active)
      relations[:users].insert(inactive)

      result = repo.all_active
      expect(result.size).to eq(1)
      expect(result.first.status).to eq("active")
    end
  end

  describe "#admins" do
    it "returns only admin users" do
      admin = build(:user, :admin)
      author = build(:user, :author)

      relations[:users].insert(admin)
      relations[:users].insert(author)

      result = repo.admins
      expect(result.size).to eq(1)
      expect(result.first.role).to eq("admin")
    end
  end

  describe "#authors" do
    it "returns admin and author users (users who can write content)" do
      admin = build(:user, :admin)
      author = build(:user, :author)
      reader = build(:user, role: "reader")

      relations[:users].insert(admin)
      relations[:users].insert(author)
      relations[:users].insert(reader)

      result = repo.authors
      expect(result.size).to eq(2)
      expect(result.map(&:role)).to contain_exactly("admin", "author")
    end
  end

  describe "#authenticate" do
    let(:password) { "secure_password123" }
    let(:password_digest) { BCrypt::Password.create(password) }

    it "returns user when credentials are valid" do
      user = build(:user, email: "auth@test.com", password_digest: password_digest, status: "active")
      relations[:users].insert(user)

      result = repo.authenticate("auth@test.com", password)
      expect(result).not_to be_nil
      expect(result.email).to eq("auth@test.com")
    end

    it "returns nil when password is wrong" do
      user = build(:user, email: "auth@test.com", password_digest: password_digest, status: "active")
      relations[:users].insert(user)

      result = repo.authenticate("auth@test.com", "wrong_password")
      expect(result).to be_nil
    end

    it "returns nil when user is inactive" do
      user = build(:user, email: "inactive@test.com", password_digest: password_digest, status: "inactive")
      relations[:users].insert(user)

      result = repo.authenticate("inactive@test.com", password)
      expect(result).to be_nil
    end

    it "returns nil when email does not exist" do
      result = repo.authenticate("nonexistent@test.com", password)
      expect(result).to be_nil
    end
  end

  describe "#update_last_login" do
    it "updates last login timestamp and IP" do
      user = build(:user)
      relations[:users].insert(user)

      repo.update_last_login(user[:id], ip: "192.168.1.1")

      updated = repo.find(user[:id])
      expect(updated.last_login_at).not_to be_nil
      expect(updated.last_login_ip).to eq("192.168.1.1")
    end
  end
end
