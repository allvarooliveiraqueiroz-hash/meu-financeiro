-- Dados trazidos do site antigo, entregues quando a conta é criada no site novo.
create table if not exists public.mf_migracao (
  email text primary key,
  data jsonb not null,
  criado_em timestamptz default now()
);
alter table public.mf_migracao enable row level security;
revoke all on public.mf_migracao from anon, authenticated;

create or replace function public.mf_aplicar_migracao()
returns trigger language plpgsql security definer set search_path to '' as $$
begin
  insert into public.mf_user_data (user_id, data, updated_at)
  select new.id, m.data, now() from public.mf_migracao m where m.email = new.email
  on conflict (user_id) do nothing;
  delete from public.mf_migracao where email = new.email;
  return new;
end $$;
revoke execute on function public.mf_aplicar_migracao() from public, anon, authenticated;
drop trigger if exists mf_aplicar_migracao on auth.users;
create trigger mf_aplicar_migracao after insert on auth.users
  for each row execute function public.mf_aplicar_migracao();
