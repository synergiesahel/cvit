-- Retour à l'état d'avant la double authentification (règles de la migration 20261220_durcissement_droits.sql).
-- Les applications d'authentification déjà liées aux comptes restent liées ; l'espace relais continue de demander leur code.
begin;

create or replace function prive.est_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.profils p where p.id = (select auth.uid()) and p.role = 'admin' and p.actif);
$$;

create or replace function prive.est_relais_actif()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.profils p where p.id = (select auth.uid()) and p.actif);
$$;

drop function if exists prive.double_auth_valide(boolean);

commit;
