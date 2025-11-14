/*
  # Allow Public Image Uploads
  
  ## Summary
  This migration updates storage policies to allow public (anonymous) users to upload images.
  Previously, only authenticated users could upload images, which caused RLS policy violations.
  
  ## Changes Made
  
  1. **Policy Updates**
     - Drops all existing INSERT policies that required authentication
     - Creates new INSERT policies that allow public (anon) role to upload
     - Keeps UPDATE/DELETE restricted to authenticated users
     - Keeps SELECT open to public for viewing
  
  ## Security Notes
  - Public users (anon role) can now upload images to all buckets
  - Only authenticated users can update or delete images
  - Everyone can view images (public access)
  - File size limits (5MB) and MIME type restrictions remain enforced at bucket level
*/

-- =====================================================
-- DROP EXISTING INSERT POLICIES
-- =====================================================

DROP POLICY IF EXISTS "Gallery: Authenticated users can upload" ON storage.objects;
DROP POLICY IF EXISTS "Blog-images: Authenticated users can upload" ON storage.objects;
DROP POLICY IF EXISTS "Blog_images: Authenticated users can upload" ON storage.objects;
DROP POLICY IF EXISTS "Contact_photos: Authenticated users can upload" ON storage.objects;
DROP POLICY IF EXISTS "Company_images: Authenticated users can upload" ON storage.objects;

-- =====================================================
-- CREATE NEW PUBLIC INSERT POLICIES
-- =====================================================

CREATE POLICY "Gallery: Public can upload"
  ON storage.objects FOR INSERT
  TO public
  WITH CHECK (bucket_id = 'gallery');

CREATE POLICY "Blog-images: Public can upload"
  ON storage.objects FOR INSERT
  TO public
  WITH CHECK (bucket_id = 'blog-images');

CREATE POLICY "Blog_images: Public can upload"
  ON storage.objects FOR INSERT
  TO public
  WITH CHECK (bucket_id = 'blog_images');

CREATE POLICY "Contact_photos: Public can upload"
  ON storage.objects FOR INSERT
  TO public
  WITH CHECK (bucket_id = 'contact_photos');

CREATE POLICY "Company_images: Public can upload"
  ON storage.objects FOR INSERT
  TO public
  WITH CHECK (bucket_id = 'company_images');