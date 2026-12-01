# 🎮 SOLSTICE — Portage Godot 4 · Jalons 1 à 4

Version du jeu réel dans **Godot 4.3+** (compatible avec toutes les 4.x, dont 4.7), rendu **HD-2D** retenu (style 2) :
tilemap pixel art + `CanvasModulate` sombre + **glow** (`WorldEnvironment`) + **PointLight2D** (lanterne).

**Jalon 2** : combat tour par tour complet, recrutement réel de Brak et Pix, dialogues, coffres, rencontres, XP/niveaux.
**Jalon 3** : boss Gardien Éteint (2 phases), fin de la Partie 1, écran Récompenses, transition annoncée vers la Partie 2.
**Mini-boss MALDUC** : un canard noir méchant garde la mare du bosquet noir, devant la porte d'ombre — approche-toi pour déclencher le dialogue puis le combat (Coin des Abysses, dégâts ×1,5).
**Jalon 4 — upgrade visuel HD-2D** : tuiles retravaillées (briques, liserés, cailloux, facettes), **brume dérivante** (3 nappes additives), **vignette** sur les bords, **poussière lumineuse** qui flotte autour de la lanterne, **animation de Luce** (balancement de marche + orientation).
**Upgrade visuel majeur (post-jalon 4)** : **ombres portées réelles** — chaque mur, cristal, fresque, ruine et corail projette une **ombre** qui tourne autour de la lanterne quand tu te déplaces (`LightOccluder2D` + ombres PCF13) ; **flambeau vacillant** (la lumière de Luce tremble naturellement) ; **lumières ambiantes pulsantes** (champignons, cristaux, fresques, méduses, kelp, corail respirent) ; **caustiques aquatiques** dérivantes en Partie 2 ; **spores flottantes** (Partie 1) et **bulles qui montent** (Partie 2) ; **lumières colorées ajoutées** (cristaux orange, fresques dorées, kelp vert, corail rose) ; **contour net** sur les 16 sprites ; **glow renforcé**.
**Jalon 4 — début de la Partie 2 (L'Abîme Lumineux)** : après le générique de la Partie 1, « Poursuivre la descente » charge la carte sous-marine — sable bleu, ruines noyées, corail, kelp, méduses lumineuses, ambiance bleu profond. **Thalassa** dort dans le sanctuaire à l'est (entrée en (21,8)) : réveille-la avec le Souffle de Braise → elle rejoint l'équipage avec **Marée Inversée** (soigne toute l'équipe). Nouveaux ennemis : **Anguille des Ruines** (Décharge) et **Rôdeur-Corail**. Mystère planté : la **Carte du Ciel** à la lune rayée à l'encre noire.

---

## 1. Installer et ouvrir le projet (~7 min au total)

1. Télécharger **Godot 4.3 ou plus récent** (version *Standard*, pas .NET) :
   https://godotengine.org/download — fichier ~50 Mo, aucune installation, juste dézipper (~5 min).
2. Lancer Godot → bouton **Import** → sélectionner le dossier **`godot/`** de ce dépôt → **Import & Edit** (~2 min).
3. Appuyer sur **F5** (ou ▶ en haut à gauche) → le jeu se lance.

> ⚠️ Importer bien le dossier `godot/`, pas la racine du dépôt (le prototype HTML est à côté, il ne doit pas gêner).

## 2. Contrôles

| Touche | Action |
|---|---|
| **ZQSD** / **WASD** / **Flèches** | Déplacer Luce |
| **E** | Interagir (parler, coffres, fresques, autel, Gardien, Plongeon) · avancer les dialogues · casser un mur fissuré (une fois Brak recruté) |
| **R** | Écran Récompenses (skins + paliers) |
| **Échap** | Fermer les écrans Fin / Récompenses |

