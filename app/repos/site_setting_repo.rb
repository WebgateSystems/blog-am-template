# frozen_string_literal: true

module BlogAm
  module Repos
    class SiteSettingRepo < BlogAm::DB::Repo
      commands :create, update: :by_pk, delete: :by_pk

      def find(id)
        site_settings.where(id: id).one
      end

      def get(key)
        setting = site_settings.by_key(key).one
        setting&.value
      end

      def set(key, value, category: "general", value_type: nil, description: nil)
        existing = site_settings.by_key(key).one

        attrs = { value: value }
        attrs[:category] = category if category
        attrs[:value_type] = value_type if value_type
        attrs[:description] = description if description

        if existing
          update(existing.id, attrs.merge(updated_at: Time.now))
        else
          create(attrs.merge(key: key))
        end
      end

      def all
        site_settings.to_a
      end

      def by_category(category)
        site_settings.by_category(category).to_a
      end

      def as_hash
        site_settings.to_a.each_with_object({}) do |setting, hash|
          hash[setting.key] = setting.value
        end
      end

      def all_as_hash
        as_hash
      end

      def general_settings
        by_category("general")
      end

      def appearance_settings
        by_category("appearance")
      end

      def seo_settings
        by_category("seo")
      end
    end
  end
end
