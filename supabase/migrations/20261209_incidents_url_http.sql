-- Le champ url ne garde que des adresses web ; les références non web (fiches de collecte, bulletins) passent dans reference_source.
alter table public.incidents add column if not exists reference_source text;
comment on column public.incidents.reference_source is 'Référence non web de la source (fiche de collecte, bulletin) ; le champ url ne garde que des adresses http ou https.';
update public.incidents set reference_source = url, url = null where url is not null and url <> '' and url !~* '^https?://';
alter table public.incidents add constraint incidents_url_http check (url is null or url = '' or url ~* '^https?://');