**Le parcours complet est jouable, de A à Z :** Ancien Fenn → coffre du marteau (derrière le mur fissuré, en haut) → Brak rejoint l'équipage → MALDUC et Pix dans le bosquet noir → porte d'ombre → Docks à l'est → **boss LE GARDIEN ÉTEINT** (frénésie à mi-vie) → **écran de fin de Partie 1** + Skin « Braise » (R) → **« Poursuivre la descente » → PARTIE 2 sous l'eau** : explore les ruines, lis la Carte du Ciel (lune rayée), réveille **Thalassa** dans le sanctuaire de Marée-Basse (est) → elle rejoint l'équipage et soigne toute l'équipe en combat.

## 3. Ce que contiennent les jalons 1 & 2 (périmètre)

**Jalon 1 — monde et lumière**
- ✅ Tilemap construit depuis `scripts/map_data.gd` (carte 30×17, même caverne que le prototype HTML)
- ✅ Déplacement fluide + collision par cellule (murs, cristaux, fresques, porte d'ombre)
- ✅ **Lanterne** : `PointLight2D` chaud + halo radial pré-généré
- ✅ **Ambiance HD-2D** : `CanvasModulate` bleu nuit + glow (`glow_enabled`) sur les lumières
- ✅ Lumières cyan émissives sur les champignons
- ✅ Caméra bornée au cadre de la caverne (960×544, comme le prototype)

**Jalon 2 — récits et combat**
- ✅ Entités : Ancien Fenn, Brak, Pix, 2 panneaux, 3 fresques, autel, 3 coffres
- ✅ **Dialogues** (E pour avancer) — textes du prototype HTML conservés
- ✅ **Recrutement réel** : Brak (après le coffre du marteau) et Pix (élargit la lanterne, ouvre la porte d'ombre) — suivent Luce dans la caverne
- ✅ **Combat tour par tour** : Attaquer / Compétence (Souffle de Braise, Éboulement, Sporlumières) / Pain des Profondeurs / Défendre / Fuir
- ✅ **Attaque combinée** quand 2 alliés frappent le même ennemi dans le tour
- ✅ XP, montées de niveau, soin après victoire, renaissance à l'autel en cas de défaite
- ✅ 7 ennemis errants qui déclenchent le combat au contact
- ℹ️ Graphismes toujours provisoires (le vrai tileset HD-2D arrive après le vertical slice)

## 4. Structure

```
godot/
├── project.godot          # Godot 4.3, GL Compatibility, 960×544, glow, filtre "nearest" (pixel art net)
├── scenes/main.tscn       # Scène racine
├── scripts/main.gd        # Monde (2 parties) : entités, dialogues, recrutement, brume/vignette
├── scripts/battle.gd      # Combat tour par tour (UI + boucle de combat)
├── scripts/data.gd        # Héros, compagnons, ennemis, dialogues
├── scripts/player.gd      # Luce : sprite animé, lanterne, caméra, E, suiveurs, poussière
├── scripts/map_data.gd    # Carte Partie 1 — 30×17 (généré par tools/make_godot_assets.py)
├── scripts/map2_data.gd   # Carte Partie 2 — 30×17 sous-marine (généré)
└── assets/                # tilesets, sprites, lumière, brume, vignette, poussière (générés)
```

## 5. Et après ?

La **Partie 1 est complète** et la **Partie 2 est ouverte** (exploration + Thalassa). Prochaines étapes proposées :
1. **Suite de la Partie 2** : le boss **Prêcheur des Abysses** + trouver la Lumière + percer la surface (fin de partie 2 → Partie 3)
2. **Sauvegarde** dans Godot (l'autel de flamme enregistrera vraiment)
3. Passage complet aux **choix narratifs C1-C4** validés en G7

## 6. Si un souci à l'ouverture

- Godot demande « des ressources manquent » → vérifier que le dossier importé est bien `godot/`.
- Écran noir au lancement → relancer F5.
- Tu me décris ce que tu vois (ou capture d'écran), je corrige dans la foulée.
