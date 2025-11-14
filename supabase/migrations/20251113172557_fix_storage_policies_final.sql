/*
  # Fix Storage Bucket Policies - Comprehensive Solution

  ## Summary
  This migration resolves image upload failures by ensuring all storage buckets have proper Row Level Security policies.

  ## Changes Made
  
  1. **Policy Cleanup**
     - Drops all existing conflicting policies on storage.objects table
     - Ensures clean slate for new policy creation
  
  2. **New Policies Created**
     For each bucket (gallery, blog-images, blog_images, contact_photos, company_images):
     - INSERT policy: Authenticated users can upload images
     - UPDATE policy: Authenticated users can modify images
     - DELETE policy: Authenticated users can remove images
     - SELECT policy: Public (everyone) can view images
  
  ## Security
  - Upload/Update/Delete operations require authentication (authenticated role)
  - View operations are public (no authentication required)
  - All buckets remain public for easy image access
  - 5MB file size limits enforced at bucket level
  - Only image MIME types allowed

  ## Important Notes
  - Handles both blog-images (hyphen) and blog_images (underscore) bucket names
  - Policies use authenticated role for write operations
  - Public role allows read-only access for viewing images
*/

-- =====================================================
-- DROP ALL EXISTING STORAGE POLICIES
-- =====================================================

DROP POLICY IF EXISTS "Allow all operations on gallery" ON storage.objects;
DROP POLICY IF EXISTS "Allow all operations on blog_images" ON storage.objects;
DROP POLICY IF EXISTS "Allow all operations on blog-images" ON storage.objects;
DROP POLICY IF EXISTS "Allow all operations on contact_photos" ON storage.objects;
DROP POLICY IF EXISTS "Allow all operations on company_images" ON storage.objects;

DROP POLICY IF EXISTS "Authenticated can insert blog-images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated can update blog-images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated can delete blog-images" ON storage.objects;
DROP POLICY IF EXISTS "Public can select blog-images" ON storage.objects;

DROP POLICY IF EXISTS "Authenticated users can upload gallery images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can update gallery images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete gallery images" ON storage.objects;
DROP POLICY IF EXISTS "Public can view gallery images" ON storage.objects;

DROP POLICY IF EXISTS "Authenticated users can upload blog_images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can update blog_images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete blog_images" ON storage.objects;
DROP POLICY IF EXISTS "Public can view blog_images" ON storage.objects;

DROP POLICY IF EXISTS "Authenticated users can upload contact photos" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can update contact photos" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete contact photos" ON storage.objects;
DROP POLICY IF EXISTS "Public can view contact photos" ON storage.objects;

DROP POLICY IF EXISTS "Authenticated users can upload company images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can update company images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete company images" ON storage.objects;
DROP POLICY IF EXISTS "Public can view company images" ON storage.objects;

-- =====================================================
-- GALLERY BUCKET POLICIES
-- =====================================================

CREATE POLICY "Gallery: Authenticated users can upload"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'gallery');

CREATE POLICY "Gallery: Authenticated users can update"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'gallery')
  WITH CHECK (bucket_id = 'gallery');

CREATE POLICY "Gallery: Authenticated users can delete"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'gallery');

CREATE POLICY "Gallery: Public can view"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'gallery');

-- =====================================================
-- BLOG-IMAGES BUCKET POLICIES (hyphen version)
-- =====================================================

CREATE POLICY "Blog-images: Authenticated users can upload"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'blog-images');

CREATE POLICY "Blog-images: Authenticated users can update"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'blog-images')
  WITH CHECK (bucket_id = 'blog-images');

CREATE POLICY "Blog-images: Authenticated users can delete"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'blog-images');

CREATE POLICY "Blog-images: Public can view"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'blog-images');

-- =====================================================
-- BLOG_IMAGES BUCKET POLICIES (underscore version)
-- =====================================================

CREATE POLICY "Blog_images: Authenticated users can upload"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'blog_images');

CREATE POLICY "Blog_images: Authenticated users can update"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'blog_images')
  WITH CHECK (bucket_id = 'blog_images');

CREATE POLICY "Blog_images: Authenticated users can delete"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'blog_images');

CREATE POLICY "Blog_images: Public can view"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'blog_images');

-- =====================================================
-- CONTACT_PHOTOS BUCKET POLICIES
-- =====================================================

CREATE POLICY "Contact_photos: Authenticated users can upload"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'contact_photos');

CREATE POLICY "Contact_photos: Authenticated users can update"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'contact_photos')
  WITH CHECK (bucket_id = 'contact_photos');

CREATE POLICY "Contact_photos: Authenticated users can delete"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'contact_photos');

CREATE POLICY "Contact_photos: Public can view"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'contact_photos');

-- =====================================================
-- COMPANY_IMAGES BUCKET POLICIES
-- =====================================================

CREATE POLICY "Company_images: Authenticated users can upload"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'company_images');

CREATE POLICY "Company_images: Authenticated users can update"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'company_images')
  WITH CHECK (bucket_id = 'company_images');

CREATE POLICY "Company_images: Authenticated users can delete"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'company_images');

CREATE POLICY "Company_images: Public can view"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'company_images');