/*
  # Fix Storage Buckets RLS to Enable API Access

  1. Problem
    - storage.buckets has RLS enabled but no policies
    - This blocks the Storage API from reading bucket metadata
    - Causes "Bucket not found" errors even though bucket exists in DB
  
  2. Solution
    - Add policy to allow public read access to bucket metadata
    - This allows Storage API to serve files from public buckets
  
  3. Security
    - Only SELECT is allowed publicly (read bucket metadata)
    - Bucket creation/modification still requires authentication
*/

-- Drop existing policy if it exists
DROP POLICY IF EXISTS "Allow public read access to buckets" ON storage.buckets;

-- Allow public to read bucket metadata (required for Storage API to work)
CREATE POLICY "Allow public read access to buckets"
  ON storage.buckets FOR SELECT
  TO public
  USING (true);
