-- Retour à l'état du 19 décembre 2026, à n'utiliser que si le durcissement du 20 décembre gêne le site.
begin;

create or replace function prive.creer_profil()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profils (id, email, nom, organisation, province, telephone, role, actif)
  values (
    new.id, lower(new.email),
    nullif(new.raw_user_meta_data->>'nom', ''),
    nullif(new.raw_user_meta_data->>'organisation', ''),
    nullif(new.raw_user_meta_data->>'province', ''),
    nullif(new.raw_user_meta_data->>'telephone', ''),
    case when lower(new.email) = 'salamat@synergiesahel.org' then 'admin' else 'relais' end,
    lower(new.email) = 'salamat@synergiesahel.org'
  );
  return new;
end $$;

create or replace function prive.tracer_validation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.statut is distinct from old.statut then
    if not prive.est_admin() then
      raise exception 'Seul l''administrateur valide ou rejette une saisie.';
    end if;
    if new.statut in ('valide', 'rejete') then
      new.valide_par := (select auth.uid());
      new.valide_le := now();
    else
      new.valide_par := null; new.valide_le := null;
    end if;
  end if;
  if new.soumis_par is distinct from old.soumis_par or new.origine is distinct from old.origine then
    if not prive.est_admin() then raise exception 'Champ protégé.'; end if;
  end if;
  return new;
end $$;

grant usage on schema prive to anon, authenticated;
grant execute on function prive.est_admin(), prive.est_relais_actif() to anon, authenticated;
grant execute on function prive.creer_profil(), prive.proteger_profil(), prive.tracer_validation() to public;
revoke execute on function prive.creer_profil() from supabase_auth_admin;
grant truncate, references, trigger on public.incidents, public.profils to authenticated;
grant insert on public.profils to authenticated;
do $$ begin
  if current_setting('server_version_num')::int >= 170000 then
    execute 'grant maintain on public.incidents, public.profils to authenticated';
  end if;
end $$;

commit;
