begin;
create table public.profiles (
 user_id uuid primary key references auth.users on delete cascade,
 display_name text not null default '' check (length(display_name)<=80),
 allergies text[] not null default '{}', dislikes text[] not null default '{}', favourites text[] not null default '{}',
 no_allergies_confirmed boolean not null default false,
 created_at timestamptz not null default now(), setup_seconds integer,
 check(cardinality(allergies)>0 or no_allergies_confirmed),
 check(not(cardinality(allergies)>0 and no_allergies_confirmed)),
 check(cardinality(allergies)<=30 and cardinality(dislikes)<=100 and cardinality(favourites)<=100)
);
create table public.recipes (
 id text primary key, title text not null, description text not null,
 total_minutes integer not null check(total_minutes>0), servings integer not null check(servings>0),
 cuisine text not null, diets text[] not null default '{}', allergens text[] not null,
 ingredients jsonb not null check(jsonb_typeof(ingredients)='array'), steps text[] not null,
 image text not null, verified boolean not null default false,
 allergens_complete boolean not null default false,
 reviewed_by text, second_reviewer text, reviewed_at timestamptz,
 check(not verified or (allergens_complete and reviewed_by is not null and second_reviewer is not null and reviewed_at is not null and reviewed_by<>second_reviewer))
);
create table public.meal_sessions (
 id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users on delete cascade,
 started_at timestamptz not null default now(),shortlist_at timestamptz,
 time_option integer, recipes_returned integer, recipe_ids text[] not null default '{}',
 chosen_recipe text references public.recipes,chosen_at timestamptz,
 check((chosen_at is null)=(chosen_recipe is null))
);
create index meal_sessions_user_time on public.meal_sessions(user_id,started_at);
create table public.recipe_reports (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users on delete cascade,
 recipe_id text not null references public.recipes,note text not null check(length(note) between 1 and 2000),created_at timestamptz not null default now()
);
create table public.app_admins(user_id uuid primary key references auth.users on delete cascade);
alter table public.profiles enable row level security;
alter table public.recipes enable row level security;
alter table public.meal_sessions enable row level security;
alter table public.recipe_reports enable row level security;
alter table public.app_admins enable row level security;
create policy profile_owner_select on public.profiles for select to authenticated using(user_id=(select auth.uid()));
create policy profile_owner_insert on public.profiles for insert to authenticated with check(user_id=(select auth.uid()));
create policy profile_owner_update on public.profiles for update to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
create policy published_recipes on public.recipes for select to authenticated using(verified and allergens_complete);
revoke all on public.profiles,public.recipes,public.meal_sessions,public.recipe_reports,public.app_admins from anon,authenticated;
grant select,insert(user_id,display_name,allergies,dislikes,favourites,no_allergies_confirmed),update(user_id,display_name,allergies,dislikes,favourites,no_allergies_confirmed) on public.profiles to authenticated;
grant select on public.recipes to authenticated;

create function public.start_meal_session() returns uuid language plpgsql security definer set search_path='' as $$
declare sid uuid;
begin
 if auth.uid() is null then raise exception 'Sign in required';end if;
 if not exists(select 1 from public.profiles where user_id=auth.uid()) then raise exception 'Complete your preference profile first';end if;
 if (select count(*) from public.meal_sessions where user_id=auth.uid() and started_at>now()-interval '1 minute')>=20 then raise exception 'Too many sessions. Try again in a minute.';end if;
 insert into public.meal_sessions(user_id) values(auth.uid()) returning id into sid;return sid;
end $$;

create function public.find_recipes(p_session uuid,p_minutes integer,p_diet text default '',p_cuisine text default '',p_on_hand text[] default null)
returns jsonb language plpgsql security definer set search_path='' as $$
declare p public.profiles%rowtype; recipe_data jsonb; ids text[];
begin
 if auth.uid() is null then raise exception 'Sign in required';end if;
 if p_minutes not in(15,30,45,60) then raise exception 'Invalid time option';end if;
 if cardinality(p_on_hand)>100 then raise exception 'Too many ingredients';end if;
 select * into p from public.profiles where user_id=auth.uid();
 if not found then raise exception 'Complete your profile first';end if;
 perform 1 from public.meal_sessions where id=p_session and user_id=auth.uid() and shortlist_at is null and started_at>now()-interval '1 day' for update;
 if not found then raise exception 'This meal session expired. Start a new search.';end if;
 select coalesce(jsonb_agg(to_jsonb(r)-'reviewed_by'-'second_reviewer'), '[]'::jsonb),coalesce(array_agg(r.id),'{}'::text[]) into recipe_data,ids from (
 select r.* from public.recipes r
 where r.verified and r.allergens_complete and r.total_minutes<=p_minutes
 and not(r.allergens && p.allergies)
 and not exists(select 1 from jsonb_array_elements(r.ingredients) i where lower(i->>'name')=any(p.dislikes))
 and (coalesce(p_diet,'')='' or p_diet=any(r.diets))
 and (coalesce(p_cuisine,'')='' or r.cuisine=p_cuisine)
 order by (select count(*) from jsonb_array_elements(r.ingredients) i where lower(i->>'name')=any(coalesce(p_on_hand,'{}'::text[]))) desc,
 (select count(*) from jsonb_array_elements(r.ingredients) i where lower(i->>'name')=any(p.favourites)) desc,r.id limit 5
 )r;
 update public.meal_sessions set shortlist_at=now(),time_option=p_minutes,recipes_returned=cardinality(ids),recipe_ids=ids where id=p_session;
 return jsonb_build_object('session_id',p_session,'recipes',recipe_data);
