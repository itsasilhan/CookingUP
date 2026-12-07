-- Optional editorial step data. Older recipes fall back to their text steps.
alter table public.recipes add column cooking_steps jsonb;
alter table public.recipes add constraint cooking_steps_array check(cooking_steps is null or jsonb_typeof(cooking_steps)='array');
