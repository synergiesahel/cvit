# Sécurité du site C-VIT

État au 9 décembre 2026. Le site est statique (GitHub Pages) ; les comptes et les données sont dans Supabase.

## Mesures en place dans le code

- HTTPS toujours : toute page ouverte en http est renvoyée vers sa version chiffrée par un court script en tête de page, et la politique de contenu impose le https aux ressources chargées. À compléter par la case « Enforce HTTPS » dans les réglages GitHub Pages.
- Politique de sécurité du contenu (balise `Content-Security-Policy`) sur les trois pages : seuls le site, jsDelivr, Google Fonts, Wikimedia, les fonds de carte et le projet Supabase sont autorisés. Toute nouvelle source externe doit être ajoutée à cette balise, sinon le navigateur la bloque.
- Bibliothèques externes figées à une version exacte et contrôlées par empreinte (`integrity`) : supabase-js 2.120.0, Leaflet 1.9.4, SheetJS 0.18.5. Pour changer de version, recalculer l'empreinte : `openssl dgst -sha384 -binary fichier | openssl base64 -A`.
- Une adresse saisie par un relais ne devient un lien que si elle commence par `http://` ou `https://` (fonction `lien`), sur le tableau de bord comme dans l'espace relais.
- Tout texte venu de la base passe par `esc` avant d'être affiché.
- L'espace relais refuse de s'afficher dans le cadre d'un autre site.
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

## À faire hors du code

- Supabase, Authentification : activer la protection contre les mots de passe compromis.
- Base : contrainte sur `incidents.url`, à appliquer aux nouvelles lignes :
  `alter table public.incidents add constraint incidents_url_http check (url is null or url = '' or url ~* '^https?://') not valid;`
- GitHub : protéger la branche `main` (fusion par demande uniquement) et activer la détection de secrets.
- Limite de GitHub Pages : pas d'en-têtes HTTP (HSTS, X-Frame-Options). Pour les obtenir, placer le site derrière un service comme Cloudflare.
