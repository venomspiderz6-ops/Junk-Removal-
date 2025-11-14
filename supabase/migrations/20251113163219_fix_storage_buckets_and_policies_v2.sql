/*
  # Fix Storage Buckets and Add RLS Policies for Image Uploads

  ## Changes
  
  1. **Create Missing Storage Buckets**
     - Creates `gallery` bucket for gallery items (public, 5MB limit, image types only)
     - Creates `contact_photos` bucket for contact form photos (public, 5MB limit, image types only)
     - Creates `company_images` bucket for company/about section images (public, 5MB limit, image types only)
     - Creates `blog_images` bucket (with underscore to match frontend code)
  
  2. **Add RLS Policies for Each Bucket**
     For all buckets (blog_images, gallery, contact_photos, company_images):
     - Allow authenticated users to INSERT (upload) files
     - Allow authenticated users to UPDATE files
     - Allow authenticated users to DELETE files
     - Allow public users to SELECT (view) files
  
  3. **Security**
     - All buckets are set to public for easy viewing
     - Upload/modify/delete operations require authentication
     - 5MB file size limit enforced at bucket level
     - Only image MIME types allowed (jpeg, png, webp, gif)
  
  ## Important Notes
  - Policies use authenticated role for write operations
  - Public role allows read-only access for viewing images
  - File size limits are set at 5MB to match frontend validation
*/

-- Create gallery bucket if it doesn't exist
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'gallery',
  'gallery',
  true,
  5242880,
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif']
)
ON CONFLICT (id) DO NOTHING;

-- Create contact_photos bucket if it doesn't exist
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'contact_photos',
  'contact_photos',
  true,
  5242880,
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif']
)
ON CONFLICT (id) DO NOTHING;

-- Create company_images bucket if it doesn't exist
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'company_images',
  'company_images',
  true,
  5242880,
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif']
)
ON CONFLICT (id) DO NOTHING;

-- Create blog_images bucket with underscore (to match frontend code)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'blog_images',
  'blog_images',
  true,
  5242880,
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif']
)
ON CONFLICT (id) DO NOTHING;

-- =====================================================
-- STORAGE POLICIES FOR GALLERY BUCKET
-- =====================================================

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can upload gallery images'
  ) THEN
    CREATE POLICY "Authenticated users can upload gallery images"
    ON storage.objects FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'gallery');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can update gallery images'
  ) THEN
    CREATE POLICY "Authenticated users can update gallery images"
    ON storage.objects FOR UPDATE
    TO authenticated
    USING (bucket_id = 'gallery')
    WITH CHECK (bucket_id = 'gallery');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can delete gallery images'
  ) THEN
    CREATE POLICY "Authenticated users can delete gallery images"
    ON storage.objects FOR DELETE
    TO authenticated
    USING (bucket_id = 'gallery');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Public can view gallery images'
  ) THEN
    CREATE POLICY "Public can view gallery images"
    ON storage.objects FOR SELECT
    TO public
    USING (bucket_id = 'gallery');
  END IF;
END $$;

-- =====================================================
-- STORAGE POLICIES FOR CONTACT_PHOTOS BUCKET
-- =====================================================

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can upload contact photos'
  ) THEN
    CREATE POLICY "Authenticated users can upload contact photos"
    ON storage.objects FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'contact_photos');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can update contact photos'
  ) THEN
    CREATE POLICY "Authenticated users can update contact photos"
    ON storage.objects FOR UPDATE
    TO authenticated
    USING (bucket_id = 'contact_photos')
    WITH CHECK (bucket_id = 'contact_photos');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can delete contact photos'
  ) THEN
    CREATE POLICY "Authenticated users can delete contact photos"
    ON storage.objects FOR DELETE
    TO authenticated
    USING (bucket_id = 'contact_photos');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Public can view contact photos'
  ) THEN
    CREATE POLICY "Public can view contact photos"
    ON storage.objects FOR SELECT
    TO public
    USING (bucket_id = 'contact_photos');
  END IF;
END $$;

-- =====================================================
-- STORAGE POLICIES FOR COMPANY_IMAGES BUCKET
-- =====================================================

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can upload company images'
  ) THEN
    CREATE POLICY "Authenticated users can upload company images"
    ON storage.objects FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'company_images');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can update company images'
  ) THEN
    CREATE POLICY "Authenticated users can update company images"
    ON storage.objects FOR UPDATE
    TO authenticated
    USING (bucket_id = 'company_images')
    WITH CHECK (bucket_id = 'company_images');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can delete company images'
  ) THEN
    CREATE POLICY "Authenticated users can delete company images"
    ON storage.objects FOR DELETE
    TO authenticated
    USING (bucket_id = 'company_images');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Public can view company images'
  ) THEN
    CREATE POLICY "Public can view company images"
    ON storage.objects FOR SELECT
    TO public
    USING (bucket_id = 'company_images');
  END IF;
END $$;

-- =====================================================
-- STORAGE POLICIES FOR BLOG_IMAGES BUCKET (new underscore version)
-- =====================================================

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can upload blog_images'
  ) THEN
    CREATE POLICY "Authenticated users can upload blog_images"
    ON storage.objects FOR INSERT
    TO authenticated
    WITH CHECK (bucket_id = 'blog_images');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can update blog_images'
  ) THEN
    CREATE POLICY "Authenticated users can update blog_images"
    ON storage.objects FOR UPDATE
    TO authenticated
    USING (bucket_id = 'blog_images')
    WITH CHECK (bucket_id = 'blog_images');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Authenticated users can delete blog_images'
  ) THEN
    CREATE POLICY "Authenticated users can delete blog_images"
    ON storage.objects FOR DELETE
    TO authenticated
    USING (bucket_id = 'blog_images');
  END IF;
END $$;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE schemaname = 'storage' 
    AND tablename = 'objects' 
    AND policyname = 'Public can view blog_images'
  ) THEN
    CREATE POLICY "Public can view blog_images"
    ON storage.objects FOR SELECT
    TO public
    USING (bucket_id = 'blog_images');
  END IF;
END $$;
