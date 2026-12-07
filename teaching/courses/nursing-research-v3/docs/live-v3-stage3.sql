begin;
create table if not exists public.nr_syllabi(class_id uuid primary key references public.nr_classes(id), data jsonb not null, updated_at timestamptz not null default now());
alter table public.nr_syllabi enable row level security;
drop policy if exists nr_syllabus_owner on public.nr_syllabi;
create policy nr_syllabus_owner on public.nr_syllabi for all to authenticated using(public.nr_is_teacher() and exists(select 1 from public.nr_classes c where c.id=class_id and c.owner=auth.uid())) with check(public.nr_is_teacher() and exists(select 1 from public.nr_classes c where c.id=class_id and c.owner=auth.uid() and not c.archived));
revoke all on public.nr_syllabi from anon,authenticated;
grant select,insert,update on public.nr_syllabi to authenticated;
commit;
notify pgrst,'reload schema';
