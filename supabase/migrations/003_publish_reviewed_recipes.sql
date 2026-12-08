-- The project owner confirmed that Alikhan and Arys approved all ten recipes
-- on 8 December 2026. Keep publication limited to that reviewed collection.
begin;
do $$
declare
 approved_ids text[] := array[
  'tomato-basil-pasta','chickpea-salad','spinach-eggs','garlic-chickpeas',
  'tomato-soup','lemon-rice','chicken-rice','potato-spinach',
  'tomato-toast','cucumber-chickpea'
 ];
begin
 if (select count(*) from public.recipes where id=any(approved_ids))<>10 then
  raise exception 'The reviewed collection is incomplete. Load all ten approved recipes first.';
 end if;
 if exists(select 1 from public.recipes where id=any(approved_ids)
  and (jsonb_array_length(ingredients)=0 or cardinality(steps)=0
   or cooking_steps is null or jsonb_array_length(cooking_steps)=0)) then
  raise exception 'A reviewed recipe is missing its ingredients or cooking steps.';
 end if;
 update public.recipes
 set allergens_complete=true,
     reviewed_by='Alikhan',second_reviewer='Arys',
     reviewed_at=case
      when verified and allergens_complete and reviewed_by='Alikhan'
       and second_reviewer='Arys' then reviewed_at
      else now()
     end,
     verified=true
 where id=any(approved_ids);
end $$;
commit;
