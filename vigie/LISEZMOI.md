# Vigie, la web radio du C-VIT

La page `#/vigie` du site lit `vigie.json` à chaque visite. Aucune étape de construction.

## Ouvrir le direct

1. Choisir l'hébergeur du flux (serveur Icecast ou service de diffusion en ligne) et récupérer l'adresse **https** du flux.
2. La coller dans `flux`.
3. Ajouter l'hôte du flux à la règle `media-src` de la balise `Content-Security-Policy` d'`index.html`, par exemple `media-src 'self' https://flux.exemple.org`, sinon le navigateur bloque l'écoute.
4. Lancer `python3 outils/verifier_securite.py`.

Tant que `flux` est vide, le lecteur affiche « Hors antenne » et la grille reste consultable.

## Fil défilant et fiches de la veille

Le bandeau « Derniers événements validés » et les cinq fiches sous la une lisent la table `incidents` de la base du C-VIT, en lecture seule, avec la clé publique déjà utilisée par le tableau de bord. La base ne renvoie que les incidents validés. La page n'affiche ni la localité ni la description : elle s'arrête au département.

- Les fiches voisines de même nature et du même département sont regroupées en une seule entrée, avec la période et le nombre d'événements.
- La règle `connect-src` de la balise `Content-Security-Policy` d'`index.html` autorise l'adresse de la base. Si le projet change, modifier `BASE` et `CLE` dans le script de Vigie et cette règle.
- Si la base ne répond pas, le bandeau reste masqué et les fiches renvoient au tableau de bord.

Les horaires et les langues des trois cartes d'émissions régionales sont écrits dans `index.html` : les corriger en même temps que `grille` dans `vigie.json`.

## Vérifier le lecteur en mode essai

L'adresse `https://www.cvit.synergiesahel.org/?vigie=essai#/vigie` ouvre la page avec `essai.json` à la place de `vigie.json` : un direct simulé qui tourne en boucle et trois programmes d'essai. Les quatre fichiers `vigie/audio/essai-*.mp3` sont des indicatifs et des notes de synthèse, sans voix. Un bandeau jaune signale le mode essai. La page publique, sans ce paramètre, n'est pas modifiée.

## Transitions animées

Sept bandes animées séparent les sections de la page (`motions/v1` à `v8`). Le fichier « a » va du blanc vers le gris, le fichier « b » du gris vers le blanc. Quatre fonds animés habillent les en-têtes de section : `s4-signal` (veille), `s2-egaliseur` (émissions), `s6-relais` (boucle d'information) et `s7-frequence` (bandeau bleu nuit de l'écoute). Le texte tient la gauche, le mouvement la droite ; sous 900 px de large, seuls le bandeau bleu nuit et son fond restent. Les fonds `s1`, `s3`, `s5`, `s8` et les transitions `v4`, `v6`, `v7`, `v9` sont dans le dossier `motions/` mais ne sont pas posés sur la page.

Les blocs de couleur entrent par un balayage : les trois sections grises et le bandeau bleu nuit portent la classe `vg-volet`, qui fait passer un volet bleu nuit puis un volet bleu clair avant de montrer le contenu. Les quatre étapes de la boucle d'information sont des blocs du bleu nuit au gris, dévoilés l'un après l'autre (`vg-volet-suite`). Rien ne bouge si le visiteur a demandé moins d'animations.

## Langues

Vigie démarre en cinq langues : le français et l'arabe tchadien pour les journaux, le magazine et le débat ; le kanembou, le zaghawa et le ngambaye pour les émissions régionales et les messages de prévention. Pour ajouter une langue, l'écrire dans le champ `langues` de la tranche concernée de `vigie.json`, l'ajouter à la liste déroulante « Langue » de la banque de programmes dans `index.html`, puis corriger les titres qui comptent les langues.

## Publier un programme

Déposer le fichier audio (MP3, 64 kbit/s mono suffit pour la voix) dans `vigie/audio/`, puis ajouter une entrée à `programmes` :

```json
{
  "titre": "Journal de la veille du 2 avril",
  "genre": "Journal",
  "langue": "arabe tchadien",
  "date": "2027-04-02",
  "duree": "12 min",
  "province": "Lac",
  "resume": "Une phrase sur le contenu, sans nom de victime ni de témoin.",
  "fichier": "vigie/audio/2027-04-02-journal-ar.mp3"
}
```

Genres reconnus par les filtres : `Journal`, `Magazine`, `Émission`, `Débat`, `Spot`, `Alerte`, `Podcast`. Les programmes s'affichent du plus récent au plus ancien.

## Règles « ne pas nuire » avant toute publication

- Aucune survivante de VBG, aucun témoin et aucun relais nommé ou reconnaissable.
- Une localité exposée n'est citée qu'après accord du comité éditorial.
- Un incident n'est diffusé qu'après confirmation par deux sources ou validation de l'administrateur.
- Aucune communauté, ethnie ou religion désignée comme responsable.
