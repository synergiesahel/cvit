-- Durcissement des droits de la base du C-VIT (20 décembre 2026). À appliquer après accord.
-- Ne touche qu'aux schémas public (tables incidents et profils) et prive.
-- Les schémas academie et academie_prive relèvent du dépôt de l'Académie et ne sont pas modifiés ici.
-- Retour arrière : supabase/retour_arriere/20261220_durcissement_droits.sql
-- Vérification locale : supabase/tests/test_durcissement.sql

begin;

-- 1. Toute nouvelle inscription crée un profil de relais inactif.
--    Les administrateurs sont nommés ensuite depuis l'espace relais, par un administrateur existant.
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
    'relais',
    false
  );
  return new;
end $$;

-- 2. Seul l'administrateur renseigne qui a validé une saisie et quand.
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
  elsif (new.valide_par is distinct from old.valide_par or new.valide_le is distinct from old.valide_le)
        and not prive.est_admin() then
    raise exception 'Champ protégé.';
  end if;
  if new.soumis_par is distinct from old.soumis_par or new.origine is distinct from old.origine then
    if not prive.est_admin() then raise exception 'Champ protégé.'; end if;
  end if;
  return new;
end $$;

-- 3. Fonctions internes : les visiteurs sans compte n'y ont plus accès.
--    est_admin et est_relais_actif restent appelables par les comptes connectés, car les règles d'accès s'en servent.
--    Les fonctions de déclencheur ne sont appelées par personne directement.
revoke usage on schema prive from public, anon;
revoke execute on all functions in schema prive from public, anon, authenticated;
grant execute on function prive.est_admin(), prive.est_relais_actif() to authenticated;
grant execute on function prive.creer_profil() to supabase_auth_admin;

-- 4. Droits sur les tables réduits à ce que le site utilise. Les règles d'accès par ligne restent inchangées.
revoke truncate, references, trigger on public.incidents, public.profils from public, anon, authenticated;
do $$ begin
  if current_setting('server_version_num')::int >= 170000 then
    execute 'revoke maintain on public.incidents, public.profils from public, anon, authenticated';
  end if;
end $$;
-- Le profil est créé par le déclencheur d'inscription, jamais par le navigateur.
revoke insert on public.profils from public, anon, authenticated;

commit;
