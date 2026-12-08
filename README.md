# Chad Conflict and Violence Tracker : veille des conflits et services VBG

Plateforme de Synergie Sahel, anciennement nommée Synex, publiée sur https://www.cvit.synergiesahel.org (anciennement www.synex.synergiesahel.org) par GitHub Pages (branche `main`, dossier racine), sans étape de construction.

- `index.html` : vitrine en un seul fichier. La page `#/radios` cartographie les 33 radios communautaires et associatives relais (liste transmise à Synergie Sahel, sans les contacts nominatifs des responsables).
- `tableau-de-bord/` : tableau de bord public. Il lit les événements validés de la base Supabase (projet `synex`, organisation Ikabo).
- `relais/` : espace des relais, qui saisissent les incidents, et de l'administrateur, qui valide les saisies, active les comptes et importe le fichier du CRASH.
- Une saisie de relais n'apparaît dans le tableau de bord qu'après validation par l'administrateur.
- Les chiffres de la page Aperçu (378 événements, 135 localités, 50 acteurs, 383 décès, bilans par province) viennent de l'ancien tableau de bord : les mettre à jour à partir du nouveau une fois le fichier du CRASH importé.

## Couverture

- Données actuelles : Logone Oriental, Mandoul et Moyen-Chari (mai 2021 à février 2026).
- À partir de 2027 : les 23 provinces du Tchad. Mettre à jour la page Impact, le bloc de couverture du tableau de bord et les paliers de l'Aperçu quand les données nationales arrivent.
