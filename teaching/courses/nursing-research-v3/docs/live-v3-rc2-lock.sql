begin;
-- Abort rather than silently close or merge existing competitions.
lock table public.nr_live_rooms in share row exclusive mode;
do $$ begin
if exists(select 1 from public.nr_live_rooms where class_id is not null and state in ('waiting','running') group by class_id having count(*)>1) then raise exception 'Duplicate active class rooms: review and close explicitly before migration'; end if;
if exists(select 1 from public.nr_live_rooms where class_id is null and state in ('waiting','running')) then raise exception 'Legacy active rooms: finish them in V2 before migration'; end if;
end $$;
create unique index if not exists nr_one_active_room_per_class on public.nr_live_rooms(class_id) where class_id is not null and state in ('waiting','running');
create or replace function public.nr_live_create4(k uuid,u int,m text,o boolean,t int,l boolean,g text) returns jsonb language plpgsql security definer set search_path='' as $$
declare r public.nr_live_rooms; begin
if not public.nr_is_teacher() or not exists(select 1 from public.nr_classes where id=k and owner=auth.uid() and not archived) then raise exception '請選擇有效班級'; end if;
perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(k::text,0));
select * into r from public.nr_live_rooms where class_id=k and state in ('waiting','running');
if found then return to_jsonb(r)||jsonb_build_object('reused',true); end if;
if u is null or u not between 1 and 16 or m is null or m not in ('individual','group','dual') or g is null or g not in ('free','fixed') or o is null or (m='dual' and (t is null or t not between 2 and 10)) then raise exception 'Invalid settings'; end if;
insert into public.nr_live_rooms(code,owner,class_id,unit,mode,official,team_count,allow_late,grouping) values(upper(substr(replace(gen_random_uuid()::text,'-',''),1,8)),auth.uid(),k,u,case when m='dual' then 'individual' else m end,o,case when m='dual' then t else 0 end,coalesce(l,false),g) returning * into r;
return to_jsonb(r)||jsonb_build_object('reused',false); end $$;
-- Old clients cannot create unclassified rooms after cutover.
revoke execute on function public.nr_live_create(int,text,boolean),public.nr_live_create2(int,text,boolean,int),public.nr_live_create3(int,text,boolean,int,boolean) from public,anon,authenticated;
revoke all on function public.nr_live_create4(uuid,int,text,boolean,int,boolean,text) from public,anon;
grant execute on function public.nr_live_create4(uuid,int,text,boolean,int,boolean,text) to authenticated;
-- Guard even privileged legacy creation paths; historical rows are untouched.
create or replace function public.nr_require_class_room() returns trigger language plpgsql set search_path='' as $$ begin
if new.class_id is null and new.state in ('waiting','running') then raise exception '請使用 RC2 班級競賽入口'; end if; return new; end $$;
drop trigger if exists nr_require_class_room on public.nr_live_rooms;
create trigger nr_require_class_room before insert or update of class_id,state on public.nr_live_rooms for each row execute function public.nr_require_class_room();
commit;
notify pgrst,'reload schema';
