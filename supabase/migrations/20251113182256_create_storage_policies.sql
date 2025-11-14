/*
  # Create Storage Policies for Image Uploads
  
  ## Summary
  This migration creates Row Level Security policies for storage buckets to allow public image uploads.
  
  ## Changes Made
  
  1. **Storage Policies Created**
     - INSERT policies: Allow public (anon) users to upload images to all buckets
     - UPDATE policies: Allow authenticated users to update images
     - DELETE policies: Allow authenticated users to delete images
     - SELECT policies: Allow everyone to view images
  
  2. **Buckets Covered**
     - gallery
     - blog_images
     - contact_photos
     - company_images
  
  ## Security Notes
  - Public users can upload images (no authentication required)
  - Only authenticated users can update or delete images
  - Everyone can view images
  - File size and MIME type restrictions are enforced at bucket level
*/

-- =====================================================
-- GALLERY BUCKET POLICIES
-- =====================================================

CREATE POLICY "Gallery: Public can upload"
  ON storage.objects FOR INSERT
  TO public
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
-- BLOG_IMAGES BUCKET POLICIES
-- =====================================================

CREATE POLICY "Blog_images: Public can upload"
  ON storage.objects FOR INSERT
  TO public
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

CREATE POLICY "Contact_photos: Public can upload"
  ON storage.objects FOR INSERT
  TO public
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

CREATE POLICY "Company_images: Public can upload"
  ON storage.objects FOR INSERT
  TO public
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