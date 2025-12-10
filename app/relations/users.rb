# frozen_string_literal: true

module BlogAm
  module Relations
    class Users < BlogAm::DB::Relation
      schema :users, infer: true do
        associations do
          has_many :posts, foreign_key: :author_id
          has_many :videos, foreign_key: :author_id
          has_many :photos, foreign_key: :author_id
          has_many :comments
          has_many :pages, foreign_key: :author_id
        end
      end

      def by_id(id)
        where(id: id)
      end

      def by_email(email)
        where(email: email.downcase)
      end

      def active
        where(status: "active")
      end

      def admins
        where(role: "admin")
      end

      def authors
        where(role: ["admin", "author"])
      end
    end
  end
end
