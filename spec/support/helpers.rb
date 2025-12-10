# frozen_string_literal: true

module SpecHelpers
  def wrap_jsonb(attrs, fields = nil)
    fields ||= [:name, :title, :subtitle, :lead, :content, :keywords, :description, :meta_description, :menu_title]
    result = attrs.dup
    fields.each do |field|
      result[field] = Sequel.pg_jsonb(result[field]) if result[field].is_a?(Hash)
    end
    result
  end

  def app
    Hanami.app
  end

  def create_user(attrs = {})
    user_attrs = build(:user, attrs)
    app["relations.users"].insert(user_attrs)
    user_attrs
  end

  def create_category(*traits, **attrs)
    category_attrs = build(:category, *traits, **attrs)
    app["relations.categories"].insert(wrap_jsonb(category_attrs))
    category_attrs
  end

  def create_post(*traits, **attrs)
    post_attrs = build(:post, *traits, **attrs)
    app["relations.posts"].insert(wrap_jsonb(post_attrs))
    post_attrs
  end

  def create_video(*traits, **attrs)
    video_attrs = build(:video, *traits, **attrs)
    app["relations.videos"].insert(wrap_jsonb(video_attrs))
    video_attrs
  end

  def create_photo(*traits, **attrs)
    photo_attrs = build(:photo, *traits, **attrs)
    app["relations.photos"].insert(wrap_jsonb(photo_attrs))
    photo_attrs
  end

  def create_page(*traits, **attrs)
    page_attrs = build(:page, *traits, **attrs)
    app["relations.pages"].insert(wrap_jsonb(page_attrs))
    page_attrs
  end

  def create_tag(*traits, **attrs)
    tag_attrs = build(:tag, *traits, **attrs)
    app["relations.tags"].insert(tag_attrs)
    tag_attrs
  end

  def create_partner(*traits, **attrs)
    partner_attrs = build(:partner, *traits, **attrs)
    app["relations.partners"].insert(wrap_jsonb(partner_attrs))
    partner_attrs
  end

  def create_site_setting(attrs = {})
    setting_attrs = build(:site_setting, attrs)
    # Ensure value is JSONB
    if setting_attrs[:value].is_a?(Hash)
      setting_attrs[:value] = Sequel.pg_jsonb(setting_attrs[:value])
    end
    app["relations.site_settings"].insert(setting_attrs)
    setting_attrs
  end

  def create_tagging(tag:, taggable_type:, taggable_id:)
    tagging = {
      id: SecureRandom.uuid,
      tag_id: tag[:id],
      taggable_type: taggable_type,
      taggable_id: taggable_id
    }
    app["relations.taggings"].insert(tagging)
    tagging
  end

  def setup_base_data
    @user = create_user(:admin)
    @category = create_category
    create_site_setting(key: "site_name", value: { "value" => "BlogAM" })
  end
end

RSpec.configure do |config|
  config.include SpecHelpers
  config.include FactoryBot::Syntax::Methods
end
