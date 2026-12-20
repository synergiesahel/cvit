-- Double authentification (code à 6 chiffres d'une application d'authentification) pour l'espace relais du C-VIT.
-- 20 décembre 2026. À appliquer après accord, et seulement une fois en ligne la version de relais/index.html
-- qui contient l'écran d'activation : sinon les administrateurs perdent leurs droits sans moyen de les retrouver.
-- Suppose appliquée la migration 20261220_durcissement_droits.sql (pull request n° 49).
-- Ne touche qu'au schéma prive. Les schémas academie et academie_prive ne sont pas modifiés :
-- l'Académie n'appelle aucune fonction du schéma prive et ses règles d'accès ne lisent pas le niveau de connexion.
-- Retour arrière : supabase/retour_arriere/20261220_double_authentification.sql
-- Vérification locale : supabase/tests/test_double_authentification.sql
--
-- Règle :
--   - administrateur : ses droits ne valent que pour une connexion vérifiée par le code (niveau aal2) ;
--   - relais : la double authentification est au choix ; quand il l'a activée, ses saisies ne passent
--     que par une connexion vérifiée par le code.
-- Pour la rendre facultative aussi pour les administrateurs : remplacer true par false dans prive.est_admin
-- ci-dessous et MFA_OBLIGATOIRE_ADMIN par false dans relais/index.html.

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
     and prive.double_auth_valide(true);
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
