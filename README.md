# Chad Conflict and Violence Tracker : veille des conflits et services VBG

Plateforme C-VIT de Synergie Sahel, publiée sur https://www.cvit.synergiesahel.org par GitHub Pages (branche `main`, dossier racine), sans étape de construction.

- `index.html` : vitrine en un seul fichier. La page `#/radios` cartographie les 33 radios communautaires et associatives relais (liste transmise à Synergie Sahel, sans les contacts nominatifs des responsables).
- `tableau-de-bord/` : tableau de bord public. Il lit les événements validés de la base Supabase (projet `rvsqkczcpqhodvyakppq`, organisation Ikabo).
- `relais/` : espace des relais, qui saisissent les incidents, et de l'administrateur, qui valide les saisies, active les comptes et importe le fichier du CRASH.
- Une saisie de relais n'apparaît dans le tableau de bord qu'après validation par l'administrateur.
- Les chiffres de la page Aperçu (378 événements, 135 localités, 50 acteurs, 383 décès, bilans par province) viennent de l'ancien tableau de bord : les mettre à jour à partir du nouveau une fois le fichier du CRASH importé.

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
- Doublons : chaque saisie porte un identifiant créé sur le téléphone (`uuid_client`). Appliquer la migration `supabase/migrations/20261209_incidents_uuid_client.sql` dans l'éditeur SQL de Supabase. Tant qu'elle ne l'est pas, le formulaire fonctionne quand même et vérifie, avant de renvoyer une saisie, qu'elle n'est pas déjà arrivée.
- Carte : sans réseau, seuls les fonds de carte déjà affichés sur le téléphone apparaissent. Le bouton « Utiliser ma position » (GPS) marche sans réseau.
- Limites : la création du compte et la première connexion demandent du réseau ; les onglets de l'administrateur (validation, comptes, import) aussi. Se déconnecter ne supprime pas les saisies en attente : elles partent à la prochaine connexion du même compte.
- Fichiers : `relais/sw.js` (cache de la page), `relais/manifest.webmanifest` et les icônes `relais/icone-*.png`. Après toute modification de `relais/index.html` ou d'une bibliothèque, changer la valeur `VERSION` en tête de `relais/sw.js` pour que les téléphones prennent la nouvelle version.

## Analyse par IA du tableau de bord

- La section « Analyse par IA » du tableau de bord appelle la fonction Supabase `analyse-ia` (code dans `supabase/functions/analyse-ia/`), qui interroge l'API Claude d'Anthropic.
- La clé de l'API ne figure jamais dans le site : elle se définit comme secret `ANTHROPIC_API_KEY` dans le projet Supabase. Le secret facultatif `CLAUDE_MODEL` choisit le modèle (par défaut `claude-haiku-5-5`).
- Tant que la fonction n'est pas déployée ou que la clé manque, la section reste masquée.
- La fonction recalcule elle-même les chiffres à partir des événements validés et n'envoie à Claude que des totaux (par année, province, thématique et mois), jamais les descriptions ni les sources.
- Garde-fous de dépense : une analyse par sélection gardée six heures en mémoire, 40 appels par heure au plus par instance. Fixer aussi un plafond de dépense sur la clé dans la console Anthropic.
- Rédaction des textes du tableau de bord : des mots courants, pas de terme technique sans explication (« foyer », « réponse »), une notion garde le même nom partout.

## Sécurité

- Avant toute demande de fusion : `python3 outils/verifier_securite.py`. Toute nouvelle source externe (script, police, image, fond de carte, service) doit figurer dans la balise `Content-Security-Policy` de la page, sinon le navigateur la bloque. Marche à suivre dans `SECURITE.md`.
