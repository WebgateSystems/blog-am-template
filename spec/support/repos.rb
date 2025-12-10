# frozen_string_literal: true

# Tag repo specs as :db to enable database cleaning
RSpec.configure do |config|
  config.define_derived_metadata(type: :repo) do |metadata|
    metadata[:db] = true
  end

  config.include(Module.new do
    def app
      Hanami.app
    end

    def relations
      @relations ||= {
        users: app["relations.users"],
        categories: app["relations.categories"],
        tags: app["relations.tags"],
        posts: app["relations.posts"],
        videos: app["relations.videos"],
        photos: app["relations.photos"],
        taggings: app["relations.taggings"],
        comments: app["relations.comments"],
        site_settings: app["relations.site_settings"],
        pages: app["relations.pages"],
        themes: app["relations.themes"],
        partners: app["relations.partners"],
        media_attachments: app["relations.media_attachments"]
      }
    end

    def repos
      @repos ||= {
        user: app["repos.user_repo"],
        category: app["repos.category_repo"],
        tag: app["repos.tag_repo"],
        post: app["repos.post_repo"],
        video: app["repos.video_repo"],
        photo: app["repos.photo_repo"],
        comment: app["repos.comment_repo"],
        site_setting: app["repos.site_setting_repo"],
        page: app["repos.page_repo"],
        theme: app["repos.theme_repo"],
        partner: app["repos.partner_repo"],
        tagging: app["repos.tagging_repo"],
        media_attachment: app["repos.media_attachment_repo"]
      }
    end
  end, type: :repo)
end
