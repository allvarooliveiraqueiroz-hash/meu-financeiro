-- Código de recuperação de senha (uso único; 5 erros bloqueiam por 15 min).
create table if not exists public.mf_recuperacao (
  user_id uuid primary key references auth.users(id) on delete cascade,
  code_hash text not null,
  criado_em timestamptz not null default now(),
  tentativas int not null default 0,
  bloqueado_ate timestamptz
);
alter table public.mf_recuperacao enable row level security;
revoke all on public.mf_recuperacao from anon, authenticated;

-- gera um codigo novo (substitui o anterior) para o usuario logado; so ele ve o codigo, uma vez
create or replace function public.mf_gerar_codigo()
returns text language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  alfabeto text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  b bytea := extensions.gen_random_bytes(12);
  bruto text := '';
  i int;
begin
  if uid is null then raise exception 'sem sessao'; end if;
  for i in 0..11 loop
    bruto := bruto || substr(alfabeto, (get_byte(b, i) % 32) + 1, 1);
  end loop;
  insert into public.mf_recuperacao(user_id, code_hash, criado_em, tentativas, bloqueado_ate)
  values (uid, extensions.crypt(bruto, extensions.gen_salt('bf')), now(), 0, null)
  on conflict (user_id) do update set code_hash = excluded.code_hash, criado_em = now(), tentativas = 0, bloqueado_ate = null;
  return substr(bruto,1,4) || '-' || substr(bruto,5,4) || '-' || substr(bruto,9,4);
end $$;

create or replace function public.mf_tem_codigo()
returns timestamptz language sql security definer set search_path = '' stable as $$
  select criado_em from public.mf_recuperacao where user_id = auth.uid();
$$;

-- troca a senha com o codigo
create or replace function public.mf_recuperar_senha(p_email text, p_codigo text, p_nova text)
returns text language plpgsql security definer set search_path = '' as $$
declare
  u uuid;
  r public.mf_recuperacao%rowtype;
  cod text := upper(regexp_replace(coalesce(p_codigo,''), '[^A-Za-z0-9]', '', 'g'));
begin
  if lower(coalesce(p_email,'')) not like '%@meufinanceiro.app' then return 'invalido'; end if;
  if length(coalesce(p_nova,'')) < 6 then return 'fraca'; end if;
  select id into u from auth.users where email = lower(p_email);
  if u is null then return 'invalido'; end if;
  select * into r from public.mf_recuperacao where user_id = u for update;
  if not found then return 'invalido'; end if;
  if r.bloqueado_ate is not null and r.bloqueado_ate > now() then return 'bloqueado'; end if;
  if extensions.crypt(cod, r.code_hash) <> r.code_hash then
    update public.mf_recuperacao
      set tentativas = tentativas + 1,
          bloqueado_ate = case when tentativas + 1 >= 5 then now() + interval '15 minutes' else null end
      where user_id = u;
    return 'invalido';
  end if;
  update auth.users set encrypted_password = extensions.crypt(p_nova, extensions.gen_salt('bf')), updated_at = now() where id = u;
  delete from public.mf_recuperacao where user_id = u;
  return 'ok';
end $$;

revoke all on function public.mf_gerar_codigo() from public, anon;
revoke all on function public.mf_tem_codigo() from public, anon;
revoke all on function public.mf_recuperar_senha(text,text,text) from public;
grant execute on function public.mf_gerar_codigo() to authenticated;
grant execute on function public.mf_tem_codigo() to authenticated;
grant execute on function public.mf_recuperar_senha(text,text,text) to anon, authenticated;
