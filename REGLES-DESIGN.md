# Règles de conception du site C-VIT

Document de référence : « Règles de conception du site C-VIT : éviter les traits du vibe coding » (Synergie Sahel, 7 décembre 2026).

- Angles droits pour photos, aplats et tableaux ; rayon de 3 px au plus pour boutons et champs.
- Aucun dégradé, halo, ombre portée, fondu en masque ni flou d'arrière-plan.
- Motion design autorisé depuis décembre 2026, façon Acasus et sans excès : vague de points animée dans le héros (reprise de la matrice du logo), apparitions au défilement (fondu et léger glissement, aplats qui se découvrent, photos qui se resserrent), compteurs sur les chiffres clés, flèches qui avancent au survol. Durées de 0,6 à 1,6 s, courbe douce, jamais de rebond. Tout s'arrête si l'utilisateur a demandé moins d'animations (prefers-reduced-motion).
- Palette fermée : marine #0E2A47, paliers #3D5878, #C9D3DF, #EBEFF4, encre #14202E, acier #4F5B69, vermillon #C8321F réservé aux incidents.
- Titres d'action de type conseil : une phrase qui énonce le constat de la section, chiffrée, sans point final ni mot mis en valeur pour l'effet ; interlettrage minimal de −0,02 em.
- Pas de rangée de trois tuiles égales : chiffres clés en paliers (classe `tiers`) ou dans une phrase.
- Blocs coupés photo et aplat (classe `splitblock`) : un seul lien, jamais deux blocs foncés à la suite.
- Blocs de transition : chaque page se termine par un bloc qui mène à la page suivante du menu (Aperçu, Veille, Impact, Tableau de bord, Prise en charge, Prévention, Radios, Vigie, News, Contact, puis retour à Impact). Le libellé est le nom de la page d'arrivée, le titre reprend son constat, et la photo est celle de son en-tête : au clic, cette photo glisse et devient l'en-tête de la page d'arrivée.
- Passage d'une page à l'autre : fondu court de l'ancienne page, la nouvelle monte légèrement (API View Transitions, sans effet sur les navigateurs qui ne la gèrent pas). Titres de page et de bloc : les mots montent un à un derrière un cache.
- Un seul appel à l'action par écran ; chaque chiffre porte sa source et sa période.
- Motions (dossier `motions/`) : onze images SVG animées, sans script, fournies par Synergie Sahel. Elles se posent avec la classe `motion` et l'attribut `data-src` : la source est chargée quand l'image entre dans l'écran, pour que l'animation se joue devant le lecteur. Sept ont une variante téléphone (suffixe `-mobile`), choisie sous 820 px. Emplacements : 1 en-tête de l'Aperçu ; 4 et 5 Aperçu (couverture, citation) ; 6 et 10 Veille ; 2 et 3 Impact ; 7 Tableau de bord ; 9 News ; 8 Contact ; 11 avant le pied de page. Les chiffres inscrits dans les motions 2, 3 et 6 sont à régénérer quand la série change.
- Rythme des blocs : sur un écran d'ordinateur, un bloc d'habillage (photo d'en-tête, bloc de transition, motion d'ambiance, bandeau de fin) ne dépasse pas la moitié de la hauteur de l'écran. Une liste de plus d'un écran et demi se replie avec un bouton « Afficher… » (annuaire des radios, actualités).
- Durée des transitions : un changement de page et l'apparition d'un bloc se déroulent sur deux secondes environ, du premier mouvement au dernier mot du titre. Cette règle remplace les durées plus courtes indiquées plus haut.
- Défilé de l'Aperçu (classe `defile`) : une photo par page du site, qui glisse de la gauche vers la droite toutes les six secondes, avec le nom de la page, son constat et un seul lien. La photo est celle de l'en-tête de la page d'arrivée. Le défilement s'arrête au survol, au clavier et par le bouton pause ; il ne démarre pas si le visiteur a demandé moins d'animations.
