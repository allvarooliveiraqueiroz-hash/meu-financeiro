-- Tabela com os dados de cada usuário (um JSON por conta) + confirmação automática de conta.
create table if not exists public.mf_user_data (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references auth.users(id) on delete cascade,
  data jsonb default '{}'::jsonb,
  updated_at timestamptz default now()
);
alter table public.mf_user_data enable row level security;
drop policy if exists "mf own data" on public.mf_user_data;
create policy "mf own data" on public.mf_user_data
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
revoke all on public.mf_user_data from anon;
grant select, insert, update, delete on public.mf_user_data to authenticated;

-- contas do app usam e-mail interno (usuario@meufinanceiro.app): confirma na hora
create or replace function public.mf_autoconfirm()
returns trigger language plpgsql security definer set search_path to '' as $$
begin
  if new.email like '%@meufinanceiro.app' then
    new.email_confirmed_at := coalesce(new.email_confirmed_at, now());
  end if;
  return new;
end $$;
revoke execute on function public.mf_autoconfirm() from public, anon, authenticated;
drop trigger if exists mf_autoconfirm on auth.users;
create trigger mf_autoconfirm before insert on auth.users
  for each row execute function public.mf_autoconfirm();
