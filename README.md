# Chad Conflict and Violence Tracker : veille des conflits et services VBG

Plateforme C-VIT de Synergie Sahel, publiée sur https://www.cvit.synergiesahel.org par GitHub Pages (branche `main`, dossier racine), sans étape de construction.

- `index.html` : vitrine en un seul fichier. La page `#/radios` cartographie les 33 radios communautaires et associatives relais (liste transmise à Synergie Sahel, sans les contacts nominatifs des responsables).
- `#/vigie` : page de Vigie, la web radio du C-VIT (bandeau des derniers événements validés lus dans la base, lecteur du direct, grille, émissions régionales, banque de programmes à écouter et télécharger, règles « ne pas nuire »). Données et réglages dans `vigie/vigie.json`, marche à suivre dans `vigie/LISEZMOI.md`. Un lecteur réduit reste en bas de l'écran quand on change de page pendant l'écoute.
- `tableau-de-bord/` : tableau de bord public. Il lit les événements validés de la base Supabase (projet `rvsqkczcpqhodvyakppq`, organisation Ikabo).
- `relais/` : espace des relais, qui saisissent les incidents, et de l'administrateur, qui valide les saisies, active les comptes et importe le fichier du CRASH.
- Une saisie de relais n'apparaît dans le tableau de bord qu'après validation par l'administrateur.
- Les chiffres de la page Aperçu (400 événements, 50 acteurs, 385 décès) et ceux de la page Impact (220 événements et 293 décès liés aux conflits entre éleveurs et agriculteurs) ont été vérifiés contre la base le 9 décembre 2026. Les motions 2, 3 et 6 portent aussi ces chiffres.

## Couverture et collecte

- Le site est national : il présente la veille sur les 23 provinces du Tchad.
- À partir du 1er janvier 2027 : données collectées par le C-VIT, par son réseau de relais, avec validation par l'administrateur.
- Série historique : Logone Oriental, Mandoul et Moyen-Chari (mai 2021 à février 2026), collectée par le CRASH.
- Les analyses de la page Impact et les chiffres de l'Aperçu portent encore sur la série historique : les étendre aux 23 provinces quand les données de 2027 sont validées.

## Collecte hors connexion (espace relais)

Le formulaire de l'espace relais marche comme un lien Kobo ouvert dans Chrome : il s'ouvre et enregistre les saisies sans réseau, puis les envoie quand la connexion revient.

- Lien à diffuser aux relais : https://www.cvit.synergiesahel.org/relais/
- Première fois, avec du réseau : le relais ouvre le lien dans Chrome et se connecte. La page, ses scripts et son compte sont alors gardés sur le téléphone. Chrome propose « Installer sur cet appareil » (ou menu ⋮, « Ajouter à l'écran d'accueil ») : l'icône C-VIT Relais ouvre ensuite le formulaire en plein écran.
- Sans réseau : chaque saisie validée par le formulaire est rangée dans la boîte d'envoi du téléphone (IndexedDB). Le bandeau et l'onglet « Mes saisies » indiquent combien de saisies attendent.
- Au retour du réseau : la boîte se vide seule (retour de la connexion, toutes les minutes, à la réouverture de la page, synchronisation en arrière-plan de Chrome) ; le bouton « Envoyer maintenant » force l'envoi.
- Une saisie refusée par la base reste sur le téléphone avec le motif du refus, pour être corrigée puis renvoyée.
- Doublons : chaque saisie porte un identifiant créé sur le téléphone (`uuid_client`). La migration `supabase/migrations/20261209_incidents_uuid_client.sql` est appliquée depuis le 9 décembre 2026 (index unique). Sur une base sans cette colonne, le formulaire vérifie avant tout renvoi que la saisie n'est pas déjà arrivée.
- Carte : sans réseau, seuls les fonds de carte déjà affichés sur le téléphone apparaissent. Le bouton « Utiliser ma position » (GPS) marche sans réseau.
- Limites : la création du compte et la première connexion demandent du réseau ; les onglets de l'administrateur (validation, comptes, import) aussi. Se déconnecter ne supprime pas les saisies en attente : elles partent à la prochaine connexion du même compte.
- Fichiers : `relais/sw.js` (cache de la page), `relais/manifest.webmanifest` et les icônes `relais/icone-*.png`. Après toute modification de `relais/index.html` ou d'une bibliothèque, changer la valeur `VERSION` en tête de `relais/sw.js` pour que les téléphones prennent la nouvelle version.

## Double authentification (espace relais)

- Code à 6 chiffres d'une application d'authentification gratuite (Google Authenticator, Microsoft Authenticator…). Service inclus dans l'offre gratuite de Supabase ; aucun SMS.
- Administrateurs : obligatoire. À la première connexion après la mise en ligne, l'espace affiche un code à scanner ; les onglets d'administration s'ouvrent une fois le premier code accepté. La base refuse les droits d'administrateur à une connexion qui n'a pas donné le code (`prive.est_admin`, migration `supabase/migrations/20261220_double_authentification.sql`).
- Relais : au choix, onglet « Sécurité du compte ». Un relais qui l'a activée ne peut envoyer de saisie qu'après avoir donné le code. Le formulaire reste utilisable hors connexion sur un téléphone déjà connecté.
- Onglet « Sécurité du compte » : état, changement de téléphone (le nouveau remplace l'ancien dès son premier code), désactivation pour les relais.
- Mot de passe oublié : un compte protégé donne aussi son code avant d'enregistrer le nouveau mot de passe (exigence de Supabase).
- Téléphone perdu sans la clé notée à l'activation : le gestionnaire du projet Supabase retire l'appareil du compte (Authentication, Users, le compte, facteurs MFA), puis la personne l'active de nouveau.
- Ordre de mise en ligne : publier d'abord `relais/index.html`, appliquer la migration ensuite. Pour rendre la double authentification facultative aussi pour les administrateurs : `true` devient `false` dans `prive.est_admin` et `MFA_OBLIGATOIRE_ADMIN` devient `false` dans `relais/index.html`.
- Essais : `supabase/tests/test_double_authentification.sql` (copie locale de la base, sans données réelles).

## Analyse par IA du tableau de bord

- La section « Analyse par IA » du tableau de bord appelle la fonction Supabase `analyse-ia` (code dans `supabase/functions/analyse-ia/`), qui interroge l'API Claude d'Anthropic.
- La clé de l'API ne figure jamais dans le site : elle se définit comme secret `ANTHROPIC_API_KEY` dans le projet Supabase. Le secret facultatif `CLAUDE_MODEL` choisit le modèle (par défaut `claude-haiku-5-5`).
- Tant que la fonction n'est pas déployée ou que la clé manque, la section reste masquée.
- La fonction recalcule elle-même les chiffres à partir des événements validés et n'envoie à Claude que des totaux (par année, province, thématique et mois), jamais les descriptions ni les sources.
- Garde-fous de dépense : une analyse par sélection gardée six heures en mémoire, 40 appels par heure au plus par instance. Fixer aussi un plafond de dépense sur la clé dans la console Anthropic.
- Rédaction des textes du tableau de bord : des mots courants, pas de terme technique sans explication (« foyer », « réponse »), une notion garde le même nom partout.

## Sécurité

- Avant toute demande de fusion : `python3 outils/verifier_securite.py`. Toute nouvelle source externe (script, police, image, fond de carte, service) doit figurer dans la balise `Content-Security-Policy` de la page, sinon le navigateur la bloque. Marche à suivre dans `SECURITE.md`.
