import { createClient } from 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/+esm';

// Paste your Supabase Project URL and publishable key below.
// Do NOT use the service_role or secret key in browser code.
const SUPABASE_URL = 'https://accjtwhetbuwaxseygcd.supabase.co';
const SUPABASE_PUBLISHABLE_KEY = 'sb_publishable_2vlGLFfT54fphevmw_jrWQ_gwP1g5WG';

export const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY);

export function requireConfiguredSupabase() {
  if (SUPABASE_URL.includes('PASTE_') || SUPABASE_PUBLISHABLE_KEY.includes('PASTE_')) {
    throw new Error('Add your Supabase Project URL and publishable key in supabase-client.js first.');
  }
}
