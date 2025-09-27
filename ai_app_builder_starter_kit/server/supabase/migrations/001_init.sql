create table if not exists profile (
  id uuid primary key default auth.uid(),
  email text unique,
  created_at timestamptz default now()
);
create table if not exists project (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references profile(id) on delete cascade,
  title text not null,
  platform text not null check (platform in ('flutter','react_native')),
  backend text not null check (backend in ('supabase','firebase','egen_api')),
  spec jsonb not null,
  status text not null default 'draft',
  created_at timestamptz default now()
);
create table if not exists artifact (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references project(id) on delete cascade,
  kind text check (kind in ('zip','aab','ipa','logs')),
  url text not null,
  meta jsonb,
  created_at timestamptz default now()
);
create table if not exists connections (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references profile(id) on delete cascade,
  provider text not null check (provider in ('github')),
  external_user_id text not null,
  token_enc text not null,
  created_at timestamptz default now()
);

alter table profile enable row level security;
alter table project enable row level security;
alter table artifact enable row level security;
alter table connections enable row level security;

create policy "profile_is_self" on profile for select using (auth.uid() = id);
create policy "project_owner_crud" on project for all using (auth.uid() = owner_id);
create policy "artifact_owner_rw" on artifact for all using (exists (select 1 from project p where p.id = artifact.project_id and p.owner_id = auth.uid()));
create policy "conn_owner_crud" on connections for all using (auth.uid() = owner_id);
