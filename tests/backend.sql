begin;
-- Isolate the filter fixtures without changing the published catalog outside
-- this transaction. ROLLBACK below restores every existing recipe status.
update public.recipes set verified=false;
insert into auth.users(id,email,aud,role) values
('00000000-0000-4000-8000-000000000001','cookingup-qa-1@example.invalid','authenticated','authenticated'),
('00000000-0000-4000-8000-000000000002','cookingup-qa-2@example.invalid','authenticated','authenticated');
insert into public.profiles(user_id,allergies,dislikes) values
('00000000-0000-4000-8000-000000000001',array['Peanuts','Milk'],array['mushroom']),
('00000000-0000-4000-8000-000000000002',array['Milk'],array[]::text[]);
insert into public.recipes(id,title,description,total_minutes,servings,cuisine,diets,allergens,ingredients,steps,image,verified,allergens_complete,reviewed_by,second_reviewer,reviewed_at) values
('qa-safe','QA fixture','Transactional test only',10,1,'Everyday','{}','{}','[{"name":"rice","amount":"100g"}]',array['Test only'],'rice',true,true,'QA A','QA B',now()),
('qa-peanut','QA fixture','Transactional test only',10,1,'Everyday','{}',array['Peanuts'],'[{"name":"peanuts","amount":"1g","optional":true}]',array['Test only'],'rice',true,true,'QA A','QA B',now()),
('qa-milk','QA fixture','Transactional test only',10,1,'Everyday','{}',array['Milk'],'[{"name":"milk","amount":"1ml"}]',array['Test only'],'rice',true,true,'QA A','QA B',now()),
('qa-dislike','QA fixture','Transactional test only',10,1,'Everyday','{}','{}','[{"name":"mushroom","amount":"1g"}]',array['Test only'],'rice',true,true,'QA A','QA B',now()),
('qa-slow','QA fixture','Transactional test only',60,1,'Everyday','{}','{}','[{"name":"rice","amount":"100g"}]',array['Test only'],'rice',true,true,'QA A','QA B',now());
set local role authenticated;
select set_config('request.jwt.claims','{"sub":"00000000-0000-4000-8000-000000000001","role":"authenticated"}',true);
do $$
declare sid uuid; result jsonb;
begin
 if (select count(*) from public.profiles)<>1 then raise exception 'RLS profile isolation failed';end if;
 begin perform public.owner_analytics(); raise exception 'Analytics owner gate failed';exception when raise_exception then if sqlerrm not like 'This dashboard is available only%' then raise;end if;end;
 sid:=public.start_meal_session();result:=public.find_recipes(sid,30,'','',null);
 if jsonb_array_length(result->'recipes')<>1 or result->'recipes'->0->>'id'<>'qa-safe' then raise exception 'Hard filtering failed: %',result;end if;
 perform public.choose_recipe(sid,'qa-safe');perform public.choose_recipe(sid,'qa-safe');
 update public.profiles set dislikes=array['rice','mushroom'] where user_id=auth.uid();
 sid:=public.start_meal_session();result:=public.find_recipes(sid,30,'','',null);
 if jsonb_array_length(result->'recipes')<>0 then raise exception 'Latest profile filtering failed';end if;
end $$;
reset role;
do $$ begin
 if (select count(*) from public.meal_sessions where chosen_recipe='qa-safe')<>1 then raise exception 'Duplicate decisions counted';end if;
 if (select count(*) from pg_class where oid in('public.profiles'::regclass,'public.recipes'::regclass,'public.meal_sessions'::regclass,'public.recipe_reports'::regclass,'public.app_admins'::regclass) and relrowsecurity)<>5 then raise exception 'Missing row security';end if;
end $$;
rollback;
select 'ALL CHECKS PASSED - temporary users, recipes and sessions rolled back' as backend_verification;
