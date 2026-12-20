-- Scénarios de contrôle du durcissement du 20 décembre 2026, sur la copie locale (environnement_local.sql).
-- Chaque ligne affiche « OK » ou s'arrête sur une erreur. Lancer avec psql -v ON_ERROR_STOP=1.
\set QUIET on
create or replace function pg_temp.attendre_refus(sql text, quoi text) returns text language plpgsql as $$
begin
  execute sql;
  raise exception 'ÉCHEC : % aurait dû être refusé', quoi;
exception when others then
  if sqlerrm like 'ÉCHEC%' then raise; end if;
  return 'OK refusé : ' || quoi;
end $$;
grant execute on function pg_temp.attendre_refus(text, text) to public;

-- Jeu de données fictif : un administrateur, un relais actif, une saisie validée et une en attente.
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-00000000000a', 'admin@exemple.org'),
  ('00000000-0000-0000-0000-00000000000b', 'relais@exemple.org');
set session_replication_role = replica; -- préparation : déclencheurs de contrôle suspendus
update public.profils set role = 'admin', actif = true where email = 'admin@exemple.org';
update public.profils set actif = true where email = 'relais@exemple.org';
set session_replication_role = origin;
insert into public.incidents (statut, origine, soumis_par, description) values
  ('valide', 'relais', '00000000-0000-0000-0000-00000000000b', 'validée'),
  ('en_attente', 'relais', '00000000-0000-0000-0000-00000000000b', 'en attente');

-- 1. Inscription : plus de rôle d'administrateur attribué d'office.
set role supabase_auth_admin;
insert into auth.users (id, email) values ('00000000-0000-0000-0000-00000000000c', 'Salamat@Synergiesahel.org');
reset role;
select case when role = 'relais' and not actif then 'OK inscription : relais inactif' else 'ÉCHEC inscription : ' || role end from public.profils where id = '00000000-0000-0000-0000-00000000000c';

-- 2. Visiteur sans compte.
set role anon;
select case when count(*) = 1 then 'OK visiteur : lit la seule saisie validée' else 'ÉCHEC visiteur' end from public.incidents;
select pg_temp.attendre_refus('select prive.est_admin()', 'visiteur appelle prive.est_admin');
select pg_temp.attendre_refus('select * from public.profils', 'visiteur lit les profils');
reset role;

-- 3. Relais actif.
set role authenticated; set test.uid = '00000000-0000-0000-0000-00000000000b';
select case when count(*) = 2 then 'OK relais : voit ses deux saisies' else 'ÉCHEC relais lecture' end from public.incidents;
insert into public.incidents (statut, origine, soumis_par, description) values ('en_attente', 'relais', '00000000-0000-0000-0000-00000000000b', 'nouvelle');
select 'OK relais : nouvelle saisie enregistrée';
update public.incidents set description = 'corrigée' where description = 'en attente';
select 'OK relais : corrige sa saisie en attente';
update public.profils set nom = 'Relais fictif' where id = '00000000-0000-0000-0000-00000000000b';
select 'OK relais : met à jour son nom';
select pg_temp.attendre_refus($q$update public.incidents set valide_par = '00000000-0000-0000-0000-00000000000b', valide_le = now() where description = 'corrigée'$q$, 'relais remplit valide_par');
select pg_temp.attendre_refus($q$update public.incidents set statut = 'valide' where description = 'corrigée'$q$, 'relais valide sa saisie');
select pg_temp.attendre_refus($q$update public.profils set role = 'admin' where id = '00000000-0000-0000-0000-00000000000b'$q$, 'relais se nomme administrateur');
select pg_temp.attendre_refus($q$insert into public.profils (id, email) values ('00000000-0000-0000-0000-0000000000ff', 'x@exemple.org')$q$, 'relais crée un profil');
select pg_temp.attendre_refus('truncate public.incidents', 'relais vide la table incidents');
select pg_temp.attendre_refus('select prive.creer_profil()', 'relais appelle une fonction de déclencheur');
reset role; reset test.uid;

-- 4. Administrateur.
set role authenticated; set test.uid = '00000000-0000-0000-0000-00000000000a';
select case when count(*) = 3 then 'OK admin : voit toutes les saisies' else 'ÉCHEC admin lecture' end from public.incidents;
update public.incidents set statut = 'valide' where description = 'corrigée';
select case when valide_par = '00000000-0000-0000-0000-00000000000a' then 'OK admin : validation tracée' else 'ÉCHEC traçage' end from public.incidents where description = 'corrigée';
update public.profils set role = 'admin', actif = true where id = '00000000-0000-0000-0000-00000000000c';
select 'OK admin : nomme un administrateur depuis l''espace relais';
delete from public.incidents where description = 'nouvelle';
select 'OK admin : supprime une saisie';
reset role; reset test.uid;
