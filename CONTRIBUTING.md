# Contributing to BlogAm

Thank you for your interest in contributing to BlogAm! This document provides guidelines and instructions for contributing.

## Code of Conduct

Please be respectful and constructive in all interactions. We welcome contributors of all backgrounds and experience levels.

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone https://github.com/YOUR-USERNAME/blog_am.git`
3. Set up the development environment (see [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md))
4. Create a feature branch: `git checkout -b feature/your-feature-name`

## Development Workflow

### Before You Start

1. Check existing issues and PRs to avoid duplicate work
2. For major changes, open an issue first to discuss

### Making Changes

1. Follow the existing code style (RuboCop will help)
2. Write tests for new functionality
3. Update documentation if needed
4. Keep commits atomic and well-described

### Running Tests

```bash
# Run all tests
bundle exec rspec

# Run with coverage
bundle exec rspec
open coverage/index.html

# Check code style
rake rubocop
```

### Commit Messages

Use clear, descriptive commit messages:

```
feat: Add Elasticsearch search functionality
fix: Correct locale persistence across pages
docs: Update API documentation
test: Add PostRepo spec coverage
refactor: Extract comment validation logic
```

Prefixes:
- `feat:` - New feature
- `fix:` - Bug fix
- `docs:` - Documentation only
- `test:` - Adding or updating tests
- `refactor:` - Code refactoring (no functional change)
- `style:` - Code style/formatting
- `chore:` - Maintenance tasks

## Pull Request Process

1. Update the CHANGELOG.md with your changes
2. Ensure all tests pass: `bundle exec rspec`
3. Ensure RuboCop passes: `rake rubocop`
4. Update documentation if needed
5. Submit the PR with a clear description

### PR Description Template

```markdown
## Summary
Brief description of changes

## Changes
- Change 1
- Change 2

## Testing
How was this tested?

## Screenshots (if UI changes)
Before/After images
```

## Code Style

### Ruby

- Use frozen string literals
- Double quotes for strings
- 120 character line limit
- Follow RuboCop rules (see `.rubocop.yml`)

```ruby
# frozen_string_literal: true

module BlogAm
  module Actions
    module Posts
      class Show < BlogAm::Action
        include Deps["repos.post_repo"]

        def handle(request, response)
          post = post_repo.find_published(request.params[:slug])
          # ...
        end
      end
    end
  end
end
```

### Liquid Templates

- Use 2-space indentation
- Use translation keys for all UI text
- Never hardcode text in templates

```liquid
<h1>{{ 'content.title' | t }}</h1>
{% for post in posts %}
  <article>{{ post.title }}</article>
{% endfor %}
```

### CSS

- Use BEM naming convention
- Mobile-first approach
- Use CSS variables for theming

```css
.section-articles__item {
  padding: var(--spacing-md);
}

.section-articles__item--featured {
  background: var(--color-accent);
}
```

## Testing Guidelines

### What to Test

- All repository methods
- Service business logic
- HTTP endpoints (request specs)
- Critical user flows (feature specs)

### Test Structure

```ruby
RSpec.describe BlogAm::Repos::PostRepo do
  describe "#find_published" do
    context "when post exists and is published" do
      it "returns the post" do
        # ...
      end
    end

    context "when post is draft" do
      it "returns nil" do
        # ...
      end
    end
  end
end
```

### Factories

Use FactoryBot for test data:

```ruby
# spec/factories/posts.rb
FactoryBot.define do
  factory :post do
    slug { "test-post-#{SecureRandom.hex(4)}" }
    title { { "en" => "Test Post", "ua" => "Тестовий пост" } }
    status { "published" }
    # ...
  end
end
```

## Reporting Issues

### Bug Reports

Include:
1. Steps to reproduce
2. Expected behavior
3. Actual behavior
4. Environment (Ruby version, OS, etc.)
5. Screenshots if applicable

### Feature Requests

Include:
1. Problem description
2. Proposed solution
3. Alternatives considered
4. Mockups if UI-related

## Questions?

- Check the documentation in `/docs`
- Open a GitHub issue with the `question` label
- Contact the maintainers

## License

By contributing, you agree that your contributions will be licensed under the AGPLv3 license.

---

© 2025 Jerzy Sładkowski, Webgate Systems LTD

