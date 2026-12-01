# 📒 PROGRESSION — SOLSTICE

Journal d'avancement et des validations. **Rien n'avance sans validation explicite.**

| Date | Étape | Livrable | Statut | Validation |
|---|---|---|---|---|
| Livraison 1 | G1 · Bible narrative | `docs/HISTOIRE.md` + `pdf/SOLSTICE_1_HISTOIRE.pdf` | ✅ **Validé par l'utilisateur** | « Pour l'instant tout ok » |
| Livraison 1 | G2 · Game design | `docs/GDD.md` + `pdf/SOLSTICE_2_GDD.pdf` | ✅ **Validé par l'utilisateur** | idem |
| Livraison 1 | G3 · Récompenses | `docs/RECOMPENSES.md` + `pdf/SOLSTICE_3_RECOMPENSES.pdf` | ✅ **Validé par l'utilisateur** | idem |
| Livraison 1 | G4 · Prototype Partie 1 | `index.html` + `game.js` (jouable) | ✅ **Validé par l'utilisateur** | idem — modifiable à tout moment |
| Livraison 1 | Tests automatiques | syntaxe, collisions, chaînage, sauvegarde | ✅ Passés | — |
| Livraison 2 | G5 · Direction artistique | `docs/DA.md` + **`boards.html`** (planches visuelles) + PDF | ✅ **Validé par l'utilisateur** | « Ok validé » |
| Livraison 2 | G6 · Protocole de tests | `docs/TESTS.md` + PDF | ✅ **Validé par l'utilisateur** | idem |
| Livraison 3 | G7 · Arbres de choix narratifs | `docs/CHOIX.md` + PDF (C1-C4, 3 fins) | ✅ **Validé par l'utilisateur** | « Ok validé » |
| Livraison 4 | G7b · Rendus par moteur | `renders/` (5 images IA) + **`renders.html`** + reco Godot 4 HD-2D | ✅ **Validé par l'utilisateur** | « Le style est bien 2 » → **style 2 HD-2D retenu** |
| Livraison 5 | G8 · Jalon 1 — Portage Godot 4 | `godot/` (projet Godot 4.3 : tilemap, mouvement, lanterne, glow HD-2D) + **`godot/GODOT.md`** | ✅ **Validé par l'utilisateur** | « Test ok » (Godot 4.7.2) |
| Livraison 6 | G8 · Jalon 2 — Combat + recrutement | `godot/` : combat tour par tour, Brak & Pix recrutables, dialogues, coffres, XP | ✅ **Validé par l'utilisateur** | « Validé » |
| Livraison 7 | G8 · Jalon 3 — Boss + fin de Partie 1 | `godot/` : Gardien Éteint (2 phases), écran de fin, Récompenses (R), skin « Braise », transition Partie 2 | ✅ **Validé par l'utilisateur** | « Test ok » |
| Livraison 8 | Note utilisateur revisitée | Pingouin & canard gentil **retirés** → **MALDUC, le Canard des Profondeurs** : canard méchant, **mini-boss** du bosquet noir (devant la porte d'ombre) | ✅ **Validé** (« Passe à la suite ») |
| Livraison 9 | G8 · Jalon 4 — Upgrade visuel + début Partie 2 | HD-2D : tuiles détaillées, brume, vignette, poussière, anim. Luce · **Partie 2 L'Abîme Lumineux** : carte sous-marine, Thalassa (recrue), Anguilles & Rôdeurs-Corail, mystère de la lune rayée | ✅ **Validé par l'utilisateur** | « Valider mais fait un gros upgrade visuelle » |
| Livraison 10 | G8 · **Gros upgrade visuel HD-2D** | **Ombres portées réelles** (LightOccluder2D sur tous les murs + ombres de la lanterne), flambeau **vacillant**, lumières ambiantes **pulsantes** (champignons, cristaux, fresques, méduses, kelp, corail), **caustiques aquatiques dérivantes + bulles** en Partie 2, **spores flottantes** en Partie 1, tuiles v2 très détaillées (P1 + P2), **contour net sur les 16 sprites**, glow renforcé | ⏳ **En attente de validation** | — |
| Livraison 11 | **Démo technique Unreal Engine 5 · HD-2D 3D** | `unreal/` : projet `SolsticeHD.uproject` + script d'éditeur qui construit la caverne 3D automatiquement (pixel art, Lumen, brume volumétrique, cristaux, Luce, aperçu sous-marin) + `unreal/UNREAL.md` (guide pas à pas) + PDF 9 | ⏳ **En attente de test utilisateur** | Choix : « Démo Unreal HD-2D » |

## Décisions en attente de ton retour

1. **Le titre** « SOLSTICE — Les Cinq Profondeurs » te plaît ?
2. **Luce** comme nom du héros (modifiable) ?
3. La **structure chaînée** des 5 parties telle que décrite ?
4. Les **méchants** (Comte Éclipse, Amirale Vex, Prêcheur, Choriste) — niveau « badass » OK ?
5. Le **prototype Partie 1** — boucle, ton, humour, transition vers la Partie 2 ?

## Prochaines étapes (après validation G7)

- G8 : portage Godot (vertical slice Partie 1)

## État courant — G8 · Portage Godot 4 (3 jalons)

| Jalon | Contenu | Statut |
|---|---|---|
| Jalon 1 | Tilemap + mouvement + collision + lanterne (PointLight2D) + glow HD-2D + mur fissuré cassable | ✅ **Validé** (« Test ok ») |
| Jalon 2 | Combat tour par tour + recrutement réel Brak & Pix + dialogues + coffres + XP | ✅ **Validé** |
| Jalon 3 | Boss Gardien Éteint 2 phases + écran de fin + skin « Braise » + transition Partie 2 | ✅ **Validé** (« Test ok ») |
| Mini-boss | MALDUC le canard méchant (bosquet noir, garde la porte d'ombre) | ✅ **Validé** |
| Jalon 4 | Upgrade visuel HD-2D + début Partie 2 (Thalassa, ruines noyées) | ✅ **Validé** (« Valider mais fait un gros upgrade visuelle ») |
| Upgrade visuel majeur | Ombres portées (occlusion), flambeau vacillant, lumières pulsantes, caustiques + bulles P2, spores P1, tuiles v2, contours sprites | ⏳ **Livré, en attente de validation** |
