# SOLSTICE — Arbres de choix narratifs (G7) · v1.0 (à valider)

## Philosophie des choix

1. **Aucun choix ne ferme de contenu** — ils re-colorent le récit (le jeu se rejoue pour voir les variantes, cf. système de récompenses).
2. **2 grands choix d'équipage + 1 choix moral par moitié du jeu** : le joueur sent que la fin lui appartient.
3. Chaque choix est **planté avant d'être proposé** (foreshadowing) : on ne demande jamais au joueur de choisir sur information cachée.
4. Les choix changent : des dialogues, 1 scène, et **la couleur de la fin** — jamais la difficulté.

---

## C1 · Le Secret d'Aëlle — *Partie 4*

**Planté** : les archives de Sillage-Doux (Partie 3) montrent que la famille céleste a signé l'édit d'extinction. Arrivé au palais d'Aëlle, on trouve le sceau original — son nom de petite fille en bas.

```
Sceau découvert
│
├─ A — « Garder le secret » (protéger Aëlle)
│    ├→ Aëlle devient alliée intime (bonus dialogue Partie 5 : elle avoue qu'elle SAIT que tu sais)
│    ├→ Scène Partie 5 : elle réclame elle-même la révélation publique — renversement
│    └→ Fin : elle abdique en souriant — « C'était à moi de le faire. Merci de m'avoir laissée choisir. »
│
└─ B — « Révéler la vérité au peuple céleste »
     ├→ Scène de procès volant sur la place — le peuple juge Aëlle, tu témoignes
     ├→ Aëlle s'éloigne (retient 1 dialogue de la Partie 5)
     └→ Fin : elle reste princesse, mais le lien est froid — « Tu as eu raison. C'est ça qui est insupportable. »
```

## C2 · Le Compagnon du Ciel — *Partie 4 (choix d'équipage)*

Un seul embarque. Les deux autres restent aux îles et envoient des **lettres** (visible au refuge, Partie 5).

| Choix | Kit de combat | Écho Partie 5 | Variation de fin |
|---|---|---|---|
| **Le Chevalier sans Ombre** | Tank : Provocation + parade | Il apprend à Luce à **tenir la garde sous l'éclipse** (boss final : -20% dégâts subis phase 1) | Dans la foule du générique, il tient la porte du Soleil |
| **La Plumée Zéphyrine** | Vitesse : 2 actions/tour (1 dépl. + 1 action) | Elle cartographie le vent lunaire (déblocage **raccourci** vers le Centre de la lune) | Elle danse sur la mer de nuages au générique |
| **L'Horloger des Nuées** | Support : bouton « Tour » (rejoue une action alliée) | Il répare la porte des Centres → **scène bonus** : la première chanson du monde | Il note l'heure exacte de la fin dans son carnet |

## C3 · La Recrue Lunaire — *Partie 5 (choix de race)*

**Planté** : la Fresque III (Partie 1) + les cartes rayées (Partie 2) préparent la question : qui s'est levé contre qui, mille ans plus tôt ?

```
Le choix des races
│
├─ SÉLUNE (Cendrée, archiviste, la gentille)
│    ├→ Kit : « Mémoire » — soigne ET ressuscite une fois par combat
│    ├→ Débloque les ARCHIVES COMPLÈTES : la toile de foreshadowing se re-lit en jeu
│    │   (chaque élément planté est pointé, joué, expliqué — le « moment cathédrale » du récit)
│    └→ Fin A renforcée : c'est elle qui lit le dernier nom gravé — le tien
│
└─ KAËL (Irradié, fils du Comte Éclipse, l'ennemi-possible)
     ├→ Kit : « Héritage » — dégâts massifs, mais se blesse (le pouvoir des siens)
     ├→ Il tente de te trahir à mi-partie… puis choisit ton camp (scène clé)
     ├→ Boss final : kaël peut appeler son père — **le combat change** (Éclipse refuse de le frapper)
     └→ Fin B renforcée : le Comte Éclipse, vaincu, ne se rend pas à Luce — à son fils
```

## C4 · Le Choix du Cœur — *Finale, après le boss*

Le Comte Éclipse est vaincu au Cœur Solaire. Les deux Cœurs (terre/soleil) sont réunis devant toi. La lumière jumelle attend une décision.

```
Le Cœur réuni
│
├─ A — « RENDRE » (fin canon — Le Solstice)
│    ├→ Luce rend sa lumière au Cœur ; les jumeaux redeviennent un seul astre
│    ├→ Le monde remonte : le Creux voit le ciel pour la première fois
│    └→ Dernier plan : la fresque de la Partie 1 — les deux étoiles, désormais réunies
│
├─ B — « SÉPARER » (fin secondaire — L'Éclipse Éternelle)
│    ├→ Luce juge que le monde n'est pas prêt : les Cœurs restent séparés, mais ENDORMIS — plus de Siècle
│    ├→ Brak : « … T'as recreusé le trou. » — Pix dit « pouf » tout bas
│    └→ Le Comte, libéré de sa fonction, devient un vieil homme qui regarde la mer — épilogue amer-doux
│
└─ C — « DEVENIR » (fin secrète — Les Deux Étoiles) ★
     Condition : les 3 fresques lues + archives complètes (choix Sélune)
     + Aëlle alliée (choix C1-A) + Thalassa réveillée
     ├→ Luce comprend : la cicatrice orange n'est pas une marque, c'est une SIGNATURE
     ├→ Elle ne rend pas la lumière : elle devient le pont — les deux Cœurs passent PAR elle
     └→ Épilogue : un nouveau monde où les princesses règnent sur trois royaumes réunis…
         et une lanterne orange accrochée au-dessus du village du Creux, qui ne s'éteint jamais
```

## Matrice de conséquences (résumé de production)

| Choix | Scènes modifiées | Dialogues modifiés | Fins touchées | Données de jeu |
|---|---|---|---|---|
| C1 (Aëlle) | 1 (procès OU confession) | ~14 répliques | A, C | flag `aelle_alliee` |
| C2 (compagnon ciel) | 2 (lettres + scène Partie 5) | ~10 répliques | teinte A | kit de combat + flag |
| C3 (recrue lunaire) | 2 (archives OU trahison) | ~18 répliques | A/B/C | kit + flag `archives` |
| C4 (final) | 3 épilogues distincts | ~30 répliques | A/B/C | fins comptabilisées pour les récompenses |

**Volume total estimé** : ~120 répliques variantes, 8 scènes spéciales, 3 épilogues — intégré au budget narratif de la production (rien à ajouter après coup).

## Anti-régret

- Un **autel de remords** existe dans chaque royaume : permet de re-vivre UN choix majeur une fois par partie (diégétique : « la flamme rejoue le souvenir ») — le joueur peut changer d'avis, mais une seule fois.
- Les 4 choix sont listés dans le Refuge après la fin (« Votre traversée ») — invite naturelle au replay (qui nourrit le système de skins).
