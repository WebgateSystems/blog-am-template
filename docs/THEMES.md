# BlogAm Liquid Theme Development Guide

This document describes how to create custom themes for BlogAm platform using the Liquid templating language.

## Table of Contents

1. [Introduction](#introduction)
2. [Theme Structure](#theme-structure)
3. [Theme Configuration](#theme-configuration)
4. [Templates](#templates)
5. [Layouts](#layouts)
6. [Partials](#partials)
7. [Variables](#variables)
8. [Filters](#filters)
9. [Multilingual Support](#multilingual-support)
10. [Assets](#assets)
11. [Best Practices](#best-practices)
12. [Compatibility with Rails](#compatibility-with-rails)

---

## Introduction

BlogAm themes use [Liquid](https://shopify.github.io/liquid/) - a safe, customer-facing template language created by Shopify. Liquid themes are:

- **Safe**: No arbitrary code execution
- **Portable**: Work in both Hanami and Rails
- **Multilingual**: Built-in support for EN/UK/RU/PL
- **Customizable**: Theme configuration via YAML

## Theme Structure

```
themes/
└── your-theme/
    ├── theme.yml              # Theme configuration
    ├── index.liquid           # Homepage template
    ├── post.liquid            # Single post template
    ├── video.liquid           # Single video template
    ├── photo.liquid           # Single photo template
    ├── page.liquid            # Static page template
    ├── category.liquid        # Category listing template
    ├── tag.liquid             # Tag listing template
    ├── search.liquid          # Search results template
    ├── 404.liquid             # Not found page
    ├── layouts/
    │   ├── application.liquid # Main layout
    │   └── post.liquid        # Post-specific layout (optional)
    ├── partials/
    │   ├── header.liquid
    │   ├── footer.liquid
    │   ├── mobile-menu.liquid
    │   ├── search-overlay.liquid
    │   ├── pagination.liquid
    │   └── ... 
    └── assets/
        ├── css/
        │   └── main.min.css
        ├── js/
        │   └── main.js
        ├── images/
        │   └── ...
        └── fonts/
            └── ...
```

## Theme Configuration

Every theme must have a `theme.yml` file:

```yaml
# theme.yml
name: "My Theme"
slug: "my-theme"
author: "Your Name"
version: "1.0.0"
description: "A beautiful blog theme"

# Supported languages
locales:
  - en
  - uk
  - ru
  - pl

# Template mappings
templates:
  index: "index.liquid"
  post: "post.liquid"
  video: "video.liquid"
  photo: "photo.liquid"
  page: "page.liquid"
  category: "category.liquid"
  tag: "tag.liquid"
  search: "search.liquid"
  404: "404.liquid"

# Layout mappings
layouts:
  default: "layouts/application.liquid"
  post: "layouts/post.liquid"

# Customizable settings
config:
  primary_color: "#000000"
  accent_color: "#ff0000"
  font_family: "Fira Sans Extra Condensed"
  show_author: true
  show_date: true
  posts_per_page: 10

# Assets to load
assets:
  css:
    - "css/main.min.css"
  js:
    - "js/main.js"
```

## Templates

### Homepage (index.liquid)

Available variables:
- `site` - Site settings
- `featured_post` - Featured (TOP) post
- `featured_video` - Featured (TOP) video
- `featured_photo` - Featured (TOP) photo
- `latest_posts` - Array of recent posts
- `latest_videos` - Array of recent videos
- `latest_photos` - Array of recent photos
- `posts` - Paginated posts array
- `has_more_posts` - Boolean for pagination

### Post Template (post.liquid)

Available variables:
- `post` - Current post object
  - `post.id` - UUID
  - `post.slug` - URL slug
  - `post.title` - Localized title
  - `post.subtitle` - Localized subtitle
  - `post.lead` - Short intro
  - `post.content` - Main content (HTML)
  - `post.featured_image_url` - Featured image
  - `post.published_at` - Publication date
  - `post.views_count` - View count
  - `post.comments_count` - Comment count
  - `post.author` - Author object
  - `post.category` - Category object
  - `post.tags` - Array of tags
- `comments` - Array of approved comments
- `related_posts` - Array of related posts

### Video Template (video.liquid)

Similar to post, with additional:
- `video.video_url` - External video URL
- `video.video_provider` - youtube/vimeo/uploaded
- `video.video_external_id` - YouTube/Vimeo ID
- `video.duration` - Duration in seconds
- `video.thumbnail_url` - Thumbnail image

### Photo Template (photo.liquid)

Similar to post, with:
- `photo.image_url` - Main image URL
- `photo.alt_text` - Accessibility text
- `photo.exif_data` - EXIF metadata

### Page Template (page.liquid)

- `page.title` - Localized title
- `page.content` - Localized content
- `page.page_type` - about/contact/terms/privacy/custom

## Layouts

Layouts wrap templates. The `{{ content }}` tag outputs the template content:

```liquid
<!DOCTYPE html>
<html lang="{{ locale }}">
<head>
  <title>{% if page_title %}{{ page_title }} – {% endif %}{{ site.name }}</title>
  <!-- ... head content ... -->
</head>
<body>
  {% include 'header' %}
  
  <main>
    {{ content }}
  </main>
  
  {% include 'footer' %}
</body>
</html>
```

## Partials

Include reusable components with `{% include 'partial_name' %}`:

```liquid
{% include 'header' %}
{% include 'pagination' %}
{% include 'post-card', post: featured_post %}
```

You can pass variables to partials:

```liquid
{% include 'post-card', post: post, show_excerpt: true %}
```

## Variables

### Global Variables

| Variable | Description |
|----------|-------------|
| `site` | Site settings object |
| `locale` | Current locale (en/uk/ru/pl) |
| `available_locales` | Array of available locales |
| `theme_slug` | Current theme slug |
| `canonical_url` | Canonical URL of current page |
| `page_title` | Page title |
| `page_description` | Meta description |

### Site Object

| Property | Description |
|----------|-------------|
| `site.name` | Site name (localized) |
| `site.tagline` | Site tagline (localized) |
| `site.description` | Site description (localized) |
| `site.logo` | Logo URL |
| `site.social_facebook` | Facebook URL |
| `site.social_twitter` | Twitter URL |
| `site.social_youtube` | YouTube URL |

## Filters

### URL Filters

```liquid
{{ post.slug | post_url }}        → /posts/my-post
{{ video.slug | video_url }}      → /videos/my-video
{{ photo.slug | photo_url }}      → /photos/my-photo
{{ tag.slug | tag_url }}          → /tags/ukraine
{{ category.slug | category_url }} → /categories/politics
{{ 'about' | page_url }}          → /pages/about
{{ 'images/logo.png' | asset_url }} → /assets/images/logo.png
```

### Content Filters

```liquid
{{ post.content | strip_html }}           → Plain text
{{ post.content | excerpt: 200 }}         → Truncated with ...
{{ post.content | truncate_words: 30 }}   → Truncated by words
{{ post.content | reading_time }}         → "5 min"
```

### Date Filters

```liquid
{{ post.published_at | date_format }}             → 14.10.2024
{{ post.published_at | date_format: '%B %d, %Y' }} → October 14, 2024
{{ post.created_at | time_ago }}                  → 2 hours ago
```

### I18n Filters

```liquid
{{ 'navigation.home' | t }}        → Home / Головна / Главная / Strona główna
{{ post.published_at | localize }} → Localized date
{{ locale }}                       → en / uk / ru / pl
```

### Asset Filters

```liquid
{{ 'css/main.css' | theme_asset }}     → /themes/my-theme/assets/css/main.css
{{ 'css/main.css' | stylesheet_tag }}  → <link rel="stylesheet" href="...">
{{ 'js/main.js' | javascript_tag }}    → <script src="..."></script>
```

## Multilingual Support

### Content Objects

All content (posts, videos, photos) have localized properties:

```liquid
{{ post.title }}      → Returns title for current locale
{{ post.content }}    → Returns content for current locale
```

The system automatically selects content for the current `locale`. If translation is not available, it falls back to Ukrainian (uk), then to any available translation.

### UI Translations

Use the `t` filter with translation keys:

```liquid
{{ 'navigation.home' | t }}
{{ 'content.read_more' | t }}
{{ 'comments.leave_comment' | t }}
```

Translation keys are defined in `config/locales/*.yml` files.

### Language Switcher

```liquid
<div class="lang-switcher">
  {% for available_locale in available_locales %}
    <a href="?locale={{ available_locale }}" 
       class="{% if available_locale == locale %}active{% endif %}">
      {{ available_locale | upcase }}
    </a>
  {% endfor %}
</div>
```

## Assets

### Linking Assets

```liquid
<!-- CSS -->
<link rel="stylesheet" href="{{ 'css/main.min.css' | theme_asset }}">

<!-- JavaScript -->
<script src="{{ 'js/main.js' | theme_asset }}"></script>

<!-- Images -->
<img src="{{ 'images/logo.png' | theme_asset }}" alt="Logo">

<!-- Fonts -->
<link rel="preload" href="{{ 'fonts/MyFont.woff2' | theme_asset }}" as="font" type="font/woff2" crossorigin>
```

### Lazy Loading Images

Use the lazyload pattern with data attributes:

```liquid
<picture>
  <source srcset="data:image/gif;base64,R0lGODlhAQABAAAAACH5BAEKAAEALAAAAAABAAEAAAICTAEAOw==" 
          data-srcset="{{ image_url }}" 
          type="image/webp">
  <img class="lazyload" 
       src="data:image/gif;base64,R0lGODlhAQABAAAAACH5BAEKAAEALAAAAAABAAEAAAICTAEAOw==" 
       data-src="{{ image_url }}" 
       alt="{{ alt_text }}">
</picture>
```

## Best Practices

### 1. Security

- Never output user content without escaping
- Use `{{ variable }}` for automatic escaping
- Use `{{ variable | escape }}` explicitly when needed

### 2. Performance

- Use lazy loading for images
- Preload critical fonts
- Minimize JavaScript
- Use CSS for animations when possible

### 3. Accessibility

- Always include `alt` attributes on images
- Use semantic HTML (`<header>`, `<main>`, `<nav>`, etc.)
- Ensure sufficient color contrast
- Add `aria-label` to icon buttons

### 4. Mobile First

- Design for mobile first, then enhance for desktop
- Use responsive images with `<picture>` element
- Test on various screen sizes

### 5. Multilingual

- Always use translation keys for UI text
- Never hardcode text in templates
- Test all four languages (EN/UK/RU/PL)

## Compatibility with Rails

These Liquid themes are designed to work identically in both Hanami and Rails:

### Data Contract

Both frameworks must provide the same data structure to templates:

```ruby
# Assigns hash structure (same in Hanami and Rails)
assigns = {
  site: {
    name: "Blog Name",
    tagline: "Tagline",
    # ...
  },
  locale: "uk",
  available_locales: ["en", "uk", "ru", "pl"],
  post: {
    id: "uuid",
    slug: "post-slug",
    title: "Localized Title",
    content: "Localized Content",
    # ...
  },
  # ...
}
```

### Renderer Interface

```ruby
class ThemeRenderer
  def initialize(theme_path:)
    # ...
  end
  
  def render(template_name, assigns = {}, layout: "application")
    # Returns HTML string
  end
end
```

### Rails Integration

```ruby
# app/controllers/posts_controller.rb
class PostsController < ApplicationController
  def show
    @post = Post.find_by!(slug: params[:slug])
    
    assigns = {
      post: post_to_liquid(@post),
      site: site_settings,
      locale: I18n.locale.to_s,
      # ...
    }
    
    html = theme_renderer.render("post", assigns)
    render html: html.html_safe, layout: false
  end
  
  private
  
  def theme_renderer
    @theme_renderer ||= ThemeRenderer.new(
      theme_path: Rails.root.join("themes", current_theme)
    )
  end
end
```

### Hanami Integration

```ruby
# app/actions/posts/show.rb
module BlogAm
  module Actions
    module Posts
      class Show < BlogAm::Action
        include Deps["repos.post_repo", "services.theme_renderer"]
        
        def handle(request, response)
          post = post_repo.find_published(request.params[:slug])
          
          assigns = {
            post: post_to_liquid(post),
            site: site_settings,
            locale: I18n.locale.to_s,
            # ...
          }
          
          response.body = theme_renderer.render("post", assigns)
        end
      end
    end
  end
end
```

---

## Creating Your First Theme

1. Copy the `default` theme folder:
   ```bash
   cp -r themes/default themes/my-theme
   ```

2. Edit `theme.yml` with your theme details

3. Customize templates and styles

4. Test with all four languages

5. Package as ZIP for distribution (optional)

---

## Need Help?

- Check the `default` theme for reference implementation
- Review Liquid documentation: https://shopify.github.io/liquid/
- Open an issue on GitHub for questions

---

© 2025 Jerzy Sładkowski, Webgate Systems LTD. Licensed under AGPLv3.

