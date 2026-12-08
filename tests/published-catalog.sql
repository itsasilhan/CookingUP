-- Run after migration 003. All QA users, preferences and events are rolled back.
begin;
do $$ begin
 if (select count(*) from public.recipes where verified and allergens_complete
  and reviewed_by='Alikhan' and second_reviewer='Arys')<10 then
  raise exception 'The approved recipe collection is not published';
 end if;
end $$;
insert into auth.users(id,email,aud,role)
values('00000000-0000-4000-8000-000000000003','cookingup-catalog-qa@example.invalid','authenticated','authenticated');
insert into public.profiles(user_id,no_allergies_confirmed)
values('00000000-0000-4000-8000-000000000003',true);
set local role authenticated;
select set_config('request.jwt.claims','{"sub":"00000000-0000-4000-8000-000000000003","role":"authenticated"}',true);
do $$
declare sid uuid; result jsonb; rejected boolean:=false;
begin
 sid:=public.start_meal_session();
 result:=public.find_recipes(sid,30,'','',array['tomato','pasta','basil']);
 if jsonb_array_length(result->'recipes')<>5 then
  raise exception 'Default search must return five approved recipes: %',result;
 end if;
 if result->'recipes'->0->>'id'<>'tomato-basil-pasta' then
  raise exception 'Ingredient ranking did not put tomato basil pasta first';
 end if;
 if exists(select 1 from jsonb_array_elements(result->'recipes') r
  where (r->>'total_minutes')::integer>30 or not (r->>'verified')::boolean
   or not (r->>'allergens_complete')::boolean) then
  raise exception 'Search returned an ineligible recipe';
 end if;
 update public.profiles set allergies=array['Wheat'],no_allergies_confirmed=false
 where user_id=auth.uid();
 begin
  perform public.choose_recipe(sid,'tomato-basil-pasta');
 exception when raise_exception then
  if sqlerrm not like 'This recipe no longer fits%' then raise;end if;
  rejected:=true;
 end;
 if not rejected then raise exception 'A changed allergy did not block the previous recipe';end if;
 sid:=public.start_meal_session();
 result:=public.find_recipes(sid,15,'Vegan','',null);
 if jsonb_array_length(result->'recipes')=0 then
  raise exception 'The quick vegan search unexpectedly returned no recipes';
 end if;
 if exists(select 1 from jsonb_array_elements(result->'recipes') r
  where r->'allergens' ? 'Wheat' or (r->>'total_minutes')::integer>15
   or not (r->'diets' ? 'Vegan')) then
  raise exception 'Allergy, time or diet filtering failed';
 end if;
 perform public.choose_recipe(sid,result->'recipes'->0->>'id');
end $$;
reset role;
rollback;
select 'PUBLISHED CATALOG CHECKS PASSED - all QA data rolled back' as catalog_verification;
