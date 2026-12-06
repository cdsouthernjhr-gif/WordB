-- Test helpers (local test database only).
create schema if not exists tests;
grant usage on schema tests to anon, authenticated, service_role;

create or replace function tests.create_user(p_name text)
returns uuid language plpgsql as $$
declare v uuid;
begin
  insert into auth.users(email, raw_user_meta_data)
  values (p_name || '@test.local', jsonb_build_object('display_name', p_name))
  returning id into v;
  return v;
end $$;

-- Impersonate a user for the following statements (role is switched by psql).
create or replace function tests.login(p_user uuid)
returns void language sql as $$
  select set_config('request.jwt.claim.sub', coalesce(p_user::text, ''), false);
  select set_config('request.jwt.claim.role', 'authenticated', false);
$$;

create or replace function tests.assert_eq(p_actual anyelement, p_expected anyelement, p_msg text)
returns void language plpgsql as $$
begin
  if p_actual is distinct from p_expected then
    raise exception 'ASSERTION FAILED: % (expected %, got %)', p_msg, p_expected, p_actual;
  end if;
  raise notice 'ok - %', p_msg;
end $$;

create or replace function tests.assert_true(p_cond boolean, p_msg text)
returns void language plpgsql as $$
begin
  if p_cond is not true then raise exception 'ASSERTION FAILED: %', p_msg; end if;
  raise notice 'ok - %', p_msg;
end $$;

-- Executes p_sql and asserts that it fails with a message containing p_expected.
create or replace function tests.expect_error(p_sql text, p_expected text, p_msg text)
returns void language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when others then
    if position(p_expected in sqlerrm) > 0 then
      raise notice 'ok - % (%)', p_msg, sqlerrm;
      return;
    end if;
    raise exception 'ASSERTION FAILED: % (expected error containing "%", got "%")', p_msg, p_expected, sqlerrm;
  end;
  raise exception 'ASSERTION FAILED: % (expected error "%", but statement succeeded)', p_msg, p_expected;
end $$;

grant execute on all functions in schema tests to anon, authenticated, service_role;

-- Tests drive time manually; no lead-in so rounds start immediately.
update public.game_settings set value = '0'::jsonb where key = 'round_lead_in_seconds';

create table if not exists tests.vars(k text primary key, v text);
grant all on tests.vars to anon, authenticated, service_role;

create or replace function tests.set(p_k text, p_v text) returns void language sql as $$
  insert into tests.vars values (p_k, p_v) on conflict (k) do update set v = excluded.v;
$$;
create or replace function tests.get(p_k text) returns text language sql stable as $$
  select v from tests.vars where k = p_k;
$$;
create or replace function tests.uid(p_k text) returns uuid language sql stable as $$
  select v::uuid from tests.vars where k = p_k;
$$;
grant execute on all functions in schema tests to anon, authenticated, service_role;
