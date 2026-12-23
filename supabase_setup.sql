-- Выполните этот SQL в Supabase: SQL Editor -> New query -> вставить -> Run

create table if not exists public.assessments (
  id uuid primary key,
  created_at timestamptz not null default now(),
  g_governance numeric(3,2) not null,
  g_delivery   numeric(3,2) not null,
  g_people     numeric(3,2) not null,
  g_tools      numeric(3,2) not null,
  g_improvement numeric(3,2) not null,
  overall      numeric(3,2) not null
);

alter table public.assessments enable row level security;

-- Анонимно можно только добавлять свой результат (читать строки нельзя)
drop policy if exists "anon_insert" on public.assessments;
create policy "anon_insert" on public.assessments
  for insert to anon with check (true);

-- Только агрегаты (для дашборда и админки), без доступа к отдельным строкам
create or replace function public.get_assessment_stats()
returns json language sql security definer stable as $$
  select json_build_object(
    'count', count(*),
    'avg_governance',  round(avg(g_governance)::numeric, 2),
    'avg_delivery',    round(avg(g_delivery)::numeric, 2),
    'avg_people',      round(avg(g_people)::numeric, 2),
    'avg_tools',       round(avg(g_tools)::numeric, 2),
    'avg_improvement', round(avg(g_improvement)::numeric, 2),
    'avg_overall',     round(avg(overall)::numeric, 2)
  ) from public.assessments;
$$;

grant execute on function public.get_assessment_stats() to anon;
