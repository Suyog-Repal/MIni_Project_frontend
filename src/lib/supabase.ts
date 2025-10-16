import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseKey) {
  throw new Error('Missing Supabase environment variables');
}

export const supabase = createClient(supabaseUrl, supabaseKey);

export type Database = {
  public: {
    Tables: {
      users: {
        Row: {
          id: number;
          name: string;
          fingerprint_data: string | null;
          created_at: string;
          status: 'active' | 'inactive';
        };
        Insert: {
          id?: number;
          name: string;
          fingerprint_data?: string | null;
          created_at?: string;
          status?: 'active' | 'inactive';
        };
        Update: {
          id?: number;
          name?: string;
          fingerprint_data?: string | null;
          created_at?: string;
          status?: 'active' | 'inactive';
        };
      };
      user_profiles: {
        Row: {
          user_id: number;
          name: string;
          email: string;
          mobile: string | null;
          password_hash: string;
          role: 'admin' | 'user';
          created_at: string;
        };
        Insert: {
          user_id: number;
          name: string;
          email: string;
          mobile?: string | null;
          password_hash: string;
          role?: 'admin' | 'user';
          created_at?: string;
        };
        Update: {
          user_id?: number;
          name?: string;
          email?: string;
          mobile?: string | null;
          password_hash?: string;
          role?: 'admin' | 'user';
          created_at?: string;
        };
      };
      access_logs: {
        Row: {
          id: number;
          user_id: number;
          timestamp: string;
          status: 'success' | 'failed';
          method: 'fingerprint' | 'keypad' | 'both';
          location: string | null;
        };
        Insert: {
          id?: number;
          user_id: number;
          timestamp?: string;
          status: 'success' | 'failed';
          method: 'fingerprint' | 'keypad' | 'both';
          location?: string | null;
        };
        Update: {
          id?: number;
          user_id?: number;
          timestamp?: string;
          status?: 'success' | 'failed';
          method?: 'fingerprint' | 'keypad' | 'both';
          location?: string | null;
        };
      };
    };
  };
};