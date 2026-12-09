-- Collecte hors connexion de l'espace relais : chaque saisie reçoit sur l'appareil un identifiant unique.
-- Si l'envoi est répété (coupure réseau pendant la réponse), la base refuse le doublon et l'appareil considère la saisie comme reçue.
-- Ajout sans effet sur les lignes existantes ni sur les règles d'accès (colonne vide par défaut, non lisible par le public).
alter table public.incidents add column if not exists uuid_client uuid;
create unique index if not exists incidents_uuid_client_unique on public.incidents (uuid_client);
comment on column public.incidents.uuid_client is 'Identifiant créé sur l''appareil du relais au moment de la saisie : une saisie renvoyée deux fois n''est enregistrée qu''une fois.';
