# Changelog

All notable changes to BlogAm will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Administrative panel for content management
- Automatic Elasticsearch reindexing on content save

---

## [0.3.0] - 2025-12-10

### Added
- Elasticsearch full-text search across all content types
- Multilingual search support (EN, UA, RU, PL)
- Fuzzy matching and highlighting in search results
- RuboCop integration for code quality
- SimpleCov for test coverage reporting
- Comprehensive RSpec test suite (~82% coverage)
- Rake tasks for search management (`search:setup`, `search:reindex`, `search:rebuild`)
- Rake tasks for code quality (`rubocop`, `rubocop_fix`, `quality`)
- `docs/DEVELOPMENT.md` - Developer documentation
- `docs/API.md` - API reference

### Changed
- Modular seed structure (`config/db/seeds/*.rb`)
- Post content moved to YAML files (`config/db/seeds/data/posts.yml`)
- Refactored ThemeRenderer to use `Liquid::Environment` (removes deprecation warnings)
- Updated locale code from `uk` to `ua` for Ukrainian

### Fixed
- Cyrillic search in Elasticsearch (removed asciifolding filter)
- HTML stripping preserves spaces around block elements
- Frozen action instance error in search
- ROM SQL DSL compatibility (`positive?` → `> 0`)
- JSONB value handling in tests

---

## [0.2.0] - 2025-12-08

### Added
- Comments system with polymorphic associations
- Reply functionality for comments
- Partner/Friends section in footer
- Social media icons (Facebook, Bluesky, YouTube, Instagram, Threads)
- Source attribution for articles (source_name, source_url)
- View counting with session-based deduplication
- Tag pages showing all associated content
- Category filtering
- Year filtering for archives
- Real articles from pravda.com.ua

### Changed
- Footer layout matches original design
- Newsletter section styling
- Article page layout with proper spacing
- Mobile responsiveness improvements

### Fixed
- Locale persistence across pages
- Article title links on index pages
- Social media icon SVG paths
- Footer partner tooltips

---

## [0.1.0] - 2025-12-05

### Added
- Initial Hanami 2.3.2 setup
- PostgreSQL database with UUID primary keys
- Liquid template engine integration
- Multilingual content support (JSONB)
- I18n for UI translations (EN, UA, RU, PL)
- Default theme with full layout
- Core models: User, Post, Video, Photo, Category, Tag, Comment, Page
- Polymorphic tagging system
- Site settings management
- Theme configuration via YAML
- Database migrations compatible with Rails conventions
- Seed data for all languages
- YAML-based configuration (config gem, no .env files)
- Custom Rake tasks for database management
- Hot-reloading in development (Guard + Puma)

### Security
- UUID primary keys (prevents ID enumeration)
- BCrypt password hashing
- Liquid sandboxed templates
- CSRF protection

---

## Version History

| Version | Date | Highlights |
|---------|------|------------|
| 0.3.0 | 2025-12-10 | Elasticsearch, RSpec tests, RuboCop |
| 0.2.0 | 2025-12-08 | Comments, Partners, Layout fixes |
| 0.1.0 | 2025-12-05 | Initial release |

---

© 2025 Jerzy Sładkowski, Webgate Systems LTD. Licensed under AGPLv3.

