/* Paste your Supabase values between the quotes, then upload the folder again.
   Supabase > Project Settings > API Keys:
     Project URL      ->  SUPABASE_URL      (https://<project id>.supabase.co)
     Publishable key  ->  SUPABASE_ANON_KEY (starts with sb_publishable_)
   The publishable key is meant to be public. Your data stays private because of the rules in supabase.sql.
   Never paste a "secret" or "service_role" key here. */
window.BUBBLIST_CONFIG = {
  SUPABASE_URL: 'https://ddsltlhtmcovhxldglnm.supabase.co',
  SUPABASE_ANON_KEY: 'sb_publishable_cGVP5xrVOvX6NnvH8s-k3A_8WzbaBNv',
  VAPID_PUBLIC_KEY: '',   // for background alerts (see PUSH_SETUP.md). Leave empty to skip. This one is public too.
  GOOGLE_LOGIN: false     // set true only after you turn Google on in Supabase > Authentication > Providers
};
