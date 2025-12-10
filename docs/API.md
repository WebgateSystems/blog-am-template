# BlogAm API Reference

This document describes the internal API and data structures used in BlogAm.

## Table of Contents

1. [Routes](#routes)
2. [Data Structures](#data-structures)
3. [Repositories](#repositories)
4. [Services](#services)
5. [Liquid Context](#liquid-context)

---

## Routes

### Public Routes

| Method | Path | Action | Description |
|--------|------|--------|-------------|
| GET | `/` | `Home::Index` | Homepage |
| GET | `/posts` | `Posts::Index` | Articles listing |
| GET | `/posts/:slug` | `Posts::Show` | Single article |
| GET | `/videos` | `Videos::Index` | Videos listing |
| GET | `/videos/:slug` | `Videos::Show` | Single video |
| GET | `/photos` | `Photos::Index` | Photo galleries listing |
| GET | `/photos/:slug` | `Photos::Show` | Single photo gallery |
| GET | `/pages/:slug` | `Pages::Show` | Static page (about, etc.) |
| GET | `/categories/:slug` | `Categories::Show` | Category listing |
| GET | `/tags/:slug` | `Tags::Show` | Tag listing |
| GET | `/search` | `Search::Index` | Search results |
| GET | `/locale/:locale` | `Locale::Switch` | Switch language |

### URL Parameters

**Pagination:**
- `page` - Page number (default: 1)
- `per_page` - Items per page (default: 10)

**Filtering:**
- `year` - Filter by year (e.g., `2024`)
- `category` - Filter by category slug

**Search:**
- `q` - Search query
- `type` - Content type filter (`post`, `video`, `photo`)

**Locale:**
- Available: `en`, `ua`, `ru`, `pl`
- Stored in session

---

## Data Structures

### Post

```ruby
{
  id: "uuid",
  slug: "my-post-slug",
  title: { "en" => "Title", "ua" => "Заголовок", ... },
  subtitle: { "en" => "Subtitle", ... },
  lead: { "en" => "Short intro...", ... },
  content: { "en" => "<p>HTML content</p>", ... },
  author_id: "uuid",
  category_id: "uuid",
  featured: true,
  status: "published",  # draft, published, archived
  published_at: DateTime,
  published_by_id: "uuid",
  views_count: 123,
  comments_count: 5,
  source_name: "Source Name",
  source_url: "https://source.url",
  created_at: DateTime,
  updated_at: DateTime
}
```

### Video

```ruby
{
  id: "uuid",
  slug: "my-video-slug",
  title: { ... },
  subtitle: { ... },
  description: { ... },
  video_url: "https://youtube.com/watch?v=xxx",
  video_provider: "youtube",  # youtube, vimeo, uploaded
  video_external_id: "xxx",
  thumbnail_url: "https://...",
  duration: 3600,  # seconds
  author_id: "uuid",
  category_id: "uuid",
  featured: false,
  status: "published",
  published_at: DateTime,
  views_count: 456,
  comments_count: 2,
  created_at: DateTime,
  updated_at: DateTime
}
```

### Photo

```ruby
{
  id: "uuid",
  slug: "my-gallery-slug",
  title: { ... },
  subtitle: { ... },
  description: { ... },
  image_data: { ... },  # Shrine image data
  author_id: "uuid",
  category_id: "uuid",
  featured: false,
  status: "published",
  published_at: DateTime,
  views_count: 789,
  comments_count: 0,
  exif_data: { ... },
  created_at: DateTime,
  updated_at: DateTime
}
```

### Category

```ruby
{
  id: "uuid",
  slug: "politics",
  name: { "en" => "Politics", "ua" => "Політика", ... },
  description: { ... },
  parent_id: "uuid",  # nil for top-level
  category_type: "post",  # post, video, photo
  position: 1,
  created_at: DateTime,
  updated_at: DateTime
}
```

### Tag

```ruby
{
  id: "uuid",
  slug: "ukraine",
  name: "Ukraina",  # Case-sensitive, not translated
  taggings_count: 42,
  created_at: DateTime,
  updated_at: DateTime
}
```

### Comment

```ruby
{
  id: "uuid",
  commentable_type: "Post",  # Post, Video, Photo
  commentable_id: "uuid",
  author_id: "uuid",  # nil for anonymous
  author_name: "John Doe",
  author_email: "john@example.com",
  content: "Comment text...",
  parent_id: "uuid",  # nil for top-level
  status: "approved",  # pending, approved, spam, deleted
  ip_address: "192.168.1.1",
  user_agent: "Mozilla/5.0...",
  created_at: DateTime,
  updated_at: DateTime
}
```

### User

```ruby
{
  id: "uuid",
  email: "user@example.com",
  encrypted_password: "bcrypt_hash",
  display_name: { "en" => "John Doe", "ua" => "Джон Доу", ... },
  bio: { ... },
  avatar_url: "https://...",
  role: "admin",  # admin, author, moderator
  status: "active",  # active, suspended, deleted
  locale: "en",
  created_at: DateTime,
  updated_at: DateTime
}
```

### Partner

```ruby
{
  id: "uuid",
  name: { "en" => "CNN", ... },
  description: { "en" => "Cable News Network", ... },
  logo_url: "https://...",
  website_url: "https://cnn.com",
  position: 1,
  active: true,
  created_at: DateTime,
  updated_at: DateTime
}
```

### SiteSetting

```ruby
{
  id: "uuid",
  key: "site_name",
  value: { "en" => "BlogAm", "ua" => "БлогАм", ... },  # JSONB
  setting_type: "string",  # string, integer, boolean, json
  created_at: DateTime,
  updated_at: DateTime
}
```

---

## Repositories

### PostRepo

```ruby
post_repo = Hanami.app["repos.post_repo"]

# Find methods
post_repo.find(id)                    # Find by UUID
post_repo.find_by_slug(slug)          # Find by slug
post_repo.find_published(slug)        # Find published by slug
post_repo.find_with_author(id)        # Find with author relation

# List methods
post_repo.all_published               # All published posts
post_repo.recent_published(limit: 10) # Recent published
post_repo.featured_published          # Featured posts
post_repo.by_category(category_id)    # By category
post_repo.by_author(author_id)        # By author
post_repo.by_tag_id(tag_id)           # By tag
post_repo.for_year(year)              # By publication year

# Counts
post_repo.count_published             # Total published count
post_repo.published_count             # Alias

# Actions
post_repo.publish(id, published_by_id: user_id)
post_repo.increment_views(id)
```

### VideoRepo

```ruby
video_repo = Hanami.app["repos.video_repo"]

video_repo.find(id)
video_repo.find_published(slug)
video_repo.recent(limit: 6)
video_repo.featured
video_repo.by_tag_id(tag_id)
video_repo.count_published
video_repo.increment_views(id)
```

### PhotoRepo

```ruby
photo_repo = Hanami.app["repos.photo_repo"]

photo_repo.find(id)
photo_repo.find_published(slug)
photo_repo.recent(limit: 6)
photo_repo.featured
photo_repo.by_tag_id(tag_id)
photo_repo.count_published
photo_repo.increment_views(id)
```

### TagRepo

```ruby
tag_repo = Hanami.app["repos.tag_repo"]

tag_repo.find(id)
tag_repo.find_by_slug(slug)
tag_repo.all                          # All tags
tag_repo.all_with_content             # Tags with taggings_count > 0
tag_repo.for_taggable(type, id)       # Tags for specific content
tag_repo.find_or_create_by_slug(slug, name)
tag_repo.increment_count(id)
tag_repo.decrement_count(id)
tag_repo.content_years                # Years with content
```

### CommentRepo

```ruby
comment_repo = Hanami.app["repos.comment_repo"]

comment_repo.find(id)
comment_repo.for_commentable(type, id)  # Comments for content
comment_repo.pending                     # Pending moderation
comment_repo.pending_count               # Count pending
comment_repo.approve(id)
comment_repo.mark_as_spam(id)
comment_repo.soft_delete(id)
```

### PartnerRepo

```ruby
partner_repo = Hanami.app["repos.partner_repo"]

partner_repo.all                      # Active partners, ordered
```

---

## Services

### ThemeRenderer

```ruby
renderer = Hanami.app["services.theme_renderer"]

# Render template with layout
html = renderer.render("post", {
  post: { title: "...", content: "..." },
  site: { name: "BlogAm" },
  locale: "en"
}, layout: "application")

# Render without layout
html = renderer.render("post", assigns, layout: nil)

# Render raw Liquid string
html = renderer.render_string("{{ name }}", { name: "World" })

# Check template existence
renderer.template_exists?("post")  # => true/false
renderer.layout_exists?("application")  # => true/false
```

### ElasticsearchService

```ruby
es = BlogAm::Services::ElasticsearchService.new

# Check health
es.healthy?  # => true/false

# Index management
es.create_index
es.delete_index

# Index document
es.index_document("post", {
  slug: "my-post",
  title_en: "English Title",
  content_en: "..."
})

# Search
results = es.search("putin", locale: "en", type: "post")
# Returns: { hits: [...], total: 5 }
```

---

## Liquid Context

Variables available in Liquid templates:

### Global

| Variable | Type | Description |
|----------|------|-------------|
| `site` | Object | Site settings |
| `current_locale` | String | Current locale (en/ua/ru/pl) |
| `available_locales` | Array | Available locales |

### Homepage

| Variable | Type | Description |
|----------|------|-------------|
| `featured_post` | Object | Featured article |
| `featured_video` | Object | Featured video |
| `featured_photo` | Object | Featured photo |
| `latest_posts` | Array | Recent articles |
| `latest_videos` | Array | Recent videos |
| `latest_photos` | Array | Recent photos |
| `partners` | Array | Partner logos |

### Post Page

| Variable | Type | Description |
|----------|------|-------------|
| `post` | Object | Current post |
| `post.title` | String | Localized title |
| `post.content` | String | HTML content |
| `post.tags` | Array | Associated tags |
| `post.author` | Object | Author data |
| `post.category` | Object | Category data |
| `comments` | Array | Approved comments |

### List Pages

| Variable | Type | Description |
|----------|------|-------------|
| `posts` / `videos` / `photos` | Array | Content items |
| `pagination` | Object | Pagination data |
| `categories` | Array | Available categories |
| `years` | Array | Years with content |

### Search Page

| Variable | Type | Description |
|----------|------|-------------|
| `query` | String | Search query |
| `results` | Array | Search results |
| `total` | Integer | Total results count |

---

© 2025 Jerzy Sładkowski, Webgate Systems LTD. Licensed under AGPLv3.

