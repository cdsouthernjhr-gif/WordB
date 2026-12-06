-- Word Battle v1.1 — core schema
-- All game state is written only by SECURITY DEFINER RPCs (see later migrations).
-- Clients get read access through RLS policies (see the RLS migration).

create extension if not exists pgcrypto with schema extensions;

-- ---------------------------------------------------------------------------
-- Shared trigger: maintain updated_at
-- ---------------------------------------------------------------------------
create or replace function public.wb_touch_updated_at()
returns trigger language plpgsql set search_path = public, pg_temp as $$
begin
  new.updated_at := now();
  return new;
end $$;

-- ---------------------------------------------------------------------------
-- 1. profiles
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text,
  display_name text not null default 'Player',
  avatar text not null default 'fox',
  preferred_language text not null default 'en',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint profiles_display_name_len check (char_length(btrim(display_name)) between 1 and 24),
  constraint profiles_username_fmt check (username is null or username ~ '^[a-z0-9_]{3,20}$'),
  constraint profiles_avatar_len check (char_length(avatar) between 1 and 32),
  constraint profiles_lang check (preferred_language in ('ms', 'en'))
);
create unique index profiles_username_key on public.profiles (lower(username)) where username is not null;
create trigger profiles_touch before update on public.profiles
  for each row execute function public.wb_touch_updated_at();

-- ---------------------------------------------------------------------------
-- 6. categories (multilingual; words carry their own language)
-- ---------------------------------------------------------------------------
create table public.categories (
  id uuid primary key default gen_random_uuid(),
  slug text,
  owner_id uuid references public.profiles(id) on delete cascade,
  is_default boolean not null default false,
  visibility text not null default 'private',
  name_en text not null,
  name_ms text not null,
  description_en text not null default '',
  description_ms text not null default '',
  aliases text[] not null default '{}',
  languages text[] not null default '{en,ms}',
  icon text not null default 'category',
  is_active boolean not null default true,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint categories_visibility check (visibility in ('public', 'private')),
  constraint categories_default_owner check (
    (is_default and owner_id is null and visibility = 'public')
    or (not is_default and owner_id is not null)),
  constraint categories_name_len check (
    char_length(btrim(name_en)) between 1 and 40 and char_length(btrim(name_ms)) between 1 and 40),
  constraint categories_desc_len check (
    char_length(description_en) <= 200 and char_length(description_ms) <= 200),
  constraint categories_languages check (
    languages <@ array['en', 'ms']::text[] and cardinality(languages) >= 1),
  constraint categories_slug_fmt check (slug is null or slug ~ '^[a-z0-9_]{2,40}$')
);
create unique index categories_default_slug_key on public.categories (slug) where is_default;
create index categories_owner_idx on public.categories (owner_id) where owner_id is not null;
create trigger categories_touch before update on public.categories
  for each row execute function public.wb_touch_updated_at();

-- ---------------------------------------------------------------------------
-- 7. category_words (curated vocabulary + aliases)
-- ---------------------------------------------------------------------------
create table public.category_words (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.categories(id) on delete cascade,
  language text not null,
  word text not null,
  normalized text not null,
  canonical text not null,
  is_alias boolean not null default false,
  dictionary_version integer not null default 1,
  created_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint category_words_lang check (language in ('ms', 'en')),
  constraint category_words_len check (char_length(word) between 1 and 60)
);
create unique index category_words_unique_key
  on public.category_words (category_id, language, normalized) where deleted_at is null;
create index category_words_lookup_idx on public.category_words (category_id, normalized);
create index category_words_letter_idx on public.category_words (category_id, language, left(normalized, 1));

-- ---------------------------------------------------------------------------
-- 2. game_rooms
-- ---------------------------------------------------------------------------
create table public.game_rooms (
  id uuid primary key default gen_random_uuid(),
  code text not null,
  host_id uuid not null references public.profiles(id),
  status text not null default 'lobby',
  max_players integer not null default 10,
  language text not null default 'mixed',
  category_ids uuid[] not null default '{}',
  total_rounds integer not null default 5,
  round_duration_seconds integer not null default 30,
  current_game_id uuid,
  last_activity_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '6 hours',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint game_rooms_status check (status in ('lobby', 'playing', 'expired')),
  constraint game_rooms_code_fmt check (code ~ '^[A-Z2-9]{6}$'),
  constraint game_rooms_max_players check (max_players between 2 and 10),
  constraint game_rooms_language check (language in ('ms', 'en', 'mixed')),
  constraint game_rooms_rounds check (total_rounds between 1 and 20),
  constraint game_rooms_duration check (round_duration_seconds between 10 and 120),
  constraint game_rooms_categories check (cardinality(category_ids) between 1 and 30)
);
-- A code is unique among live rooms; expired rooms release their code.
create unique index game_rooms_live_code_key on public.game_rooms (code) where status <> 'expired';
create index game_rooms_activity_idx on public.game_rooms (status, last_activity_at);
create trigger game_rooms_touch before update on public.game_rooms
  for each row execute function public.wb_touch_updated_at();

