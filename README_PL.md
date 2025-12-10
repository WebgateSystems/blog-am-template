# BlogAm - Wielojęzyczna Platforma Blogowa

BlogAm to wielojęzyczna platforma blogowa zbudowana na Hanami 2.3.2, z systemem tematów opartym na Liquid i wyszukiwaniem Elasticsearch. Projekt jest zaprojektowany tak, aby być kompatybilnym z Ruby on Rails, umożliwiając łatwy eksport/import danych między aplikacjami.

## 🌍 Języki

- 🇬🇧 English (en)
- 🇵🇱 Polski (pl)
- 🇺🇦 Українська (ua) - domyślny
- 🇷🇺 Русский (ru)

## 🚀 Szybki Start

### Wymagania

- Ruby 3.2+
- PostgreSQL 14+
- Elasticsearch 8.x
- Node.js 18+ (dla asset pipeline)

### Instalacja

```bash
# Sklonuj repozytorium
git clone https://github.com/webgate-pro/blog_am.git
cd blog_am

# Zainstaluj zależności Ruby
bundle install

# Zainstaluj zależności Node.js
npm install

# Skopiuj i dostosuj konfigurację
cp config/settings/development.yml.example config/settings/development.yml

# Utwórz bazę danych i uruchom migracje
rake db:setup

# Uruchom serwer deweloperski
rake server
```

### Konfiguracja (YAML)

Projekt używa gem `config` zamiast zmiennych środowiskowych `.env`:

```yaml
# config/settings/development.yml
database:
  url: postgres://localhost/blog_am_development

session:
  secret: your-secret-key-here-at-least-64-characters

elasticsearch:
  host: http://localhost:9200
  index_prefix: blog_am
```

## 📁 Struktura Projektu

```
blog_am/
├── app/
│   ├── actions/          # Akcje HTTP (kontrolery)
│   ├── relations/        # Definicje tabel (ROM)
│   ├── repos/            # Repozytoria (dostęp do danych)
│   ├── structs/          # Struktury danych (encje)
│   ├── services/         # Serwisy biznesowe
│   │   ├── theme_renderer.rb      # Renderer Liquid
│   │   └── elasticsearch_service.rb
│   └── views/            # Widoki Hanami
├── config/
│   ├── db/
│   │   ├── migrate/      # Migracje bazy danych
│   │   └── seeds/        # Dane początkowe (modułowe)
│   │       ├── 000_users.rb
│   │       ├── 010_categories.rb
│   │       ├── 020_tags.rb
│   │       ├── 030_posts.rb
│   │       └── data/posts.yml   # Treści w YAML
│   ├── locales/          # Tłumaczenia I18n
│   ├── settings/         # Konfiguracja per-environment
│   └── routes.rb         # Routing
├── lib/tasks/            # Rake tasks
│   ├── db.rake           # Zarządzanie bazą danych
│   ├── search.rake       # Elasticsearch
│   ├── server.rake       # Serwer deweloperski
│   └── quality.rake      # RuboCop, SimpleCov
├── themes/               # Tematy Liquid
│   └── default/
│       ├── layouts/
│       ├── partials/
│       ├── assets/
│       └── theme.yml
├── spec/                 # Testy RSpec
│   ├── factories/        # FactoryBot
│   ├── repos/            # Testy repozytoriów
│   ├── services/         # Testy serwisów
│   ├── requests/         # Testy HTTP
│   ├── features/         # Testy integracyjne
│   └── structs/          # Testy struktur
└── docs/                 # Dokumentacja
```

## 🛠️ Rake Tasks

### Baza danych

```bash
rake db:create          # Utwórz bazę danych
rake db:drop            # Usuń bazę danych
rake db:migrate         # Uruchom migracje
rake db:seed            # Załaduj dane początkowe
rake db:setup           # create + migrate + seed
rake db:reset           # drop + setup
rake db:recreate        # reset z potwierdzeniem
rake db:status          # Status migracji
```

### Serwer

```bash
rake server             # Uruchom Puma na porcie 2300
rake console            # Hanami console
```

### Elasticsearch

```bash
rake search:status      # Sprawdź status ES
rake search:setup       # Utwórz indeks
rake search:reindex     # Przeindeksuj wszystko
rake search:rebuild     # drop + setup + reindex
rake search:test[query] # Testuj wyszukiwanie
```

### Jakość kodu

```bash
rake rubocop            # Sprawdź styl kodu
rake rubocop_fix        # Automatycznie napraw
rake quality            # RSpec + RuboCop
rake quality:coverage   # RSpec z SimpleCov
```

## 🗄️ Schemat Bazy Danych

### Główne tabele

| Tabela | Opis |
|--------|------|
| `users` | Użytkownicy i administratorzy |
| `posts` | Artykuły/wpisy blogowe |
| `videos` | Materiały wideo |
| `photos` | Galeria zdjęć |
| `tags` | Tagi |
| `taggings` | Relacja many-to-many dla tagów (polimorficzna) |
| `categories` | Kategorie (hierarchiczne) |
| `comments` | Komentarze (polimorficzne) |
| `pages` | Strony statyczne (O mnie, Regulamin) |
| `themes` | Zainstalowane tematy |
| `site_settings` | Ustawienia strony (JSONB) |
| `partners` | Partnerzy/Przyjaciele bloga |
| `media_attachments` | Załączniki multimedialne |

