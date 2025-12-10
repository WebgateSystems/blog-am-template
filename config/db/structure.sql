--
-- PostgreSQL database dump
--



SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    parent_id uuid,
    slug text NOT NULL,
    "position" integer DEFAULT 0,
    name jsonb DEFAULT '{}'::jsonb NOT NULL,
    description jsonb DEFAULT '{}'::jsonb,
    category_type text DEFAULT 'general'::text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: comments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.comments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid,
    parent_id uuid,
    commentable_type text NOT NULL,
    commentable_id uuid NOT NULL,
    guest_name text,
    guest_email text,
    content text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    approved_at timestamp without time zone,
    approved_by_id uuid,
    ip_address text,
    user_agent text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: media_attachments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.media_attachments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    attachable_type text NOT NULL,
    attachable_id uuid NOT NULL,
    attachment_type text DEFAULT 'image'::text NOT NULL,
    file_data jsonb NOT NULL,
    title jsonb DEFAULT '{}'::jsonb,
    alt_text jsonb DEFAULT '{}'::jsonb,
    caption jsonb DEFAULT '{}'::jsonb,
    "position" integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: pages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    author_id uuid,
    slug text NOT NULL,
    title jsonb DEFAULT '{}'::jsonb NOT NULL,
    content jsonb DEFAULT '{}'::jsonb,
    meta_description jsonb DEFAULT '{}'::jsonb,
    featured_image_data jsonb,
    page_type text DEFAULT 'custom'::text,
    status text DEFAULT 'draft'::text NOT NULL,
    published_at timestamp without time zone,
    show_in_menu boolean DEFAULT false,
    menu_position integer DEFAULT 0,
    menu_title jsonb DEFAULT '{}'::jsonb,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: partners; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.partners (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    name text NOT NULL,
    slug text NOT NULL,
    url text,
    logo_svg text,
    logo_url text,
    description jsonb DEFAULT '{}'::jsonb,
    "position" integer DEFAULT 0,
    active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: photos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.photos (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    author_id uuid NOT NULL,
    category_id uuid,
    slug text NOT NULL,
    title jsonb DEFAULT '{}'::jsonb NOT NULL,
    subtitle jsonb DEFAULT '{}'::jsonb,
    description jsonb DEFAULT '{}'::jsonb,
    alt_text jsonb DEFAULT '{}'::jsonb,
    image_data jsonb,
    exif_data jsonb DEFAULT '{}'::jsonb,
    featured boolean DEFAULT false,
    archived boolean DEFAULT false,
    status text DEFAULT 'draft'::text NOT NULL,
    published_at timestamp without time zone,
    published_by_id uuid,
    views_count integer DEFAULT 0,
    comments_count integer DEFAULT 0,
    external_source text,
    external_id text,
    external_date text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: posts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.posts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    author_id uuid NOT NULL,
    category_id uuid,
    slug text NOT NULL,
    title jsonb DEFAULT '{}'::jsonb NOT NULL,
    subtitle jsonb DEFAULT '{}'::jsonb,
    lead jsonb DEFAULT '{}'::jsonb,
    content jsonb DEFAULT '{}'::jsonb,
    keywords jsonb DEFAULT '{}'::jsonb,
    featured_image_data jsonb,
    og_image_data jsonb,
    featured boolean DEFAULT false,
    archived boolean DEFAULT false,
    status text DEFAULT 'draft'::text NOT NULL,
    published_at timestamp without time zone,
    published_by_id uuid,
    views_count integer DEFAULT 0,
    comments_count integer DEFAULT 0,
    external_source text,
    external_id text,
    external_date text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    source_url text,
    source_name text
);


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    filename text NOT NULL
);