-- ---------------------------------------------------------------------------
-- 3. room_players
-- ---------------------------------------------------------------------------
create table public.room_players (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  display_name text not null,
  avatar text not null default 'fox',
  status text not null default 'active',
  is_ready boolean not null default false,
  joined_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  left_at timestamptz,
  constraint room_players_status check (status in ('active', 'left', 'kicked')),
  constraint room_players_name_len check (char_length(btrim(display_name)) between 1 and 24),
  constraint room_players_unique unique (room_id, user_id)
);
create index room_players_room_active_idx on public.room_players (room_id) where status = 'active';
create index room_players_user_idx on public.room_players (user_id);

-- ---------------------------------------------------------------------------
-- 4. games
-- ---------------------------------------------------------------------------
create table public.games (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  status text not null default 'in_progress',
  total_rounds integer not null,
  current_round_number integer not null default 0,
  language text not null,
  category_ids uuid[] not null,
  round_duration_seconds integer not null,
  started_by uuid not null references public.profiles(id),
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  winner_ids uuid[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint games_status check (status in ('in_progress', 'finished', 'abandoned')),
  constraint games_rounds check (total_rounds between 1 and 20 and current_round_number between 0 and total_rounds)
);
create unique index games_one_active_per_room on public.games (room_id) where status = 'in_progress';
create trigger games_touch before update on public.games
  for each row execute function public.wb_touch_updated_at();

alter table public.game_rooms
  add constraint game_rooms_current_game_fk foreign key (current_game_id)
  references public.games(id) on delete set null;

-- ---------------------------------------------------------------------------
-- 5. game_rounds
-- ---------------------------------------------------------------------------
create table public.game_rounds (
  id uuid primary key default gen_random_uuid(),
  game_id uuid not null references public.games(id) on delete cascade,
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  round_number integer not null,
  letter text not null,
  category_id uuid not null references public.categories(id),
  status text not null default 'active',
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  closed_at timestamptz,
  results_published_at timestamptz,
  dispute_deadline timestamptz,
  eligible_player_ids uuid[] not null,
  eligible_player_count integer not null,
  scoring_version integer not null default 0,
  created_at timestamptz not null default now(),
  constraint game_rounds_status check (status in ('active', 'closed')),
  constraint game_rounds_letter check (letter ~ '^[A-Z]$'),
  constraint game_rounds_times check (ends_at > starts_at),
  constraint game_rounds_eligible check (
    eligible_player_count = cardinality(eligible_player_ids) and eligible_player_count between 1 and 10),
  constraint game_rounds_unique unique (game_id, round_number)
);
create unique index game_rounds_one_active on public.game_rounds (game_id) where status = 'active';
create index game_rounds_active_deadline_idx on public.game_rounds (ends_at) where status = 'active';

-- ---------------------------------------------------------------------------
-- 8. round_answers
-- ---------------------------------------------------------------------------
create table public.round_answers (
  id uuid primary key default gen_random_uuid(),
  round_id uuid not null references public.game_rounds(id) on delete cascade,
  game_id uuid not null references public.games(id) on delete cascade,
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  raw_answer text not null default '',
  normalized text not null default '',
  canonical text not null default '',
  validation_status text not null,
  review_override boolean,
  is_valid boolean not null default false,
  group_size integer not null default 0,
  points integer not null default 0,
  client_request_id uuid,
  submitted_at timestamptz not null default clock_timestamp(),
  constraint round_answers_status check (validation_status in (
    'valid', 'invalid_letter', 'invalid_category', 'duplicate',
    'unknown_pending_review', 'empty', 'malformed')),
  constraint round_answers_raw_len check (char_length(raw_answer) <= 80),
  constraint round_answers_points check (points >= 0),
  constraint round_answers_unique unique (round_id, user_id)
);
create index round_answers_game_user_idx on public.round_answers (game_id, user_id);

-- ---------------------------------------------------------------------------
-- 9. answer_disputes
-- ---------------------------------------------------------------------------
create table public.answer_disputes (
  id uuid primary key default gen_random_uuid(),
  round_id uuid not null references public.game_rounds(id) on delete cascade,
  answer_id uuid not null references public.round_answers(id) on delete cascade,
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  raised_by uuid not null references public.profiles(id) on delete cascade,
  reason text not null,
  requested_outcome text not null,
  status text not null default 'open',
  resolved_by uuid references public.profiles(id),
  resolution_note text,
  created_at timestamptz not null default now(),
  resolved_at timestamptz,
  constraint answer_disputes_reason_len check (char_length(btrim(reason)) between 3 and 280),
  constraint answer_disputes_outcome check (requested_outcome in ('accept', 'reject')),
  constraint answer_disputes_status check (status in ('open', 'accepted', 'rejected', 'expired')),
  constraint answer_disputes_unique unique (answer_id, raised_by)
);
create index answer_disputes_round_open_idx on public.answer_disputes (round_id) where status = 'open';

-- ---------------------------------------------------------------------------
-- 10. round_scores
-- ---------------------------------------------------------------------------
create table public.round_scores (
  id uuid primary key default gen_random_uuid(),
  round_id uuid not null references public.game_rounds(id) on delete cascade,
  game_id uuid not null references public.games(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  points integer not null default 0,
  answer_status text not null,
  group_size integer not null default 0,
  is_unique boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint round_scores_points check (points between 0 and 10),
  constraint round_scores_unique unique (round_id, user_id)
);
create index round_scores_game_idx on public.round_scores (game_id, user_id);
create trigger round_scores_touch before update on public.round_scores
  for each row execute function public.wb_touch_updated_at();

-- ---------------------------------------------------------------------------
-- 11. player_statistics (derived; recomputed idempotently)
-- ---------------------------------------------------------------------------
create table public.player_statistics (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  mp_games integer not null default 0,
  mp_wins integer not null default 0,
  mp_total_points integer not null default 0,
  mp_rounds_played integer not null default 0,
  mp_unique_answers integer not null default 0,
  mp_duplicate_answers integer not null default 0,
  mp_highest_score integer not null default 0,
  sp_sessions integer not null default 0,
  sp_best_score integer not null default 0,
  sp_best_verified_score integer not null default 0,
  sp_total_accepted integer not null default 0,
  sp_total_attempts integer not null default 0,
  sp_total_play_seconds integer not null default 0,
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------------
-- 12. game_history (one row per player per finished game)
-- ---------------------------------------------------------------------------
create table public.game_history (
  id uuid primary key default gen_random_uuid(),
  game_id uuid not null references public.games(id) on delete cascade,
  room_id uuid not null references public.game_rooms(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  display_name text not null,
  final_score integer not null default 0,
  rank integer not null,
  rounds_played integer not null default 0,
  valid_answers integer not null default 0,
  unique_answers integer not null default 0,
  duplicate_answers integer not null default 0,
  is_winner boolean not null default false,
  language text not null,
  player_count integer not null,
  finished_at timestamptz not null default now(),
  constraint game_history_unique unique (game_id, user_id)
);
create index game_history_user_idx on public.game_history (user_id, finished_at desc);

-- ---------------------------------------------------------------------------
-- 13. single_player_sessions (separate from multiplayer records)
-- ---------------------------------------------------------------------------
create table public.single_player_sessions (
  id uuid primary key,
  user_id uuid not null references public.profiles(id) on delete cascade,
  local_guest_id text,
  language text not null,
  category_mode text not null,
  category_ids uuid[] not null,
  letter_mode text not null,
  mini_round_seconds integer,
  duration_seconds integer not null,
  difficulty text not null,
  validation_policy text not null,
  starting_letters text[] not null default '{}',
  accepted_count integer not null default 0,
  provisional_count integer not null default 0,
  invalid_count integer not null default 0,
  duplicate_count integer not null default 0,
  base_points integer not null default 0,
  multiplier numeric(4, 2) not null,
  final_score integer not null default 0,
  server_final_score integer,
  verification text not null default 'local_unverified',
  started_at timestamptz not null,
  completed_at timestamptz not null,
  client_app_version text,
  created_at timestamptz not null default now(),
  constraint sps_language check (language in ('ms', 'en')),
  constraint sps_category_mode check (category_mode in ('single', 'multiple', 'random', 'mixed')),
  constraint sps_letter_mode check (letter_mode in ('fixed', 'per_word', 'per_round')),
  constraint sps_duration check (duration_seconds between 10 and 3600),
  constraint sps_difficulty check (difficulty in ('easy', 'normal', 'hard')),
  constraint sps_policy check (validation_policy in ('strict', 'practice')),
  constraint sps_multiplier check (multiplier in (1.00, 1.25, 1.50)),
  constraint sps_verification check (verification in ('local_unverified', 'server_rechecked', 'server_mismatch')),
  constraint sps_counts check (accepted_count >= 0 and invalid_count >= 0 and duplicate_count >= 0
    and provisional_count >= 0 and base_points >= 0 and final_score >= 0),
  constraint sps_times check (completed_at >= started_at)
);
create index sps_user_idx on public.single_player_sessions (user_id, completed_at desc);

-- ---------------------------------------------------------------------------
-- 14. single_player_answers
-- ---------------------------------------------------------------------------
create table public.single_player_answers (
  id uuid primary key,
  session_id uuid not null references public.single_player_sessions(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  raw_answer text not null,
  normalized text not null,
  letter text not null,
  category_id uuid,
  status text not null,
  rejection_reason text,
  points integer not null default 0,
  server_status text,
  submitted_offset_ms integer not null,
  created_at timestamptz not null default now(),
  constraint spa_status check (status in (
    'valid', 'provisional', 'invalid_letter', 'invalid_category', 'duplicate',
    'unknown_pending_review', 'empty', 'malformed')),
  constraint spa_letter check (letter ~ '^[A-Z]$'),
  constraint spa_raw_len check (char_length(raw_answer) <= 80)
);
create index spa_session_idx on public.single_player_answers (session_id);

-- ---------------------------------------------------------------------------
-- 15. game_settings (server tunables)
-- ---------------------------------------------------------------------------
create table public.game_settings (
  key text primary key,
  value jsonb not null,
  description text not null default '',
  updated_at timestamptz not null default now()
);
create trigger game_settings_touch before update on public.game_settings
  for each row execute function public.wb_touch_updated_at();

-- ---------------------------------------------------------------------------
-- 16. dictionary_versions
-- ---------------------------------------------------------------------------
create table public.dictionary_versions (
  id uuid primary key default gen_random_uuid(),
  version integer not null,
  word_count integer not null,
  checksum text not null,
  notes text not null default '',
  is_current boolean not null default false,
  published_at timestamptz not null default now(),
  constraint dictionary_versions_unique unique (version)
);
create unique index dictionary_versions_one_current on public.dictionary_versions (is_current) where is_current;

-- ---------------------------------------------------------------------------
-- 17. letter_profiles
-- ---------------------------------------------------------------------------
create table public.letter_profiles (
  id uuid primary key default gen_random_uuid(),
  language text not null,
  difficulty text not null,
  weights jsonb not null,
  disabled_letters text[] not null default '{}',
  updated_at timestamptz not null default now(),
  constraint letter_profiles_lang check (language in ('ms', 'en')),
  constraint letter_profiles_diff check (difficulty in ('easy', 'normal', 'hard')),
  constraint letter_profiles_unique unique (language, difficulty)
);
create trigger letter_profiles_touch before update on public.letter_profiles
  for each row execute function public.wb_touch_updated_at();

-- ---------------------------------------------------------------------------
-- Support tables: audit log and rate limiting (never readable by clients)
-- ---------------------------------------------------------------------------
create table public.audit_log (
  id bigint generated always as identity primary key,
  actor_id uuid,
  action text not null,
  room_id uuid,
  game_id uuid,
  target_id uuid,
  details jsonb not null default '{}',
  created_at timestamptz not null default now()
);
create index audit_log_room_idx on public.audit_log (room_id, created_at);

create table public.rate_limit_events (
  id bigint generated always as identity primary key,
  user_id uuid not null,
  action text not null,
  created_at timestamptz not null default clock_timestamp()
);
create index rate_limit_events_lookup_idx on public.rate_limit_events (user_id, action, created_at desc);

-- ---------------------------------------------------------------------------
-- Profile bootstrap for new auth users (including anonymous users)
-- ---------------------------------------------------------------------------
create or replace function public.wb_handle_new_user()
returns trigger language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_name text := left(btrim(coalesce(new.raw_user_meta_data ->> 'display_name', '')), 24);
begin
  if v_name = '' then
    v_name := 'Player' || lpad((floor(random() * 10000))::int::text, 4, '0');
  end if;
  insert into public.profiles (id, display_name)
  values (new.id, v_name)
  on conflict (id) do nothing;
  insert into public.player_statistics (user_id) values (new.id) on conflict do nothing;
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.wb_handle_new_user();
