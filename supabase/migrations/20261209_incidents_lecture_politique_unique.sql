-- À appliquer (non encore appliquée au 9 décembre 2026) : mêmes droits de lecture, une seule règle par rôle au lieu de trois.
drop policy "incidents : l'admin voit tout" on public.incidents;
drop policy "incidents : le relais voit ses saisies" on public.incidents;
drop policy "incidents : lecture publique des données validées" on public.incidents;
create policy "incidents : lecture publique des données validées" on public.incidents for select to anon using (statut = 'valide');
create policy "incidents : lecture par les comptes connectés" on public.incidents for select to authenticated
  using (statut = 'valide' or soumis_par = (select auth.uid()) or (select prive.est_admin()));