### Kluczowe cechy

- **UUID** jako klucze główne (ochrona przed skanowaniem)
- **JSONB** dla wielojęzycznych treści (`title`, `content`, etc.)
- **Pełna kompatybilność z Rails** (konwencje nazewnictwa)
- **Polimorficzne relacje** (tagi, komentarze, załączniki)

## 🔍 Wyszukiwanie (Elasticsearch)

BlogAm wykorzystuje Elasticsearch do pełnotekstowego wyszukiwania w wielu językach:

```bash
# Konfiguracja w config/settings.yml
elasticsearch:
  host: http://localhost:9200
  index_prefix: blog_am
  log: false

# Przeindeksuj po zmianach
rake search:reindex
```

Wyszukiwanie obejmuje:
- Tytuły, podtytuły, leady, treści
- Wszystkie wersje językowe
- Fuzzy matching (tolerancja literówek)
- Highlighting wyników

## 🎨 System Tematów (Liquid)

BlogAm używa [Liquid](https://shopify.github.io/liquid/) jako silnika szablonów:

### Struktura tematu

```
themes/my-theme/
├── theme.yml           # Metadane tematu
├── layouts/
│   └── application.liquid
├── partials/
├── index.liquid        # Strona główna
├── post.liquid         # Pojedynczy artykuł
├── posts/index.liquid  # Lista artykułów
├── videos/
├── photos/
├── search/
└── assets/
    ├── css/
    ├── js/
    └── img/
```

### Dostępne filtry

```liquid
{{ 'navigation.home' | t }}              {# Tłumaczenie I18n #}
{{ post.published_at | date_format }}    {# Formatowanie daty #}
{{ post.content | strip_html | truncate_words: 50 }}
{{ post | post_url }}                    {# URL do posta #}
{{ content | reading_time }} min         {# Czas czytania #}
```

Szczegółowa dokumentacja: [docs/THEMES.md](docs/THEMES.md)

## 🌐 Wielojęzyczność

### Treści (JSONB)

```ruby
# Struktura wielojęzycznego pola w bazie
{
  "en" => "Title in English",
  "ua" => "Заголовок українською",
  "ru" => "Заголовок на русском",
  "pl" => "Tytuł po polsku"
}
```

### UI (I18n)

```yaml
# config/locales/ua.yml
ua:
  navigation:
    home: "Головна"
    about: "Про мене"
```

```liquid
{{ 'navigation.home' | t }}
```

### Zmiana języka

```
GET /locale/en  # Przełącz na angielski
GET /locale/ua  # Przełącz na ukraiński
```

## 🧪 Testy

```bash
# Uruchom wszystkie testy
bundle exec rspec

# Uruchom konkretny plik
bundle exec rspec spec/repos/post_repo_spec.rb

# Z pokryciem kodu (SimpleCov)
bundle exec rspec
open coverage/index.html

# Tylko szybkie testy (bez features)
bundle exec rspec --tag ~type:feature
```

### Struktura testów

- `spec/repos/` - Testy repozytoriów (CRUD, zapytania)
- `spec/services/` - Testy serwisów (ThemeRenderer, Elasticsearch)
- `spec/requests/` - Testy HTTP (akcje, routing)
- `spec/features/` - Testy integracyjne (przeglądarki)
- `spec/structs/` - Testy struktur danych

### Pokrycie kodu

Aktualnie: ~82% Line Coverage, ~33% Branch Coverage

## 🔒 Bezpieczeństwo

- **UUID** zamiast inkrementalnych ID (ochrona przed skanowaniem)
- **BCrypt** dla haseł
- **Liquid** - bezpieczny język szablonów (brak wykonywania kodu Ruby)
- **CSRF protection** w formularzach
- **Sanityzacja** treści użytkowników
- **Content Security Policy** headers

## 📦 Kompatybilność z Rails

Baza danych jest zaprojektowana zgodnie z konwencjami Rails:

```ruby
# W aplikacji Rails
class Post < ApplicationRecord
  belongs_to :author, class_name: "User"
  belongs_to :category
  has_many :taggings, as: :taggable
  has_many :tags, through: :taggings
  has_many :comments, as: :commentable
  
  # Wielojęzyczność z gem mobility
  extend Mobility
  translates :title, :subtitle, :lead, :content, backend: :jsonb
end
```

## 📋 Status Projektu

- [x] Etap 1: Struktura danych i migracje (UUID, kompatybilne z Rails)
- [x] Etap 2: Seedy wielojęzyczne EN/UA/RU/PL
- [x] Etap 3: Adaptacja layoutu HTML/CSS/JS
- [x] Etap 4: System tematów Liquid + dokumentacja
- [x] Etap 5: Testy RSpec (82% pokrycia)
- [x] Elasticsearch wyszukiwarka
- [x] RuboCop + SimpleCov
- [ ] Etap 6: Panel administracyjny

## 👤 Autor i Licencja

**Autor:** Jerzy Sładkowski  
**Firma:** [Webgate Systems LTD](https://webgate.pro)  
**Blog:** Ayder Muzhdabaiev

**Licencja:** [GNU Affero General Public License v3.0](LICENSE.md)

---

*Ten projekt jest częścią większej platformy medialnej.*
