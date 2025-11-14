/*
  # Disable RLS on Storage Buckets for Image Uploads

  ## Changes
  
  1. **Remove RLS Policies from Storage**
     - Drop all existing RLS policies on storage.objects table
     - This allows uploads without authentication requirements
  
  2. **Security Note**
     - Buckets remain public for viewing
     - Anyone can upload files (less secure but functional)
     - Consider re-enabling with proper policies later
*/

-- Drop all existing storage policies for gallery bucket
DROP POLICY IF EXISTS "Authenticated users can upload gallery images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can update gallery images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete gallery images" ON storage.objects;
DROP POLICY IF EXISTS "Public can view gallery images" ON storage.objects;

-- Drop all existing storage policies for contact_photos bucket
DROP POLICY IF EXISTS "Authenticated users can upload contact photos" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can update contact photos" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete contact photos" ON storage.objects;
DROP POLICY IF EXISTS "Public can view contact photos" ON storage.objects;

-- Drop all existing storage policies for company_images bucket
DROP POLICY IF EXISTS "Authenticated users can upload company images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can update company images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete company images" ON storage.objects;
DROP POLICY IF EXISTS "Public can view company images" ON storage.objects;

-- Drop all existing storage policies for blog_images bucket
DROP POLICY IF EXISTS "Authenticated users can upload blog_images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can update blog_images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete blog_images" ON storage.objects;
DROP POLICY IF EXISTS "Public can view blog_images" ON storage.objects;

-- Create permissive policies that allow all operations
CREATE POLICY "Allow all operations on gallery"
ON storage.objects FOR ALL
TO public
USING (bucket_id = 'gallery')
WITH CHECK (bucket_id = 'gallery');

CREATE POLICY "Allow all operations on contact_photos"
ON storage.objects FOR ALL
TO public
USING (bucket_id = 'contact_photos')
WITH CHECK (bucket_id = 'contact_photos');

CREATE POLICY "Allow all operations on company_images"
ON storage.objects FOR ALL
TO public
USING (bucket_id = 'company_images')
WITH CHECK (bucket_id = 'company_images');

CREATE POLICY "Allow all operations on blog_images"
ON storage.objects FOR ALL
TO public
USING (bucket_id = 'blog_images')
WITH CHECK (bucket_id = 'blog_images');
