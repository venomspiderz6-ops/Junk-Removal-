/*
  # Create All Database Tables

  1. New Tables
    - `gallery_items` - Store project photos for the gallery
      - `id` (uuid, primary key)
      - `image_url` (text) - URL or storage path for the image
      - `title` (text) - Title of the project
      - `description` (text) - Description of the project
      - `category` (text) - Category for filtering
      - `display_order` (integer) - Order to display images
      - `is_featured` (boolean) - Whether to show in homepage slideshow
      - `created_at` (timestamptz)
      - `updated_at` (timestamptz)
    
    - `contact_submissions` - Store contact form submissions
      - `id` (uuid, primary key)
      - `name` (text) - Customer name
      - `email` (text) - Customer email
      - `phone` (text) - Customer phone
      - `message` (text) - Customer message
      - `photo_url` (text) - Optional photo upload URL
      - `status` (text) - Submission status (pending, contacted, completed)
      - `created_at` (timestamptz)
    
    - `blog_posts` - Store blog articles
      - `id` (uuid, primary key)
      - `title` (text) - Post title
      - `slug` (text, unique) - URL-friendly identifier
      - `content` (text) - Full post content
      - `excerpt` (text) - Short preview text
      - `featured_image_url` (text) - Featured image URL or storage path
      - `author` (text) - Author name
      - `published` (boolean) - Whether post is published
      - `created_at` (timestamptz)
      - `updated_at` (timestamptz)
    
    - `company_info` - Store editable company information
      - `id` (uuid, primary key)
      - `section` (text, unique) - Section identifier (about, services, etc)
      - `title` (text) - Section title
      - `content` (text) - Section content
      - `image_url` (text) - Optional image
      - `updated_at` (timestamptz)

  2. Security
    - Enable RLS on all tables
    - Public can view published content
    - Authenticated users can manage all content
    - Anyone can submit contact forms

  3. Indexes
    - Performance indexes on frequently queried columns
*/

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

CREATE TABLE IF NOT EXISTS company_info (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  section text UNIQUE NOT NULL,
  title text NOT NULL,
  content text NOT NULL,
  image_url text DEFAULT '',
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE company_info ENABLE ROW LEVEL SECURITY;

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

CREATE INDEX IF NOT EXISTS idx_gallery_display_order ON gallery_items(display_order);
CREATE INDEX IF NOT EXISTS idx_gallery_featured ON gallery_items(is_featured);
CREATE INDEX IF NOT EXISTS idx_blog_slug ON blog_posts(slug);
CREATE INDEX IF NOT EXISTS idx_blog_published ON blog_posts(published);
CREATE INDEX IF NOT EXISTS idx_company_section ON company_info(section);

INSERT INTO company_info (section, title, content) VALUES
  ('about', 'About High Priority Solutions', 'High Priority Solutions LLC specializes in professional junk removal and custom garage storage installation services. We help homeowners and businesses transform cluttered spaces into organized, functional areas.')
ON CONFLICT (section) DO NOTHING;