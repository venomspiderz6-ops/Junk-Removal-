/*
  # Create Services Table

  1. New Tables
    - `services`
      - `id` (uuid, primary key)
      - `title` (text) - Service name
      - `description` (text) - Service description
      - `features` (jsonb) - Array of feature strings
      - `icon_name` (text) - Name of the Lucide icon to use
      - `display_order` (integer) - Order to display services
      - `created_at` (timestamptz)
      - `updated_at` (timestamptz)

  2. Security
    - Enable RLS on `services` table
    - Add policy for public read access
    - Add policy for authenticated admin updates

  3. Initial Data
    - Insert the 4 default services
*/

CREATE TABLE IF NOT EXISTS services (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text NOT NULL,
  features jsonb DEFAULT '[]'::jsonb,
  icon_name text NOT NULL DEFAULT 'Package',
  display_order integer DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

ALTER TABLE services ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can view services"
  ON services
  FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY "Authenticated users can insert services"
  ON services
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Authenticated users can update services"
  ON services
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Authenticated users can delete services"
  ON services
  FOR DELETE
  TO authenticated
  USING (true);

-- Insert default services
INSERT INTO services (title, description, features, icon_name, display_order)
VALUES 
  (
    'Junk Removal',
    'Professional removal of unwanted items from your home or business. From single items to full cleanouts, we handle it all efficiently and responsibly.',
    '["Residential & Commercial", "Same-Day Service Available", "Full Property Cleanouts", "Estate Cleanouts"]'::jsonb,
    'Trash2',
    1
  ),
  (
    'Garage Storage Installation',
    'Custom garage storage solutions designed to maximize your space. We install professional-grade storage systems that transform cluttered garages into organized workshops.',
    '["Custom Design", "Professional Installation", "Heavy-Duty Materials", "Lifetime Warranty Options"]'::jsonb,
    'Package',
    2
  ),
  (
    'Organization Services',
    'Complete organization solutions for garages, basements, and storage areas. We help you create functional spaces that work for your lifestyle.',
    '["Space Planning", "Decluttering Assistance", "Storage Solutions", "Ongoing Support"]'::jsonb,
    'Home',
    3
  ),
  (
    'Eco-Friendly Disposal',
    'We prioritize environmentally responsible disposal methods. Items are donated, recycled, or properly disposed of according to local regulations.',
    '["Donation Coordination", "Recycling Services", "Proper Disposal", "Environmental Compliance"]'::jsonb,
    'Recycle',
    4
  )
ON CONFLICT DO NOTHING;