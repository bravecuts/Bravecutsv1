-- Brave Cuts: database awal untuk Supabase
-- Jalankan seluruh script ini satu kali di Supabase > SQL Editor > New query.

create table if not exists public.app_data (
  collection_name text not null,
  doc_id text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  constraint app_data_pkey primary key (collection_name, doc_id)
);

create index if not exists app_data_collection_idx
  on public.app_data (collection_name);

alter table public.app_data enable row level security;

-- Hapus policy bernama sama bila script dijalankan ulang.
drop policy if exists "Authenticated users can read Brave Cuts data" on public.app_data;
drop policy if exists "Authenticated users can insert Brave Cuts data" on public.app_data;
drop policy if exists "Authenticated users can update Brave Cuts data" on public.app_data;
drop policy if exists "Authenticated users can delete Brave Cuts data" on public.app_data;

create policy "Authenticated users can read Brave Cuts data"
  on public.app_data for select to authenticated
  using (auth.uid() is not null);

create policy "Authenticated users can insert Brave Cuts data"
  on public.app_data for insert to authenticated
  with check (auth.uid() is not null);

create policy "Authenticated users can update Brave Cuts data"
  on public.app_data for update to authenticated
  using (auth.uid() is not null)
  with check (auth.uid() is not null);

create policy "Authenticated users can delete Brave Cuts data"
  on public.app_data for delete to authenticated
  using (auth.uid() is not null);

-- Beri hak operasi kepada pengguna yang sudah login.
grant select, insert, update, delete on public.app_data to authenticated;

-- Aktifkan Realtime untuk sinkronisasi antar-HP.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'app_data'
  ) then
    alter publication supabase_realtime add table public.app_data;
  end if;
end $$;