--
-- Name: site_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.site_settings (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    key text NOT NULL,
    value jsonb,
    category text DEFAULT 'general'::text,
    description text,
    value_type text DEFAULT 'string'::text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: taggings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.taggings (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    tag_id uuid NOT NULL,
    taggable_type text NOT NULL,
    taggable_id uuid NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tags (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    slug text NOT NULL,
    name text NOT NULL,
    taggings_count integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: themes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.themes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    slug text NOT NULL,
    description text,
    author text,
    version text DEFAULT '1.0.0'::text,
    path text NOT NULL,
    config jsonb DEFAULT '{}'::jsonb,
    preview_image_data jsonb,
    status text DEFAULT 'inactive'::text NOT NULL,
    is_system boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    email text NOT NULL,
    password_digest text NOT NULL,
    name text,
    surname text,
    bio text,
    avatar_data jsonb,
    role text DEFAULT 'user'::text NOT NULL,
    locale text DEFAULT 'uk'::text,
    timezone text DEFAULT 'Europe/Kyiv'::text,
    status text DEFAULT 'active'::text NOT NULL,
    last_login_at timestamp without time zone,
    last_login_ip text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: videos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.videos (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    author_id uuid NOT NULL,
    category_id uuid,
    slug text NOT NULL,
    title jsonb DEFAULT '{}'::jsonb NOT NULL,
    subtitle jsonb DEFAULT '{}'::jsonb,
    description jsonb DEFAULT '{}'::jsonb,
    video_data jsonb,
    video_url text,
    video_provider text,
    video_external_id text,
    duration integer,
    thumbnail_data jsonb,
    featured boolean DEFAULT false,
    archived boolean DEFAULT false,
    status text DEFAULT 'draft'::text NOT NULL,
    published_at timestamp without time zone,
    published_by_id uuid,
    views_count integer DEFAULT 0,
    comments_count integer DEFAULT 0,
    external_source text,
    external_id text,
    external_date text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: comments comments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comments
    ADD CONSTRAINT comments_pkey PRIMARY KEY (id);


--
-- Name: media_attachments media_attachments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.media_attachments
    ADD CONSTRAINT media_attachments_pkey PRIMARY KEY (id);


--
-- Name: pages pages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pages
    ADD CONSTRAINT pages_pkey PRIMARY KEY (id);


--
-- Name: partners partners_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.partners
    ADD CONSTRAINT partners_pkey PRIMARY KEY (id);


--
-- Name: partners partners_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.partners
    ADD CONSTRAINT partners_slug_key UNIQUE (slug);


--
-- Name: photos photos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.photos
    ADD CONSTRAINT photos_pkey PRIMARY KEY (id);


--
-- Name: posts posts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT posts_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (filename);


--
-- Name: site_settings site_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.site_settings
    ADD CONSTRAINT site_settings_pkey PRIMARY KEY (id);


--
-- Name: taggings taggings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.taggings
    ADD CONSTRAINT taggings_pkey PRIMARY KEY (id);


--
-- Name: tags tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tags
    ADD CONSTRAINT tags_pkey PRIMARY KEY (id);


--
-- Name: themes themes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.themes
    ADD CONSTRAINT themes_pkey PRIMARY KEY (id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: videos videos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.videos
    ADD CONSTRAINT videos_pkey PRIMARY KEY (id);


--
-- Name: categories_category_type_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX categories_category_type_index ON public.categories USING btree (category_type);


--
-- Name: categories_parent_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX categories_parent_id_index ON public.categories USING btree (parent_id);


--
-- Name: categories_position_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX categories_position_index ON public.categories USING btree ("position");


--
-- Name: categories_slug_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX categories_slug_index ON public.categories USING btree (slug);


--
-- Name: comments_commentable_type_commentable_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX comments_commentable_type_commentable_id_index ON public.comments USING btree (commentable_type, commentable_id);


--
-- Name: comments_created_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX comments_created_at_index ON public.comments USING btree (created_at);


--
-- Name: comments_parent_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX comments_parent_id_index ON public.comments USING btree (parent_id);


--
-- Name: comments_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX comments_status_index ON public.comments USING btree (status);


--
-- Name: comments_user_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX comments_user_id_index ON public.comments USING btree (user_id);


--
-- Name: index_taggings_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_taggings_unique ON public.taggings USING btree (tag_id, taggable_type, taggable_id);


--
-- Name: media_attachments_attachable_type_attachable_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX media_attachments_attachable_type_attachable_id_index ON public.media_attachments USING btree (attachable_type, attachable_id);


--
-- Name: media_attachments_attachment_type_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX media_attachments_attachment_type_index ON public.media_attachments USING btree (attachment_type);


--
-- Name: media_attachments_position_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX media_attachments_position_index ON public.media_attachments USING btree ("position");


--
-- Name: pages_page_type_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pages_page_type_index ON public.pages USING btree (page_type);


--
-- Name: pages_show_in_menu_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pages_show_in_menu_index ON public.pages USING btree (show_in_menu);


--
-- Name: pages_slug_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX pages_slug_index ON public.pages USING btree (slug);


--
-- Name: pages_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pages_status_index ON public.pages USING btree (status);


--
-- Name: partners_active_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX partners_active_index ON public.partners USING btree (active);


--
-- Name: partners_position_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX partners_position_index ON public.partners USING btree ("position");


--
-- Name: partners_slug_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX partners_slug_index ON public.partners USING btree (slug);


--
-- Name: photos_author_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX photos_author_id_index ON public.photos USING btree (author_id);


--
-- Name: photos_category_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX photos_category_id_index ON public.photos USING btree (category_id);


--
-- Name: photos_featured_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX photos_featured_index ON public.photos USING btree (featured);


--
-- Name: photos_published_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX photos_published_at_index ON public.photos USING btree (published_at);


--
-- Name: photos_slug_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX photos_slug_index ON public.photos USING btree (slug);


--
-- Name: photos_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX photos_status_index ON public.photos USING btree (status);


--
-- Name: posts_author_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX posts_author_id_index ON public.posts USING btree (author_id);


--
-- Name: posts_category_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX posts_category_id_index ON public.posts USING btree (category_id);


--
-- Name: posts_external_source_external_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX posts_external_source_external_id_index ON public.posts USING btree (external_source, external_id) WHERE (external_source IS NOT NULL);


--
-- Name: posts_featured_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX posts_featured_index ON public.posts USING btree (featured);


--
-- Name: posts_published_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX posts_published_at_index ON public.posts USING btree (published_at);


--
-- Name: posts_slug_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX posts_slug_index ON public.posts USING btree (slug);


--
-- Name: posts_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX posts_status_index ON public.posts USING btree (status);


--
-- Name: site_settings_category_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX site_settings_category_index ON public.site_settings USING btree (category);


--
-- Name: site_settings_key_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX site_settings_key_index ON public.site_settings USING btree (key);


--
-- Name: taggings_tag_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX taggings_tag_id_index ON public.taggings USING btree (tag_id);


--
-- Name: taggings_taggable_type_taggable_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX taggings_taggable_type_taggable_id_index ON public.taggings USING btree (taggable_type, taggable_id);


--
-- Name: tags_name_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX tags_name_index ON public.tags USING btree (name);


--
-- Name: tags_slug_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX tags_slug_index ON public.tags USING btree (slug);


--
-- Name: themes_slug_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX themes_slug_index ON public.themes USING btree (slug);


--
-- Name: themes_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX themes_status_index ON public.themes USING btree (status);


--
-- Name: users_email_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_email_index ON public.users USING btree (email);


--
-- Name: users_role_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_role_index ON public.users USING btree (role);


--
-- Name: users_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_status_index ON public.users USING btree (status);


--
-- Name: videos_author_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX videos_author_id_index ON public.videos USING btree (author_id);


--
-- Name: videos_category_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX videos_category_id_index ON public.videos USING btree (category_id);


--
-- Name: videos_featured_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX videos_featured_index ON public.videos USING btree (featured);


--
-- Name: videos_published_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX videos_published_at_index ON public.videos USING btree (published_at);


--
-- Name: videos_slug_index; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX videos_slug_index ON public.videos USING btree (slug);


--
-- Name: videos_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX videos_status_index ON public.videos USING btree (status);


--
-- Name: videos_video_provider_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX videos_video_provider_index ON public.videos USING btree (video_provider);


--
-- Name: categories categories_parent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.categories(id) ON DELETE SET NULL;


--
-- Name: comments comments_approved_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comments
    ADD CONSTRAINT comments_approved_by_id_fkey FOREIGN KEY (approved_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: comments comments_parent_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comments
    ADD CONSTRAINT comments_parent_id_fkey FOREIGN KEY (parent_id) REFERENCES public.comments(id) ON DELETE CASCADE;


--
-- Name: comments comments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comments
    ADD CONSTRAINT comments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: pages pages_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pages
    ADD CONSTRAINT pages_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: photos photos_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.photos
    ADD CONSTRAINT photos_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: photos photos_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.photos
    ADD CONSTRAINT photos_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE SET NULL;


--
-- Name: photos photos_published_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.photos
    ADD CONSTRAINT photos_published_by_id_fkey FOREIGN KEY (published_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: posts posts_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT posts_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: posts posts_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT posts_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE SET NULL;


--
-- Name: posts posts_published_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT posts_published_by_id_fkey FOREIGN KEY (published_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: taggings taggings_tag_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.taggings
    ADD CONSTRAINT taggings_tag_id_fkey FOREIGN KEY (tag_id) REFERENCES public.tags(id) ON DELETE CASCADE;


--
-- Name: videos videos_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.videos
    ADD CONSTRAINT videos_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: videos videos_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.videos
    ADD CONSTRAINT videos_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE SET NULL;


--
-- Name: videos videos_published_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.videos
    ADD CONSTRAINT videos_published_by_id_fkey FOREIGN KEY (published_by_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--


SET search_path TO "$user", public;

INSERT INTO schema_migrations (filename) VALUES
('20241208000001_enable_uuid_extension.rb'),
('20241208000002_create_users.rb'),
('20241208000003_create_categories.rb'),
('20241208000004_create_posts.rb'),
('20241208000005_create_videos.rb'),
('20241208000006_create_photos.rb'),
('20241208000007_create_tags.rb'),
('20241208000008_create_taggings.rb'),
('20241208000009_create_comments.rb'),
('20241208000010_create_themes.rb'),
('20241208000011_create_site_settings.rb'),
('20241208000012_create_media_attachments.rb'),
('20241208000013_create_pages.rb'),
('20241208000014_create_partners.rb'),
('20241209000001_add_source_url_to_posts.rb');
