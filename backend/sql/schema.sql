create extension if not exists "pgcrypto";

create table if not exists competitions (
  id text primary key,
  name text not null,
  category text not null,
  created_at timestamptz not null default now()
);

create table if not exists teams (
  id text primary key,
  name text not null,
  badge text,
  country text,
  league text,
  category text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists matches (
  id text primary key,
  competition_id text references competitions(id),
  home_team_id text references teams(id),
  away_team_id text references teams(id),
  home_team text not null,
  away_team text not null,
  home_score text,
  away_score text,
  minute text,
  status text not null,
  match_date timestamptz not null,
  raw_payload jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists standings (
  id uuid primary key default gen_random_uuid(),
  league_id text not null,
  season text not null,
  team_id text not null,
  position integer not null,
  team_name text not null,
  team_logo text,
  played integer not null,
  won integer not null,
  drawn integer not null,
  lost integer not null,
  goals_for integer not null,
  goals_against integer not null,
  points integer not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (league_id, season, team_id)
);

create table if not exists stream_sources (
  id uuid primary key default gen_random_uuid(),
  match_id text not null,
  label text not null,
  url text not null,
  type text not null,
  quality text not null,
  referer text,
  user_agent text,
  is_available boolean not null default true,
  priority integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists stream_source_headers (
  id uuid primary key default gen_random_uuid(),
  stream_source_id uuid not null references stream_sources(id) on delete cascade,
  header_key text not null,
  header_value text not null,
  created_at timestamptz not null default now()
);

create table if not exists sync_runs (
  id uuid primary key default gen_random_uuid(),
  sync_type text not null,
  league_id text,
  season text,
  status text not null,
  record_count integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists highlights (
  id text primary key,
  title text not null,
  league text not null,
  youtube_id text not null,
  thumbnail text,
  duration text,
  views text,
  published_at timestamptz not null,
  created_at timestamptz not null default now()
);
