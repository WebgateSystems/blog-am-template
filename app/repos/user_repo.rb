# frozen_string_literal: true

module BlogAm
  module Repos
    class UserRepo < BlogAm::DB::Repo
      commands :create, update: :by_pk, delete: :by_pk

      def find(id)
        users.by_id(id).one
      end

      def find_by_email(email)
        users.by_email(email).one
      end

      def all_active
        users.active.to_a
      end

      def admins
        users.admins.to_a
      end

      def authors
        users.authors.to_a
      end

      def authenticate(email, password)
        user = find_by_email(email)
        return nil unless user
        return nil unless user.status == "active"

        if BCrypt::Password.new(user.password_digest) == password
          user
        end
      end

      def update_last_login(id, ip: nil)
        update(id, last_login_at: Time.now, last_login_ip: ip)
      end
    end
  end
end
