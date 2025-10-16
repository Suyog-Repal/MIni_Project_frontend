/*
  # Dual-Factor Authentication System Database Schema

  1. New Tables
    - `users` - Hardware users with biometric data
      - `id` (integer, primary key)
      - `name` (text)
      - `fingerprint_data` (text, nullable)
      - `created_at` (timestamp)
      - `status` (enum: active/inactive)
    
    - `user_profiles` - Web application user profiles
      - `user_id` (integer, foreign key)
      - `name` (text)
      - `email` (text, unique)
      - `mobile` (text, nullable)
      - `password_hash` (text)
      - `role` (enum: admin/user)
      - `created_at` (timestamp)
    
    - `access_logs` - Authentication attempt logs
      - `id` (integer, primary key)
      - `user_id` (integer, foreign key)
      - `timestamp` (timestamp)
      - `status` (enum: success/failed)
      - `method` (enum: fingerprint/keypad/both)
      - `location` (text, nullable)

  2. Security
    - Enable RLS on all tables
    - Add policies for authenticated users
    - Add admin-only policies for user management

  3. Sample Data
    - Insert demo admin user
    - Insert sample users and access logs
*/

-- Create users table for hardware integration
CREATE TABLE IF NOT EXISTS users (
  id integer PRIMARY KEY,
  name text NOT NULL,
  fingerprint_data text,
  created_at timestamptz DEFAULT now(),
  status text DEFAULT 'active' CHECK (status IN ('active', 'inactive'))
);

-- Create user_profiles table for web application
CREATE TABLE IF NOT EXISTS user_profiles (
  user_id integer PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  name text NOT NULL,
  email text UNIQUE NOT NULL,
  mobile text,
  password_hash text NOT NULL,
  role text DEFAULT 'user' CHECK (role IN ('admin', 'user')),
  created_at timestamptz DEFAULT now()
);

-- Create access_logs table for authentication tracking
CREATE TABLE IF NOT EXISTS access_logs (
  id serial PRIMARY KEY,
  user_id integer NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  timestamp timestamptz DEFAULT now(),
  status text NOT NULL CHECK (status IN ('success', 'failed')),
  method text NOT NULL CHECK (method IN ('fingerprint', 'keypad', 'both')),
  location text
);

-- Enable Row Level Security
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE access_logs ENABLE ROW LEVEL SECURITY;

-- Create policies for users table
CREATE POLICY "Users are viewable by authenticated users"
  ON users
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Admin can manage users"
  ON users
  FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM user_profiles 
      WHERE user_profiles.user_id = auth.uid()::int 
      AND user_profiles.role = 'admin'
    )
  );

-- Create policies for user_profiles table
CREATE POLICY "User profiles are viewable by authenticated users"
  ON user_profiles
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Users can update own profile"
  ON user_profiles
  FOR UPDATE
  TO authenticated
  USING (user_id = auth.uid()::int);

CREATE POLICY "Admin can manage all profiles"
  ON user_profiles
  FOR ALL
  TO authenticated
  USING (
    user_id = auth.uid()::int OR
    EXISTS (
      SELECT 1 FROM user_profiles up 
      WHERE up.user_id = auth.uid()::int 
      AND up.role = 'admin'
    )
  );

CREATE POLICY "Anyone can insert user profiles"
  ON user_profiles
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- Create policies for access_logs table
CREATE POLICY "Access logs are viewable by authenticated users"
  ON access_logs
  FOR SELECT
  TO authenticated
  USING (
    user_id = auth.uid()::int OR
    EXISTS (
      SELECT 1 FROM user_profiles 
      WHERE user_profiles.user_id = auth.uid()::int 
      AND user_profiles.role = 'admin'
    )
  );

CREATE POLICY "Anyone can insert access logs"
  ON access_logs
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- Insert sample data
DO $$ 
BEGIN
  -- Insert demo admin user
  INSERT INTO users (id, name, status) VALUES (1, 'Admin User', 'active')
  ON CONFLICT (id) DO NOTHING;
  
  INSERT INTO user_profiles (user_id, name, email, password_hash, role)
  VALUES (1, 'Admin User', 'admin@dualauth.com', 'admin123', 'admin')
  ON CONFLICT (user_id) DO NOTHING;

  -- Insert sample users
  INSERT INTO users (id, name, status) VALUES 
    (101, 'John Smith', 'active'),
    (102, 'Sarah Johnson', 'active'),
    (103, 'Mike Wilson', 'inactive')
  ON CONFLICT (id) DO NOTHING;

  INSERT INTO user_profiles (user_id, name, email, password_hash, role)
  VALUES 
    (101, 'John Smith', 'john@example.com', 'password123', 'user'),
    (102, 'Sarah Johnson', 'sarah@example.com', 'password123', 'user'),
    (103, 'Mike Wilson', 'mike@example.com', 'password123', 'user')
  ON CONFLICT (user_id) DO NOTHING;

  -- Insert sample access logs
  INSERT INTO access_logs (user_id, status, method, location) VALUES
    (101, 'success', 'both', 'Main Entrance'),
    (102, 'success', 'fingerprint', 'Lab A'),
    (101, 'failed', 'keypad', 'Main Entrance'),
    (102, 'success', 'both', 'Office 205'),
    (103, 'failed', 'fingerprint', 'Server Room');
END $$;

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_users_status ON users(status);
CREATE INDEX IF NOT EXISTS idx_user_profiles_email ON user_profiles(email);
CREATE INDEX IF NOT EXISTS idx_user_profiles_role ON user_profiles(role);
CREATE INDEX IF NOT EXISTS idx_access_logs_user_id ON access_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_access_logs_timestamp ON access_logs(timestamp DESC);
CREATE INDEX IF NOT EXISTS idx_access_logs_status ON access_logs(status);