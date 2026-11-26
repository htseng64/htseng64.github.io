begin;
alter table public.nr_live_rooms add column if not exists team_count int not null default 0 check(team_count between 0 and 10);
alter table public.nr_live_players add column if not exists team_no int check(team_no between 1 and 10);
create or replace function public.nr_live_create2(u int,m text,o boolean,t int) returns jsonb language plpgsql security definer set search_path='' as $$
declare r jsonb; begin
if m='dual' then
 if t is null or t not between 2 and 10 then raise exception 'Invalid team count'; end if;
 r:=public.nr_live_create(u,'individual',o);
 update public.nr_live_rooms set team_count=t where id=(r->>'id')::uuid;
 return r||jsonb_build_object('team_count',t);
end if;
return public.nr_live_create(u,m,o); end $$;
create or replace function public.nr_live_join(c text,n text) returns void language plpgsql security definer set search_path='' as $$ declare r public.nr_live_rooms; begin
select * into r from public.nr_live_rooms where code=upper(c); if r.id is null or auth.uid() is null then raise exception 'Invalid room'; end if;
if exists(select 1 from public.nr_live_players where room=r.id and uid=auth.uid()) then return; end if;
if r.team_count>0 then raise exception 'Use V2 join'; end if;
if r.state<>'waiting' or length(trim(n)) not between 1 and 40 then raise exception 'Room closed to new players or invalid label'; end if;
insert into public.nr_live_players(room,uid,label) values(r.id,auth.uid(),trim(n)); end $$;
create or replace function public.nr_live_join2(c text,n text,t int) returns void language plpgsql security definer set search_path='' as $$
declare r public.nr_live_rooms; begin
select * into r from public.nr_live_rooms where code=upper(c) for share;
if r.id is null or auth.uid() is null then raise exception 'Invalid room'; end if;
if exists(select 1 from public.nr_live_players where room=r.id and uid=auth.uid()) then return; end if;
if r.team_count>0 and (t is null or t not between 1 and r.team_count) then raise exception '請選擇有效組別'; end if;
if r.state<>'waiting' or length(trim(n)) not between 1 and 40 then raise exception 'Room closed or invalid label'; end if;
insert into public.nr_live_players(room,uid,label,team_no) values(r.id,auth.uid(),trim(n),case when r.team_count>0 then t else null end); end $$;
create or replace function public.nr_live_info2(c text) returns jsonb language plpgsql security definer set search_path='' as $$
select jsonb_build_object('team_count',team_count,'mode',mode,'state',state) from public.nr_live_rooms where code=upper(c) $$;
create or replace function public.nr_live_view2(c text) returns jsonb language plpgsql security definer set search_path='' as $$
declare v jsonb; r public.nr_live_rooms; teams jsonb; individuals jsonb; begin
v:=public.nr_live_view(c);
select * into r from public.nr_live_rooms where code=upper(c);
if r.team_count=0 then return v; end if;
select coalesce(jsonb_agg(to_jsonb(x) order by x.score desc,x.team_no),'[]') into teams from (
select g.team_no, count(p.id) as members, count(p.finished) as completed, coalesce(round(avg(p.score),1),0) as score
from generate_series(1,r.team_count) as g(team_no) left join public.nr_live_players p on p.room=r.id and p.team_no=g.team_no group by g.team_no) x;
if r.owner=auth.uid() then
select coalesce(jsonb_agg(jsonb_build_object('label',label,'team_no',team_no,'step',step,'score',score,'finished',finished) order by score desc),'[]') into individuals from public.nr_live_players where room=r.id;
end if;
return v||jsonb_build_object('teams',teams,'board',individuals,'team_count',r.team_count); end $$;
revoke all on function public.nr_live_create2(int,text,boolean,int),public.nr_live_join2(text,text,int),public.nr_live_view2(text) from public,anon;
grant execute on function public.nr_live_create2(int,text,boolean,int),public.nr_live_join2(text,text,int),public.nr_live_view2(text) to authenticated;
revoke all on function public.nr_live_info2(text) from public;
grant execute on function public.nr_live_info2(text) to anon,authenticated;
commit;
