-- Double authentification (code à 6 chiffres d'une application d'authentification) pour l'espace relais du C-VIT.
-- 20 décembre 2026. À appliquer après accord, une fois en ligne la version de relais/index.html
-- qui contient l'écran du code : sinon un compte qui a activé le code ne peut plus agir dans l'espace relais.
-- Suppose appliquée la migration 20261220_durcissement_droits.sql (pull request n° 49).
-- Ne touche qu'au schéma prive. Les schémas academie et academie_prive ne sont pas modifiés :
-- l'Académie n'appelle aucune fonction du schéma prive et ses règles d'accès ne lisent pas le niveau de connexion.
-- Retour arrière : supabase/retour_arriere/20261220_double_authentification.sql
-- Vérification locale : supabase/tests/test_double_authentification.sql
--
-- Règle (choix du 20 décembre 2026) : la double authentification est au choix pour tous les comptes,
-- administrateurs compris. Un compte qui l'a activée n'agit (droits d'administrateur, saisies) que par
-- une connexion vérifiée par le code (niveau aal2) ; un compte qui ne l'a pas activée garde le mot de passe seul.
-- Pour la rendre obligatoire pour les administrateurs : remplacer false par true dans prive.est_admin
-- ci-dessous et MFA_OBLIGATOIRE_ADMIN par true dans relais/index.html.

begin;

create or replace function prive.double_auth_valide(exigee boolean)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((select auth.jwt()->>'aal'), 'aal1') = 'aal2'
      or (not exigee and not exists (
            select 1 from auth.mfa_factors f
            where f.user_id = (select auth.uid()) and f.status = 'verified'));
$$;
comment on function prive.double_auth_valide(boolean) is
  'Vrai si la connexion en cours est vérifiée par le code (aal2). Si exigee est faux, vrai aussi pour un compte sans double authentification active.';

create or replace function prive.est_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.profils p where p.id = (select auth.uid()) and p.role = 'admin' and p.actif)
     and prive.double_auth_valide(false);
$$;

create or replace function prive.est_relais_actif()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.profils p where p.id = (select auth.uid()) and p.actif)
     and prive.double_auth_valide(false);
$$;

-- La nouvelle fonction n'est appelée que par est_admin et est_relais_actif, jamais directement.
revoke execute on function prive.double_auth_valide(boolean) from public, anon, authenticated;

commit;
