/*
  # Refresh Policies and Add Performance Indexes

  1. Changes Made
    - Refresh all RLS policies with cleaner structure
    - Add performance indexes for commonly queried columns
    - Ensure pgcrypto extension is enabled for UUID generation
    - Add default company info if not exists
  
  2. Tables Updated
    - gallery_items: Refreshed policies, added display_order and is_featured indexes
    - contact_submissions: Refreshed policies for anon submissions
    - blog_posts: Refreshed policies, added slug and published indexes
    - company_info: Refreshed policies, added section index
  
  3. Security Notes
    - Public users can view published content and gallery items
    - Authenticated users have full CRUD access to all tables
    - Contact form submissions allowed from anonymous users
    
  4. Performance
    - Added indexes on frequently queried columns
    - Optimized for filtering and ordering operations
*/

-- Enable UUID generator
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

------------------------------------------------------------
-- Gallery Items Table
------------------------------------------------------------
CREATE TABLE IF NOT EXISTS gallery_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  image_url text NOT NULL,
  title text NOT NULL,
  description text DEFAULT '',
  category text DEFAULT 'general',
  display_order integer DEFAULT 0,
  is_featured boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE gallery_items ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can view gallery items" ON gallery_items;
DROP POLICY IF EXISTS "Authenticated users can insert gallery items" ON gallery_items;
DROP POLICY IF EXISTS "Authenticated users can update gallery items" ON gallery_items;
DROP POLICY IF EXISTS "Authenticated users can delete gallery items" ON gallery_items;

CREATE POLICY "Anyone can view gallery items"
  ON gallery_items FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Authenticated users can insert gallery items"
  ON gallery_items FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update gallery items"
  ON gallery_items FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete gallery items"
  ON gallery_items FOR DELETE
  TO authenticated
  USING (true);

------------------------------------------------------------
-- Contact Submissions Table
------------------------------------------------------------
CREATE TABLE IF NOT EXISTS contact_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  email text NOT NULL,
  phone text DEFAULT '',
  message text NOT NULL,
  photo_url text DEFAULT '',
  status text DEFAULT 'pending',
  created_at timestamptz DEFAULT now()
);

ALTER TABLE contact_submissions ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Only authenticated users can view contact submissions" ON contact_submissions;
DROP POLICY IF EXISTS "Anyone can submit contact forms" ON contact_submissions;
DROP POLICY IF EXISTS "Authenticated users can update contact submissions" ON contact_submissions;

CREATE POLICY "Only authenticated users can view contact submissions"
  ON contact_submissions FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Anyone can submit contact forms"
  ON contact_submissions FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update contact submissions"
  ON contact_submissions FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

------------------------------------------------------------
-- Blog Posts Table
------------------------------------------------------------
CREATE TABLE IF NOT EXISTS blog_posts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  slug text UNIQUE NOT NULL,
  content text NOT NULL,
  excerpt text DEFAULT '',
  featured_image_url text DEFAULT '',
  author text DEFAULT 'High Priority Solutions',
  published boolean DEFAULT false,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE blog_posts ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can view published blog posts" ON blog_posts;
DROP POLICY IF EXISTS "Authenticated users can insert blog posts" ON blog_posts;
DROP POLICY IF EXISTS "Authenticated users can update blog posts" ON blog_posts;
DROP POLICY IF EXISTS "Authenticated users can delete blog posts" ON blog_posts;

CREATE POLICY "Anyone can view published blog posts"
  ON blog_posts FOR SELECT
  TO anon, authenticated
  USING (published = true OR auth.uid() IS NOT NULL);

CREATE POLICY "Authenticated users can insert blog posts"
  ON blog_posts FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update blog posts"
  ON blog_posts FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete blog posts"
  ON blog_posts FOR DELETE
  TO authenticated
  USING (true);

------------------------------------------------------------
-- Company Info Table
------------------------------------------------------------
CREATE TABLE IF NOT EXISTS company_info (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  section text UNIQUE NOT NULL,
  title text NOT NULL,
  content text NOT NULL,
  image_url text DEFAULT '',
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE company_info ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can view company info" ON company_info;
DROP POLICY IF EXISTS "Authenticated users can insert company info" ON company_info;
DROP POLICY IF EXISTS "Authenticated users can update company info" ON company_info;
DROP POLICY IF EXISTS "Authenticated users can delete company info" ON company_info;

CREATE POLICY "Anyone can view company info"
  ON company_info FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Authenticated users can insert company info"
  ON company_info FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update company info"
  ON company_info FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete company info"
  ON company_info FOR DELETE
  TO authenticated
  USING (true);

------------------------------------------------------------
-- Indexes for performance
------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_gallery_display_order ON gallery_items(display_order);
CREATE INDEX IF NOT EXISTS idx_gallery_featured ON gallery_items(is_featured);
CREATE INDEX IF NOT EXISTS idx_blog_slug ON blog_posts(slug);
CREATE INDEX IF NOT EXISTS idx_blog_published ON blog_posts(published);
CREATE INDEX IF NOT EXISTS idx_company_section ON company_info(section);

------------------------------------------------------------
-- Default company info
------------------------------------------------------------
INSERT INTO company_info (section, title, content)
VALUES (
  'about',
  'About High Priority Solutions',
  'High Priority Solutions LLC specializes in professional junk removal and custom garage storage installation services. We help homeowners and businesses transform cluttered spaces into organized, functional areas.'
)
ON CONFLICT (section) DO NOTHING;
