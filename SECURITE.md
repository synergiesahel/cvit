# Sécurité du site C-VIT

État au 11 décembre 2026 (audit et tests d'intrusion du 11 décembre). Le site est statique (GitHub Pages) ; les comptes et les données sont dans Supabase.

## Mesures en place dans le code

- HTTPS toujours : toute page ouverte en http est renvoyée vers sa version chiffrée par un court script en tête de page, et la politique de contenu impose le https aux ressources chargées. À compléter par la case « Enforce HTTPS » dans les réglages GitHub Pages.
- Politique de sécurité du contenu (balise `Content-Security-Policy`) sur les trois pages : seuls le site, jsDelivr, Google Fonts, Wikimedia, les fonds de carte et le projet Supabase sont autorisés. Toute nouvelle source externe doit être ajoutée à cette balise, sinon le navigateur la bloque.
- Bibliothèques externes figées à une version exacte et contrôlées par empreinte (`integrity`) : supabase-js 2.120.0, Leaflet 1.9.4, SheetJS 0.18.5. Pour changer de version, recalculer l'empreinte : `openssl dgst -sha384 -binary fichier | openssl base64 -A`.
- Une adresse saisie par un relais ne devient un lien que si elle commence par `http://` ou `https://` (fonction `lien`), sur le tableau de bord comme dans l'espace relais.
- Tout texte venu de la base passe par `esc` avant d'être affiché.
- L'espace relais refuse de s'afficher dans le cadre d'un autre site.
- Exports CSV du tableau de bord : une cellule qui commence par `=`, `+`, `-`, `@` ou une tabulation (hors nombre) est précédée d'une apostrophe, pour qu'un texte saisi par un relais ne s'exécute pas comme une formule dans Excel (11 décembre 2026).
- Aucune clé secrète dans le dépôt : la clé Supabase visible est la clé publique, protégée par les règles de la base.

## Ajouter une source externe sans rien casser

1. Ajouter son adresse à la balise `Content-Security-Policy` de la page concernée, dans la bonne règle (`script-src`, `style-src`, `img-src`, `connect-src`, `font-src`, `frame-src` ou `media-src` pour le flux audio de Vigie).
2. Pour un script ou une feuille de style : figer la version exacte et ajouter l'empreinte `integrity`.
3. Lancer `python3 outils/verifier_securite.py`. Le même contrôle tourne sur GitHub à chaque demande de fusion (`.github/workflows/securite.yml`) et la signale en échec si une source manque.
4. En cas d'oubli malgré tout, la console du navigateur affiche « [C-VIT sécurité] Source bloquée » avec l'adresse et la règle en cause.

## Mesures en place dans la base (vérifiées, non modifiées)

- Règles d'accès par ligne actives sur `incidents` et `profils`.
- Le public ne lit que les événements validés, et seulement les colonnes publiques.
- Un relais ne saisit que s'il est activé, toujours « en attente », et ne modifie que ses saisies en attente.
- Seul l'administrateur valide, rejette, active un compte ou change un rôle (déclencheurs `proteger_profil` et `tracer_validation`).
- Contrainte `incidents_url_http` (9 décembre 2026, validée sur toutes les lignes) : `incidents.url` n'accepte que des adresses http ou https. Les 32 références de fiches de collecte qui s'y trouvaient sont passées dans la colonne `reference_source`, affichée dans l'espace relais ; l'import du CRASH y range aussi les références non web (migration `supabase/migrations/20261209_incidents_url_http.sql`).
- Index unique sur `incidents.uuid_client` : une saisie hors connexion renvoyée deux fois n'est enregistrée qu'une fois.
- GitHub : branche `main` protégée (fusion par demande, contrôle `verifier` obligatoire), détection des secrets active.

## Tests d'intrusion du 11 décembre 2026 (clé publique, sans compte)

- Lecture des saisies non validées, des colonnes internes (`soumis_par`, `motif_rejet`, `statut`) et de la table `profils` : refusée.
- Écriture dans `incidents` : refusée. Schéma `academie` : refusé. Liste des tables (OpenAPI) : refusée. GraphQL : désactivé. Stockage : aucun espace de fichiers.
- Seuls les 400 événements validés et leurs colonnes publiques sont lisibles, comme prévu.
- Pages : tout texte venu de la base passe par `esc`, aucune fonction `eval`, liens limités à http et https. http renvoie vers https sur www.cvit.synergiesahel.org.

## Points ouverts relevés par l'audit

- Critique : l'inscription est ouverte et l'adresse n'est pas confirmée (« Confirm email » désactivé). L'Académie, qui partage ce projet Supabase, reconnaît ses membres par leur adresse : quelqu'un qui connaît l'adresse d'un membre sans compte peut créer ce compte et entrer dans l'Académie à sa place. Correctif : activer « Confirm email » dans Supabase (Authentication, Sign In / Providers, Email).
- La fonction `prive.creer_profil` nomme administrateur toute inscription avec salamat@synergiesahel.org : à retirer (migration `supabase/migrations/20261211_durcissement_droits.sql`, à appliquer).
- Droits inutiles à retirer (TRUNCATE sur les tables, exécution des fonctions internes par les visiteurs) : même migration.
- Aucun administrateur n'a activé la double authentification.
- L'adresse sans www (cvit.synergiesahel.org) ne s'ouvre pas : ajouter l'enregistrement DNS qui la renvoie vers GitHub Pages.

## À faire hors du code

- Supabase, Authentification : activer la protection contre les mots de passe compromis.
- GitHub : activer le blocage des secrets à l'envoi (Settings, Code security, Push protection) ; non modifiable par l'API depuis l'outil utilisé.
- Limite de GitHub Pages : pas d'en-têtes HTTP (HSTS, X-Frame-Options). Pour les obtenir, placer le site derrière un service comme Cloudflare.
