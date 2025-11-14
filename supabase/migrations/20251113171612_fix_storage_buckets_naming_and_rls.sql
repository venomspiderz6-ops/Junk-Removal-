/*
  # Fix Storage Buckets and RLS Policies

  1. Changes
    - Drop duplicate and inconsistent RLS policies
    - Recreate clean RLS policies for the correct bucket name (blog-images)
    - Ensure authenticated users can upload/update/delete
    - Ensure public users can view
  
  2. Security
    - Authenticated users can INSERT, UPDATE, DELETE on blog-images bucket
    - Public users can SELECT (read) from blog-images bucket
*/

-- Drop all existing policies for blog-images bucket to start fresh
DROP POLICY IF EXISTS "Authenticated users can upload" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can upload blog images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can update" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can update blog images" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete blog images" ON storage.objects;
DROP POLICY IF EXISTS "Public Access" ON storage.objects;
DROP POLICY IF EXISTS "Public can view blog images" ON storage.objects;

-- Create clean policies for blog-images bucket (with hyphen, as it exists)
CREATE POLICY "Authenticated can insert blog-images"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'blog-images');

CREATE POLICY "Authenticated can update blog-images"
  ON storage.objects FOR UPDATE
  TO authenticated
  USING (bucket_id = 'blog-images')
  WITH CHECK (bucket_id = 'blog-images');

CREATE POLICY "Authenticated can delete blog-images"
  ON storage.objects FOR DELETE
  TO authenticated
  USING (bucket_id = 'blog-images');

CREATE POLICY "Public can select blog-images"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'blog-images');