end $$;

create function public.choose_recipe(p_session uuid,p_recipe text) returns void language plpgsql security definer set search_path='' as $$
declare s public.meal_sessions%rowtype;
begin
 if auth.uid() is null then raise exception 'Sign in required';end if;
 select * into s from public.meal_sessions where id=p_session and user_id=auth.uid() for update;
 if not found then raise exception 'Meal session not found';end if;
 if s.chosen_recipe=p_recipe then return;end if;
 if s.chosen_recipe is not null then raise exception 'A recipe was already chosen';end if;
 if not(p_recipe=any(s.recipe_ids)) then raise exception 'Choose a recipe from this shortlist';end if;
 -- Revalidate against current profile and publication status at decision time.
 if not exists(select 1 from public.recipes r join public.profiles p on p.user_id=auth.uid()
 where r.id=p_recipe and r.verified and r.allergens_complete and not(r.allergens && p.allergies)
 and not exists(select 1 from jsonb_array_elements(r.ingredients) i where lower(i->>'name')=any(p.dislikes)))
 then raise exception 'This recipe no longer fits your profile. Start a new search.';end if;
 update public.meal_sessions set chosen_recipe=p_recipe,chosen_at=now() where id=p_session;
end $$;

create function public.record_setup(p_seconds integer) returns void language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null then raise exception 'Sign in required';end if;
 update public.profiles set setup_seconds=coalesce(setup_seconds,greatest(0,least(p_seconds,86400))) where user_id=auth.uid();
end $$;
create function public.report_recipe(p_recipe text,p_note text) returns void language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null then raise exception 'Sign in required';end if;
 if (select count(*) from public.recipe_reports where user_id=auth.uid() and created_at>now()-interval '1 hour')>=10 then raise exception 'Report limit reached. Try later.';end if;
 insert into public.recipe_reports(user_id,recipe_id,note) values(auth.uid(),p_recipe,p_note);
end $$;
create function public.owner_analytics() returns jsonb language plpgsql security definer set search_path='' as $$
declare result jsonb;
begin
 if auth.uid() is null or not exists(select 1 from public.app_admins where user_id=auth.uid()) then raise exception 'This dashboard is available only to the project owner.';end if;
 select jsonb_build_object(
 'profiles',(select count(*) from public.profiles),
 'sessions',count(*),'shortlists',count(shortlist_at),'choices',count(chosen_at),
 'median_seconds',percentile_cont(0.5) within group(order by extract(epoch from chosen_at-started_at)) filter(where chosen_at is not null),
 'success_rate',round(100.0*count(chosen_at)/nullif(count(shortlist_at),0),1),
 'short_results',count(*)filter(where recipes_returned<3),
 'reports',(select count(*) from public.recipe_reports),
 'return_rate',(select round(100.0*count(*)filter(where (select count(*) from public.meal_sessions s where s.user_id=p.user_id and s.shortlist_at>=p.created_at and s.shortlist_at<p.created_at+interval '7 days')>=2)/nullif(count(*),0),1) from public.profiles p where p.created_at<=now()-interval '7 days')
 ) into result from public.meal_sessions;
 return result;
end $$;
revoke all on function public.start_meal_session(),public.find_recipes(uuid,integer,text,text,text[]),public.choose_recipe(uuid,text),public.record_setup(integer),public.report_recipe(text,text),public.owner_analytics() from public,anon;
grant execute on function public.start_meal_session(),public.find_recipes(uuid,integer,text,text,text[]),public.choose_recipe(uuid,text),public.record_setup(integer),public.report_recipe(text,text),public.owner_analytics() to authenticated;
commit;
