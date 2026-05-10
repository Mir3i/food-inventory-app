// lib/supabase/server.ts

import { createServerComponentClient } from '@supabase/auth-helpers-nextjs';
import { cookies } from 'next/headers';
import { Database } from '@/lib/types/database.types';

export const createServerClient = () => {
  return createServerComponentClient<Database>({ cookies });
};