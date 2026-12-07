begin;
create table if not exists public.nr_eval_sessions(id uuid primary key default gen_random_uuid(),class_id uuid not null references public.nr_classes(id),label text not null,version text not null default '2026.12-v1',schema jsonb not null,actual_count int not null,open boolean not null default true,unique(class_id,label));
create table if not exists public.nr_eval_answers(id uuid primary key default gen_random_uuid(),session_id uuid not null references public.nr_eval_sessions(id),receipt uuid not null,answers jsonb not null,unique(session_id,receipt));
alter table public.nr_eval_sessions enable row level security;
alter table public.nr_eval_answers enable row level security;
revoke all on public.nr_eval_sessions,public.nr_eval_answers from anon,authenticated;
grant select,insert,update on public.nr_eval_sessions to authenticated;
grant select on public.nr_eval_answers to authenticated;
create policy eval_session_owner on public.nr_eval_sessions for all to authenticated using(exists(select 1 from public.nr_classes c where c.id=class_id and c.owner=auth.uid())) with check(exists(select 1 from public.nr_classes c where c.id=class_id and c.owner=auth.uid()));
create policy eval_answer_owner on public.nr_eval_answers for select to authenticated using(exists(select 1 from public.nr_eval_sessions s join public.nr_classes c on c.id=s.class_id where s.id=session_id and c.owner=auth.uid()));
create or replace function public.nr_eval_get(k uuid) returns jsonb language sql security definer set search_path='' as $$ select jsonb_build_object('schema',s.schema,'open',s.open,'label',s.label,'class',c.name,'term',c.academic_year||'-'||c.semester) from public.nr_eval_sessions s join public.nr_classes c on c.id=s.class_id where s.id=k $$;
create or replace function public.nr_eval_submit(k uuid,r uuid,a jsonb) returns void language plpgsql security definer set search_path='' as $$
declare s public.nr_eval_sessions; q jsonb; v jsonb; x jsonb; begin
select * into s from public.nr_eval_sessions where id=k for share;
if not found or not s.open then raise exception '評值未開放'; end if;
if jsonb_typeof(a)<>'object' or octet_length(a::text)>60000 then raise exception '資料格式錯誤'; end if;
for q in select value from jsonb_array_elements(s.schema) loop
v:=a->(q->>'id');
if v is null or v='null'::jsonb or v='""'::jsonb then if (q->>'required')::boolean then raise exception '必填題未完成：%',q->>'id'; end if; continue; end if;
if q->>'kind' in ('scale','ten') then if not (v #>> '{}' ~ '^[0-9]+$' and (v #>> '{}')::int between 1 and case when q->>'kind'='ten' then 10 else 5 end) and not (v='"不適用"'::jsonb and q->'options' ? '不適用') then raise exception '量尺錯誤'; end if;
elsif q->>'kind'='choice' then if not (q->'options' ? (v #>> '{}')) then raise exception '選項錯誤'; end if;
elsif q->>'kind'='multi' then if jsonb_typeof(v)<>'array' then raise exception '選項錯誤'; end if; for x in select value from jsonb_array_elements(v) loop if not (q->'options' ? (x #>> '{}')) then raise exception '選項錯誤'; end if; end loop;
elsif q->>'kind'='text' then if jsonb_typeof(v)<>'string' or length(v #>> '{}')>2000 then raise exception '文字過長'; end if; end if;
end loop;
if exists(select 1 from jsonb_object_keys(a) as z(key) where not exists(select 1 from jsonb_array_elements(s.schema) j where j->>'id'=z.key)) then raise exception '未知題目'; end if;
insert into public.nr_eval_answers(session_id,receipt,answers) values(k,r,a) on conflict(session_id,receipt) do nothing;
end $$;
revoke all on function public.nr_eval_get(uuid),public.nr_eval_submit(uuid,uuid,jsonb) from public;
grant execute on function public.nr_eval_get(uuid),public.nr_eval_submit(uuid,uuid,jsonb) to anon,authenticated;
commit;
notify pgrst,'reload schema';
