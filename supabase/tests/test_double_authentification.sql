-- Scénarios de contrôle de la double authentification (20 décembre 2026), sur la copie locale.
-- Ordre : environnement_local.sql, ../migrations/20261220_durcissement_droits.sql, puis ce fichier
-- (il crée l'équivalent local des éléments de Supabase Auth utilisés, puis applique la migration).
-- Lancer avec psql -v ON_ERROR_STOP=1 depuis le dossier supabase/tests. Chaque ligne affiche « OK » ou s'arrête sur une erreur.
\set QUIET on

-- Équivalent local de Supabase Auth : niveau de connexion lu dans le jeton (ici test.aal) et appareils liés aux comptes.
create or replace function auth.jwt() returns jsonb language sql stable as $$
  select jsonb_build_object('sub', nullif(current_setting('test.uid', true), ''), 'aal', coalesce(nullif(current_setting('test.aal', true), ''), 'aal1')) $$;
grant execute on function auth.jwt() to public;
create table if not exists auth.mfa_factors (id uuid primary key default gen_random_uuid(), user_id uuid not null, factor_type text default 'totp', status text not null);

\ir ../migrations/20261220_double_authentification.sql

create or replace function pg_temp.attendre_refus(sql text, quoi text) returns text language plpgsql as $$
begin
  execute sql;
  raise exception 'ÉCHEC : % aurait dû être refusé', quoi;
exception when others then
  if sqlerrm like 'ÉCHEC%' then raise; end if;
  return 'OK refusé : ' || quoi;
end $$;
grant execute on function pg_temp.attendre_refus(text, text) to public;

-- Jeu de données fictif : un administrateur, un relais sans double authentification, un relais qui l'a activée.
-- Règle testée : double authentification au choix pour tous, exigée pour agir dès qu'un compte l'a activée.
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000a1', 'admin2fa@exemple.org'),
  ('00000000-0000-0000-0000-0000000000b1', 'relais-simple@exemple.org'),
  ('00000000-0000-0000-0000-0000000000b2', 'relais-protege@exemple.org');
set session_replication_role = replica;
update public.profils set role = 'admin', actif = true where email = 'admin2fa@exemple.org';
update public.profils set actif = true where email in ('relais-simple@exemple.org', 'relais-protege@exemple.org');
set session_replication_role = origin;
insert into auth.mfa_factors (user_id, status) values ('00000000-0000-0000-0000-0000000000b2', 'verified'), ('00000000-0000-0000-0000-0000000000b1', 'unverified');
insert into public.incidents (statut, origine, soumis_par, description) values ('en_attente', 'relais', '00000000-0000-0000-0000-0000000000b1', 'à valider 2fa');

-- 1. Administrateur sans double authentification : ses droits ne changent pas (règle au choix pour tous).
set role authenticated; set test.uid = '00000000-0000-0000-0000-0000000000a1'; set test.aal = 'aal1';
select case when prive.est_admin() then 'OK admin sans code activé : administrateur avec le mot de passe seul' else 'ÉCHEC admin sans facteur' end;
reset role; reset test.uid; reset test.aal;
insert into auth.mfa_factors (user_id, status) values ('00000000-0000-0000-0000-0000000000a1', 'verified');

-- 2. Administrateur qui a activé le code, connecté par mot de passe seul (aal1) : pas de droits d'administrateur.
set role authenticated; set test.uid = '00000000-0000-0000-0000-0000000000a1'; set test.aal = 'aal1';
select case when not prive.est_admin() then 'OK admin protégé aal1 : pas administrateur' else 'ÉCHEC admin aal1' end;
select case when count(*) = 1 then 'OK admin protégé aal1 : ne lit que son profil' else 'ÉCHEC admin aal1 lecture profils' end from public.profils;
update public.incidents set statut = 'valide' where description = 'à valider 2fa';
reset role;
select case when statut = 'en_attente' then 'OK admin protégé aal1 : sa validation reste sans effet' else 'ÉCHEC admin aal1 a validé' end from public.incidents where description = 'à valider 2fa';
set role authenticated;
-- 3. Administrateur vérifié par le code (aal2).
set test.aal = 'aal2';
select case when prive.est_admin() then 'OK admin protégé aal2 : administrateur' else 'ÉCHEC admin aal2' end;
update public.incidents set statut = 'valide' where description = 'à valider 2fa';
select case when valide_par = '00000000-0000-0000-0000-0000000000a1' then 'OK admin protégé aal2 : validation tracée' else 'ÉCHEC validation' end from public.incidents where description = 'à valider 2fa';
reset role; reset test.uid; reset test.aal;

-- 4. Relais sans double authentification (une activation abandonnée ne compte pas) : rien ne change.
set role authenticated; set test.uid = '00000000-0000-0000-0000-0000000000b1'; set test.aal = 'aal1';
insert into public.incidents (statut, origine, soumis_par, description) values ('en_attente', 'relais', '00000000-0000-0000-0000-0000000000b1', 'relais simple');
select 'OK relais sans facteur : saisie acceptée';
reset role; reset test.uid; reset test.aal;

-- 5. Relais qui a activé la double authentification.
set role authenticated; set test.uid = '00000000-0000-0000-0000-0000000000b2'; set test.aal = 'aal1';
select pg_temp.attendre_refus($q$insert into public.incidents (statut, origine, soumis_par, description) values ('en_attente', 'relais', '00000000-0000-0000-0000-0000000000b2', 'protégé aal1')$q$, 'relais protégé sans code saisit');
set test.aal = 'aal2';
insert into public.incidents (statut, origine, soumis_par, description) values ('en_attente', 'relais', '00000000-0000-0000-0000-0000000000b2', 'protégé aal2');
select 'OK relais protégé vérifié : saisie acceptée';
select pg_temp.attendre_refus('select prive.double_auth_valide(false)', 'appel direct de la fonction interne');
reset role; reset test.uid; reset test.aal;

-- 6. Visiteur sans compte : lecture publique inchangée.
set role anon;
select case when count(*) >= 1 then 'OK visiteur : lit les saisies validées' else 'ÉCHEC visiteur' end from public.incidents;
reset role;
