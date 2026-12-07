begin;
alter table public.nr_live_rooms add column if not exists allow_late boolean not null default false;
create or replace function public.nr_live_active3() returns text language sql security definer set search_path='' as $$
select code from public.nr_live_rooms where owner=auth.uid() and state in ('waiting','running') order by created desc limit 1 $$;
create or replace function public.nr_live_create3(u int,m text,o boolean,t int,l boolean) returns jsonb language plpgsql security definer set search_path='' as $$
declare r jsonb; active text; begin
if not exists(select 1 from public.nr_live_teachers where uid=auth.uid()) then raise exception 'Teacher only'; end if;
perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(auth.uid()::text,0));
active:=public.nr_live_active3();
if active is not null then select to_jsonb(x) into r from public.nr_live_rooms x where code=active; return r; end if;
r:=public.nr_live_create2(u,m,o,t);
update public.nr_live_rooms set allow_late=coalesce(l,false) where code=r->>'code'; return r; end $$;
create or replace function public.nr_live_join3(c text,n text,t int) returns void language plpgsql security definer set search_path='' as $$
declare r public.nr_live_rooms; p public.nr_live_players; begin
select * into r from public.nr_live_rooms where code=upper(trim(c)) for share;
if r.id is null or auth.uid() is null then raise exception 'Invalid room'; end if;
select * into p from public.nr_live_players where room=r.id and uid=auth.uid();
if found then if p.label<>trim(n) then raise exception '此瀏覽器已用其他識別碼加入；請使用原識別碼或另一瀏覽器'; end if; return; end if;
if r.state<>'waiting' and not (r.state='running' and r.allow_late) then raise exception '此場次已停止加入'; end if;
if n is null or length(trim(n)) not between 1 and 40 then raise exception '請輸入識別碼'; end if;
if r.team_count>0 and (t is null or t not between 1 and r.team_count) then raise exception '請選擇組別'; end if;
insert into public.nr_live_players(room,uid,label,team_no) values(r.id,auth.uid(),trim(n),case when r.team_count>0 then t else null end);
exception when unique_violation then raise exception '識別碼已加入，請使用原裝置或聯絡教師'; end $$;
revoke all on function public.nr_live_active3(),public.nr_live_create3(int,text,boolean,int,boolean),public.nr_live_join3(text,text,int) from public,anon;
grant execute on function public.nr_live_active3(),public.nr_live_create3(int,text,boolean,int,boolean),public.nr_live_join3(text,text,int) to authenticated;
commit;
notify pgrst,'reload schema';
