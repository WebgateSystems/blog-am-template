# frozen_string_literal: true

RSpec.describe BlogAm::Repos::CommentRepo, type: :repo do
  subject(:repo) { repos[:comment] }

  let(:user_attrs) { build(:user, :admin) }
  let(:category_attrs) { build(:category) }
  let(:post_attrs) do
    attrs = build(:post, author_id: user_attrs[:id], category_id: category_attrs[:id])
    wrap_jsonb(attrs)
  end

  before do
    relations[:users].insert(user_attrs)
    relations[:categories].insert(wrap_jsonb(category_attrs))
    relations[:posts].insert(post_attrs)
  end

  describe "#for_commentable" do
    it "returns approved comments for a post" do
      approved = build(:comment, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])
      pending = build(:comment, :pending, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])

      relations[:comments].insert(approved)
      relations[:comments].insert(pending)

      result = repo.for_commentable("Post", post_attrs[:id])
      expect(result.size).to eq(1)
      expect(result.first[:id]).to eq(approved[:id])
    end

    it "returns comments with user info" do
      comment = build(:comment, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])
      relations[:comments].insert(comment)

      result = repo.for_commentable("Post", post_attrs[:id])
      expect(result.first[:user_name]).to include(user_attrs[:name])
    end
  end

  describe "#count_for_commentable" do
    it "counts approved comments" do
      3.times { relations[:comments].insert(build(:comment, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])) }
      relations[:comments].insert(build(:comment, :pending, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id]))

      result = repo.count_for_commentable("Post", post_attrs[:id])
      expect(result).to eq(3)
    end
  end

  describe "nested comments (replies)" do
    it "returns replies for parent comment" do
      parent = build(:comment, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])
      relations[:comments].insert(parent)

      reply = build(:comment, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id], parent_id: parent[:id])
      relations[:comments].insert(reply)

      result = repo.for_commentable("Post", post_attrs[:id])
      # Parent should have replies array
      expect(result.first[:replies]).to be_an(Array)
      expect(result.first[:replies].size).to eq(1)
    end
  end

  describe "#find" do
    it "finds a comment by id" do
      comment = build(:comment, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])
      relations[:comments].insert(comment)

      result = repo.find(comment[:id])
      expect(result).not_to be_nil
      expect(result.id).to eq(comment[:id])
    end

    it "returns nil for non-existent id" do
      result = repo.find(SecureRandom.uuid)
      expect(result).to be_nil
    end
  end

  describe "#pending" do
    it "returns pending comments" do
      approved = build(:comment, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])
      pending = build(:comment, :pending, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])

      relations[:comments].insert(approved)
      relations[:comments].insert(pending)

      result = repo.pending
      expect(result.size).to eq(1)
      expect(result.first.status).to eq("pending")
    end
  end

  describe "#pending_count" do
    it "returns count of pending comments" do
      relations[:comments].insert(build(:comment, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id]))
      2.times { relations[:comments].insert(build(:comment, :pending, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])) }

      expect(repo.pending_count).to eq(2)
    end
  end

  describe "#approve" do
    it "approves a pending comment" do
      comment = build(:comment, :pending, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])
      relations[:comments].insert(comment)

      repo.approve(comment[:id], approved_by_id: user_attrs[:id])

      updated = repo.find(comment[:id])
      expect(updated.status).to eq("approved")
      expect(updated.approved_at).not_to be_nil
    end
  end

  describe "#mark_as_spam" do
    it "marks a comment as spam" do
      comment = build(:comment, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])
      relations[:comments].insert(comment)

      repo.mark_as_spam(comment[:id])

      updated = repo.find(comment[:id])
      expect(updated.status).to eq("spam")
    end
  end

  describe "#soft_delete" do
    it "marks a comment as deleted" do
      comment = build(:comment, user_id: user_attrs[:id], commentable_type: "Post", commentable_id: post_attrs[:id])
      relations[:comments].insert(comment)

      repo.soft_delete(comment[:id])

      updated = repo.find(comment[:id])
      expect(updated.status).to eq("deleted")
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
