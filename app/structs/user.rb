# frozen_string_literal: true

module BlogAm
  module Structs
    class User < BlogAm::DB::Struct
      def full_name
        [name, surname].compact.join(" ").presence || email.split("@").first
      end

      def admin?
        role == "admin"
      end

      def author?
        role.in?(["admin", "author"])
      end

      def active?
        status == "active"
      end
    end
  end
end
