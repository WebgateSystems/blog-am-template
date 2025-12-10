# frozen_string_literal: true

module BlogAm
  module Repos
    class CommentRepo < BlogAm::DB::Repo
      commands :create, update: :by_pk, delete: :by_pk

      def find(id)
        comments.by_id(id).one
      end

      def for_commentable(type, id, status: "approved")
        # Get root comments with user info via raw SQL join
        root_comments = comments.dataset
          .left_join(:users, id: :user_id)
          .where(commentable_type: type, commentable_id: id, Sequel[:comments][:status] => status, parent_id: nil)
          .order(Sequel.desc(Sequel[:comments][:created_at]))
          .select_all(:comments)
          .select_append(Sequel[:users][:name].as(:user_first_name))
          .select_append(Sequel[:users][:surname].as(:user_last_name))
          .to_a

        # Load replies for each root comment
        root_comments.map do |comment|
          reply_rows = comments.dataset
            .left_join(:users, id: :user_id)
            .where(parent_id: comment[:id], Sequel[:comments][:status] => status)
            .order(Sequel.desc(Sequel[:comments][:created_at]))
            .select_all(:comments)
            .select_append(Sequel[:users][:name].as(:user_first_name))
            .select_append(Sequel[:users][:surname].as(:user_last_name))
            .to_a

          user_name = [comment[:user_first_name], comment[:user_last_name]].compact.join(" ")
          user_name = nil if user_name.empty?

          {
            id: comment[:id],
            content: comment[:content],
            created_at: comment[:created_at],
            guest_name: comment[:guest_name],
            user_name: user_name,
            replies: reply_rows.map do |reply|
              reply_user_name = [reply[:user_first_name], reply[:user_last_name]].compact.join(" ")
              reply_user_name = nil if reply_user_name.empty?
              {
                id: reply[:id],
                content: reply[:content],
                created_at: reply[:created_at],
                guest_name: reply[:guest_name],
                user_name: reply_user_name
              }
            end
          }
        end
      end

      def recent_approved(limit: 10)
        comments.approved
          .recent
          .limit(limit)
          .combine(:user)
          .to_a
      end

      def pending
        comments.pending
          .recent
          .combine(:user)
          .to_a
      end

      def pending_count
        comments.pending.count
      end

      def approve(id, approved_by_id:)
        update(id,
               status: "approved",
               approved_at: Time.now,
               approved_by_id: approved_by_id)
      end

      def mark_as_spam(id)
        update(id, status: "spam")
      end

      def soft_delete(id)
        update(id, status: "deleted")
      end

      def replies_for(parent_id)
        comments.where(parent_id: parent_id)
          .approved
          .recent
          .combine(:user)
          .to_a
      end

      def count_for_commentable(type, id)
        comments.for_commentable(type, id)
          .approved
          .count
      end
    end
  end
end
