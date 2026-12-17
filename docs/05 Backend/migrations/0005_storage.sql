-- =====================================================================
-- 0005_storage.sql  Supabase Storage buckets and access rules
-- Run after 0004_rls.sql. Supabase already enables RLS on storage.objects.
-- Path convention: the FIRST folder of every file name decides who owns it.
--   avatars/<user_id>/...            experience-photos/<host_id>/...
--   review-photos/<user_id>/...      chat-attachments/<conversation_id>/...
--   host-kyc/<user_id>/...           agreements/<host_id>/...
--   statements/<host_id>/...         invoices/<user_id>/...
--   exports/<user_id>/...            content-assets/...  (admin only, public read)
-- The service role (Edge Functions) bypasses all of this.
-- =====================================================================

-- Buckets: public ones are readable by URL without signing in. Private ones need a signed URL or a signed-in read.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('avatars',            'avatars',            true,   2097152, array['image/jpeg','image/png','image/webp']),
  ('experience-photos',  'experience-photos',  true,   8388608, array['image/jpeg','image/png','image/webp']),
  ('review-photos',      'review-photos',      true,   5242880, array['image/jpeg','image/png','image/webp']),
  ('content-assets',     'content-assets',     true,  10485760, array['image/jpeg','image/png','image/webp','image/svg+xml','audio/mpeg','audio/mp4']),
  ('chat-attachments',   'chat-attachments',   false,  5242880, array['image/jpeg','image/png','image/webp','application/pdf']),
  ('host-kyc',           'host-kyc',           false, 10485760, array['image/jpeg','image/png','application/pdf']),
  ('agreements',         'agreements',         false, 10485760, array['application/pdf']),
  ('statements',         'statements',         false, 10485760, array['application/pdf','text/csv']),
  ('invoices',           'invoices',           false,  5242880, array['application/pdf']),
  ('exports',            'exports',            false, 52428800, array['application/zip','application/json'])
on conflict (id) do update set public = excluded.public, file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Safe uuid parse: returns null for a folder that is not a uuid, so the policy simply says no.
create or replace function private.try_uuid(t text)
returns uuid language plpgsql immutable set search_path = '' as $$
begin return t::uuid; exception when others then return null; end $$;

-- Is the first folder of this file name the caller's own user id?
create or replace function private.folder_is_me(name text)
returns boolean language sql stable security definer set search_path = '' as $$
  select (storage.foldername(name))[1] = auth.uid()::text
$$;

-- Is the first folder of this file name the caller's own host id?
create or replace function private.folder_is_my_host(name text)
returns boolean language sql stable security definer set search_path = '' as $$
  select private.my_host_id() is not null and (storage.foldername(name))[1] = private.my_host_id()::text
$$;

-- Is the first folder a conversation the caller can see?
create or replace function private.folder_is_my_conversation(name text)
returns boolean language sql stable security definer set search_path = '' as $$
  select private.try_uuid((storage.foldername(name))[1]) is not null
     and private.can_see_conversation(private.try_uuid((storage.foldername(name))[1]))
$$;

-- ---- public buckets: anyone reads (the bucket is public), owners write their own folder -------------
create policy st_avatars_read on storage.objects for select to anon, authenticated using (bucket_id = 'avatars');
create policy st_avatars_write on storage.objects for insert to authenticated
  with check (bucket_id = 'avatars' and private.folder_is_me(name));
create policy st_avatars_update on storage.objects for update to authenticated
  using (bucket_id = 'avatars' and private.folder_is_me(name))
  with check (bucket_id = 'avatars' and private.folder_is_me(name));
create policy st_avatars_delete on storage.objects for delete to authenticated
  using (bucket_id = 'avatars' and private.folder_is_me(name));

create policy st_review_photos_read on storage.objects for select to anon, authenticated using (bucket_id = 'review-photos');
create policy st_review_photos_write on storage.objects for insert to authenticated
  with check (bucket_id = 'review-photos' and private.folder_is_me(name));
create policy st_review_photos_delete on storage.objects for delete to authenticated
  using (bucket_id = 'review-photos' and private.folder_is_me(name));

-- Listing photos: the host uploads into their own folder; admin can manage all.
create policy st_experience_photos_read on storage.objects for select to anon, authenticated using (bucket_id = 'experience-photos');
create policy st_experience_photos_write on storage.objects for insert to authenticated
  with check (bucket_id = 'experience-photos' and (private.folder_is_my_host(name) or private.is_admin()));
create policy st_experience_photos_update on storage.objects for update to authenticated
  using (bucket_id = 'experience-photos' and (private.folder_is_my_host(name) or private.is_admin()))
  with check (bucket_id = 'experience-photos' and (private.folder_is_my_host(name) or private.is_admin()));
create policy st_experience_photos_delete on storage.objects for delete to authenticated
  using (bucket_id = 'experience-photos' and (private.folder_is_my_host(name) or private.is_admin()));

-- Quiz, story, phrase and badge art: admin writes, everyone reads.
create policy st_content_assets_read on storage.objects for select to anon, authenticated using (bucket_id = 'content-assets');
create policy st_content_assets_admin on storage.objects for all to authenticated
  using (bucket_id = 'content-assets' and private.is_admin())
  with check (bucket_id = 'content-assets' and private.is_admin());

-- ---- private buckets ----------------------------------------------------------------------------
-- Chat attachments: both sides of a conversation (and support for ticket chats) can read and add. No edits or deletes.
create policy st_chat_read on storage.objects for select to authenticated
  using (bucket_id = 'chat-attachments' and private.folder_is_my_conversation(name));
create policy st_chat_write on storage.objects for insert to authenticated
  with check (bucket_id = 'chat-attachments' and private.folder_is_my_conversation(name));

-- Host KYC documents: the applicant uploads and can read their own. Support and admin read (not finance). Nobody edits or deletes from the app,
-- so a document cannot be swapped after review (a new upload is a new file name).
create policy st_kyc_read on storage.objects for select to authenticated
  using (bucket_id = 'host-kyc' and (private.folder_is_me(name) or private.is_support()));
create policy st_kyc_write on storage.objects for insert to authenticated
  with check (bucket_id = 'host-kyc' and private.folder_is_me(name));

-- Signed agreement PDFs: the host reads their own, finance reads all. Written by the server only.
create policy st_agreements_read on storage.objects for select to authenticated
  using (bucket_id = 'agreements' and (private.folder_is_my_host(name) or private.is_finance()));

-- Settlement statements: same rule as agreements.
create policy st_statements_read on storage.objects for select to authenticated
  using (bucket_id = 'statements' and (private.folder_is_my_host(name) or private.is_finance()));

-- Guest GST invoices: the booking owner reads their own, support and admin read all. Written by the server only.
create policy st_invoices_read on storage.objects for select to authenticated
  using (bucket_id = 'invoices' and (private.folder_is_me(name) or private.is_support()));

-- Data exports: only the person who asked. Written by the server only.
create policy st_exports_read on storage.objects for select to authenticated
  using (bucket_id = 'exports' and private.folder_is_me(name));
