# BlogAm Development Guide

This document covers development setup, architecture decisions, and contribution guidelines.

## Table of Contents

1. [Development Setup](#development-setup)
2. [Architecture Overview](#architecture-overview)
3. [Code Style](#code-style)
4. [Testing](#testing)
5. [Database](#database)
6. [Elasticsearch](#elasticsearch)
7. [Troubleshooting](#troubleshooting)

---

## Development Setup

### Prerequisites

- Ruby 3.2+ (recommended: use RVM or rbenv)
- PostgreSQL 14+
- Elasticsearch 8.x
- Node.js 18+

### Installation

```bash
# Clone the repository
git clone https://github.com/webgate-pro/blog_am.git
cd blog_am

# Install Ruby dependencies
bundle install

# Install Node.js dependencies
npm install

# Create configuration
cp config/settings/development.yml.example config/settings/development.yml
# Edit the file with your database credentials

# Setup database
rake db:setup

# Setup Elasticsearch index
rake search:setup

# Start the server
rake server
```

### Development Server

The default port is **2300**. Access the app at http://localhost:2300

```bash
rake server        # Starts Puma on port 2300
rake console       # Interactive console
```

### Configuration

We use the `config` gem instead of `.env` files:

```yaml
# config/settings/development.yml
database:
  url: postgres://localhost/blog_am_development

session:
  secret: dev-secret-key-change-in-production

elasticsearch:
  host: http://localhost:9200
  index_prefix: blog_am
  log: false

server:
  port: 2300
```

---

## Architecture Overview

### Hanami 2.x Patterns

BlogAm follows Hanami 2.x conventions with ROM-rb for persistence:

```
app/
├── actions/      # HTTP handlers (similar to Rails controllers)
├── relations/    # Database table definitions (ROM)
├── repos/        # Data access layer (repositories)
├── structs/      # Domain entities with business logic
├── services/     # Business logic services
└── views/        # View rendering (not heavily used - we use Liquid)
```

### Key Components

#### Actions

Handle HTTP requests. Inject dependencies via `Deps`:

```ruby
module BlogAm
  module Actions
    module Posts
      class Show < BlogAm::Action
        include Deps["repos.post_repo", "services.theme_renderer"]

        def handle(request, response)
          post = post_repo.find_published(request.params[:slug])
          return response.status = 404 unless post

          response.body = theme_renderer.render("post", { post: localize(post) })
        end
      end
    end
  end
end
```

#### Relations (ROM)

Define database tables and scopes:

```ruby
module BlogAm
  module Relations
    class Posts < BlogAm::DB::Relation
      schema :posts, infer: true do
        associations do
          belongs_to :author, relation: :users
          belongs_to :category
          has_many :taggings, as: :taggable
        end
      end

      def published
        where(status: "published")
      end

      def for_listing
        published.not_archived.recent
      end
    end
  end
end
```

#### Repositories

Provide high-level data access:

```ruby
module BlogAm
  module Repos
    class PostRepo < BlogAm::DB::Repo
      def find_published(slug)
        posts.by_slug(slug)
             .published
             .combine(:author, :category)
             .one
      end

      def all_published(limit: nil)
        query = posts.for_listing.combine(:author)
        query = query.limit(limit) if limit
        query.to_a
      end
    end
  end
end
```

#### Structs

Domain entities with business methods:

```ruby
module BlogAm
  module Structs
    class Post < BlogAm::DB::Struct
      def published?
        status == "published" && published_at && published_at <= Time.now
      end

      def localized_title(locale = I18n.locale.to_s)
        title&.dig(locale) || title&.dig("ua") || title&.values&.first
      end
    end
  end
end
```

#### Services

Business logic and external integrations:

```ruby
module BlogAm
  module Services
    class ThemeRenderer
      def render(template_name, assigns = {}, layout: "application")
        # Render Liquid template
      end
    end

    class ElasticsearchService
      def search(query, locale:, type: nil)
        # Full-text search
      end
    end
  end
end
```

---

## Code Style

### RuboCop

We use RuboCop with custom configuration:

```bash
rake rubocop        # Check style
rake rubocop_fix    # Auto-fix issues
```

Key conventions:
- Double quotes for strings
- 120 character line limit
- Frozen string literals required
- No documentation required (Style/Documentation: false)

### Naming

- **Actions**: `ModuleName::ActionName` (e.g., `Posts::Show`)
- **Repos**: `ModelRepo` (e.g., `PostRepo`)
- **Relations**: Plural model name (e.g., `Posts`)
- **Structs**: Singular model name (e.g., `Post`)

---

## Testing

### Running Tests

```bash
bundle exec rspec                    # All tests
bundle exec rspec spec/repos/        # Specific folder
bundle exec rspec spec/repos/post_repo_spec.rb:15  # Specific line
```

### Test Types

| Type | Location | Purpose |
|------|----------|---------|
| Unit | `spec/structs/` | Test struct methods |
| Repo | `spec/repos/` | Test data access |
| Service | `spec/services/` | Test business logic |
| Request | `spec/requests/` | Test HTTP endpoints |
| Feature | `spec/features/` | Integration tests |

### Factories (FactoryBot)

```ruby
# Create factory data
user = build(:user, :admin)
post = build(:post, author_id: user[:id])

# Insert into database
relations[:users].insert(user)
relations[:posts].insert(wrap_jsonb(post))
```

### Database Cleaning

Tests use `DatabaseCleaner` with transaction strategy:

```ruby
# spec/support/db/cleaning.rb
DatabaseCleaner[:sequel].strategy = :transaction
```

### Coverage

SimpleCov generates coverage reports automatically:

```bash
bundle exec rspec
open coverage/index.html
```

---

## Database

### Migrations

```bash
rake db:migrate        # Run pending migrations
rake db:status         # Check migration status
```

### Seeds

Seeds are modular, located in `config/db/seeds/`:

```
config/db/seeds/
├── 000_users.rb
├── 010_categories.rb
├── 020_tags.rb
├── 030_posts.rb
├── 040_videos.rb
├── 050_photos.rb
├── 060_comments.rb
├── 070_pages.rb
├── 080_site_settings.rb
├── 090_themes.rb
├── 100_partners.rb
└── data/
    └── posts.yml       # Post content in YAML
```

### JSONB Fields

Multilingual content is stored as JSONB:

```ruby
# Writing
post_data = {
  title: Sequel.pg_jsonb({
    "en" => "English Title",
    "ua" => "Українська назва"
  })
}

# Reading
post.title["en"]  # => "English Title"
```

---

## Elasticsearch

### Setup

```bash
# Check if ES is running
rake search:status

# Create index with mappings
rake search:setup

# Index all content
rake search:reindex

# Rebuild from scratch
rake search:rebuild
```

### Configuration

```yaml
# config/settings.yml
elasticsearch:
  host: http://localhost:9200
  index_prefix: blog_am
  log: false
```

### Searching

```ruby
service = BlogAm::Services::ElasticsearchService.new
results = service.search("putin", locale: "en", type: "post")
```

### Index Structure

All content types are indexed in a single index with fields for each locale:

```json
{
  "type": "post",
  "slug": "my-post",
  "title_en": "English Title",
  "title_ua": "Українська назва",
  "content_en": "...",
  "content_ua": "..."
}
```

---

## Troubleshooting

### ROM Relations Error: `undefined method 'none?'`

ROM Relations don't have `none?`. Use `count.zero?` instead.

### ROM SQL Error: `undefined method 'positive?'`

ROM SQL DSL doesn't support Ruby methods like `positive?`. Use `> 0`:

```ruby
# Wrong
where { taggings_count.positive? }

# Correct
where { taggings_count > 0 }
```

### Liquid Template Deprecation Warnings

If you see deprecation warnings about `Template.file_system=`, update ThemeRenderer to use `Liquid::Environment.build`.

### Database Connection Issues

Check your `config/settings/development.yml`:

```yaml
database:
  url: postgres://username:password@localhost/blog_am_development
```

### Elasticsearch Not Found

1. Check ES is running: `curl http://localhost:9200`
2. Check configuration: `config/settings.yml`
3. Rebuild index: `rake search:rebuild`

---

## Useful Commands

```bash
# Development
rake server           # Start development server
rake console          # Interactive console

# Database
rake db:setup         # Create + migrate + seed
rake db:reset         # Drop + setup
rake db:recreate      # Interactive reset

# Testing
bundle exec rspec     # Run all tests
rake quality          # RSpec + RuboCop

# Search
rake search:reindex   # Reindex all content
rake search:test[query]  # Test search

# Code Quality
rake rubocop          # Check style
rake rubocop_fix      # Auto-fix
```

---

© 2025 Jerzy Sładkowski, Webgate Systems LTD. Licensed under AGPLv3.

