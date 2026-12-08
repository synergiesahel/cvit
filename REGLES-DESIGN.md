# Règles de conception du site C-VIT

Document de référence : « Règles de conception du site C-VIT : éviter les traits du vibe coding » (Synergie Sahel, 7 décembre 2026).

- Angles droits pour photos, aplats et tableaux ; rayon de 3 px au plus pour boutons et champs.
- Aucun dégradé, halo, ombre portée, fondu en masque ni flou d'arrière-plan.
- Motion design autorisé depuis décembre 2026, façon Acasus et sans excès : vague de points animée dans le héros (reprise de la matrice du logo), apparitions au défilement (fondu et léger glissement, aplats qui se découvrent, photos qui se resserrent), compteurs sur les chiffres clés, flèches qui avancent au survol. Durées de 0,6 à 1,6 s, courbe douce, jamais de rebond. Tout s'arrête si l'utilisateur a demandé moins d'animations (prefers-reduced-motion).
- Palette fermée : marine #0E2A47, paliers #3D5878, #C9D3DF, #EBEFF4, encre #14202E, acier #4F5B69, vermillon #C8321F réservé aux incidents.
- Titres d'action de type conseil : une phrase qui énonce le constat de la section, chiffrée, sans point final ni mot mis en valeur pour l'effet ; interlettrage minimal de −0,02 em.
- Pas de rangée de trois tuiles égales : chiffres clés en paliers (classe `tiers`) ou dans une phrase.
- Blocs coupés photo et aplat (classe `splitblock`) : un seul lien, jamais deux blocs foncés à la suite.
- Un seul appel à l'action par écran ; chaque chiffre porte sa source et sa période.
