begin;
create table if not exists public.nr_classes (id uuid primary key default gen_random_uuid(), owner uuid not null default auth.uid(), academic_year int not null check(academic_year between 100 and 200), semester int not null check(semester in (1,2)), name text not null, actual_count int not null default 0 check(actual_count>=0), archived boolean not null default false, unique(owner,academic_year,semester,name));
create table if not exists public.nr_roster (class_id uuid references public.nr_classes(id), student_no text not null, nickname text not null default '', team_no int check(team_no between 1 and 10), active boolean not null default true, primary key(class_id,student_no));
alter table public.nr_classes enable row level security;
alter table public.nr_roster enable row level security;
create or replace function public.nr_is_teacher() returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.nr_live_teachers where uid=auth.uid()) $$;
revoke all on function public.nr_is_teacher() from public,anon;
grant execute on function public.nr_is_teacher() to authenticated;
drop policy if exists nr_class_owner on public.nr_classes;
create policy nr_class_owner on public.nr_classes for all to authenticated using(owner=auth.uid() and public.nr_is_teacher()) with check(owner=auth.uid() and public.nr_is_teacher());
drop policy if exists nr_roster_owner on public.nr_roster;
create policy nr_roster_owner on public.nr_roster for all to authenticated using(exists(select 1 from public.nr_classes c where c.id=class_id and c.owner=auth.uid())) with check(exists(select 1 from public.nr_classes c where c.id=class_id and c.owner=auth.uid()));
revoke all on public.nr_classes,public.nr_roster from anon,authenticated;
grant select,insert,update on public.nr_classes,public.nr_roster to authenticated;
alter table public.nr_live_rooms add column if not exists class_id uuid references public.nr_classes(id);
alter table public.nr_live_rooms add column if not exists grouping text not null default 'free';
create or replace function public.nr_live_active4(k uuid) returns text language sql security definer set search_path='' as $$ select code from public.nr_live_rooms where owner=auth.uid() and class_id=k and state in ('waiting','running') order by created desc limit 1 $$;
create or replace function public.nr_live_create4(k uuid,u int,m text,o boolean,t int,l boolean,g text) returns jsonb language plpgsql security definer set search_path='' as $$
declare r jsonb; a text; begin
if not public.nr_is_teacher() or not exists(select 1 from public.nr_classes where id=k and owner=auth.uid() and not archived) then raise exception '請選擇有效班級'; end if;
if g not in ('free','fixed') then raise exception 'Invalid grouping'; end if;
perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(k::text,0));
a:=public.nr_live_active4(k); if a is not null then select to_jsonb(x) into r from public.nr_live_rooms x where code=a; return r; end if;
r:=public.nr_live_create2(u,m,o,t); update public.nr_live_rooms set class_id=k,allow_late=l,grouping=g where code=r->>'code'; return r; end $$;
create or replace function public.nr_live_join4(c text,n text,t int) returns void language plpgsql security definer set search_path='' as $$ declare r public.nr_live_rooms; s public.nr_roster; begin
select * into r from public.nr_live_rooms where code=upper(trim(c));
if r.class_id is not null then select * into s from public.nr_roster where class_id=r.class_id and student_no=trim(n) and active; if not found then raise exception '學號不在本班有效名冊'; end if;
if r.grouping='fixed' and r.team_count>0 then t:=s.team_no; end if; end if;
perform public.nr_live_join3(c,n,t); end $$;
create or replace function public.nr_class_scores(k uuid) returns table(code text,unit int,official boolean,student_no text,team_no int,score int,step int,finished timestamptz) language sql security definer set search_path='' as $$ select r.code,r.unit,r.official,p.label,p.team_no,p.score,p.step,p.finished from public.nr_live_rooms r join public.nr_live_players p on p.room=r.id where r.class_id=k and r.owner=auth.uid() and public.nr_is_teacher() order by r.created,p.label $$;
revoke all on function public.nr_live_active4(uuid),public.nr_live_create4(uuid,int,text,boolean,int,boolean,text),public.nr_live_join4(text,text,int),public.nr_class_scores(uuid) from public,anon;
grant execute on function public.nr_live_active4(uuid),public.nr_live_create4(uuid,int,text,boolean,int,boolean,text),public.nr_live_join4(text,text,int),public.nr_class_scores(uuid) to authenticated;
-- Prevent old join RPCs bypassing roster checks on class-linked rooms: join3 itself enforces roster.
create or replace function public.nr_live_join(c text,n text) returns void language plpgsql security definer set search_path='' as $$ declare r public.nr_live_rooms; begin
select * into r from public.nr_live_rooms where code=upper(c); if r.class_id is not null then raise exception 'Use class join'; end if;
if r.id is null or auth.uid() is null then raise exception 'Invalid room'; end if;
if exists(select 1 from public.nr_live_players where room=r.id and uid=auth.uid()) then return; end if;
if r.team_count>0 then raise exception 'Use V2 join'; end if;
if r.state<>'waiting' or length(trim(n)) not between 1 and 40 then raise exception 'Room closed to new players or invalid label'; end if;
insert into public.nr_live_players(room,uid,label) values(r.id,auth.uid(),trim(n)); end $$;
create or replace function public.nr_live_join2(c text,n text,t int) returns void language plpgsql security definer set search_path='' as $$
declare r public.nr_live_rooms; begin
select * into r from public.nr_live_rooms where code=upper(c) for share;
if r.class_id is not null then raise exception 'Use class join'; end if;
if r.id is null or auth.uid() is null then raise exception 'Invalid room'; end if;
if exists(select 1 from public.nr_live_players where room=r.id and uid=auth.uid()) then return; end if;
if r.team_count>0 and (t is null or t not between 1 and r.team_count) then raise exception '請選擇有效組別'; end if;
if r.state<>'waiting' or length(trim(n)) not between 1 and 40 then raise exception 'Room closed or invalid label'; end if;
insert into public.nr_live_players(room,uid,label,team_no) values(r.id,auth.uid(),trim(n),case when r.team_count>0 then t else null end); end $$;
create or replace function public.nr_live_join3(c text,n text,t int) returns void language plpgsql security definer set search_path='' as $$
declare r public.nr_live_rooms; p public.nr_live_players; begin
select * into r from public.nr_live_rooms where code=upper(trim(c)) for share;
if r.id is null or auth.uid() is null then raise exception 'Invalid room'; end if;
if r.class_id is not null and not exists(select 1 from public.nr_roster where class_id=r.class_id and student_no=trim(n) and active and (r.grouping<>'fixed' or r.team_count=0 or team_no=t)) then raise exception '名冊或組別不符'; end if;
select * into p from public.nr_live_players where room=r.id and uid=auth.uid();
if found then if p.label<>trim(n) then raise exception '此瀏覽器已用其他識別碼加入；請使用原識別碼或另一瀏覽器'; end if; return; end if;
if r.state<>'waiting' and not (r.state='running' and r.allow_late) then raise exception '此場次已停止加入'; end if;
if n is null or length(trim(n)) not between 1 and 40 then raise exception '請輸入識別碼'; end if;
if r.team_count>0 and (t is null or t not between 1 and r.team_count) then raise exception '請選擇組別'; end if;
insert into public.nr_live_players(room,uid,label,team_no) values(r.id,auth.uid(),trim(n),case when r.team_count>0 then t else null end);
exception when unique_violation then raise exception '識別碼已加入，請使用原裝置或聯絡教師'; end $$;

commit;
notify pgrst,'reload schema';
