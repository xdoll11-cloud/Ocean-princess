# 🎮 SOLSTICE — Portage Godot 4 · Jalons 1, 2 & 3

Version du jeu réel dans **Godot 4.3+** (compatible avec toutes les 4.x, dont 4.7), rendu **HD-2D** retenu (style 2) :
tilemap pixel art + `CanvasModulate` sombre + **glow** (`WorldEnvironment`) + **PointLight2D** (lanterne).

**Jalon 2** : combat tour par tour complet, recrutement réel de Brak et Pix, dialogues, coffres, rencontres, XP/niveaux.
**Jalon 3** : boss Gardien Éteint (2 phases), fin de la Partie 1, écran Récompenses, transition annoncée vers la Partie 2.
**Note utilisateur** : deux PNJ ajoutés — **Torpille** le pingouin (Docks, près du Plongeon) et **Capitaine Coin** le canard (bosquet noir, sa « mare de guerre ») : humeur + foreshadowing, recrutés en Partie 2 (voir `docs/HISTOIRE.md`).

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

**Le parcours complet est jouable, de A à Z :** Ancien Fenn → coffre du marteau (derrière le mur fissuré, en haut) → Brak rejoint l'équipage → Pix (bosquet noir, au sud) rejoint et élargit la lanterne → la porte d'ombre s'ouvre → Docks à l'est → **boss LE GARDIEN ÉTEINT** (E près de lui avec les 2 compagnons ; il entre en **frénésie** à mi-vie, +4 ATK et nouveau sort « Poing de Cendre ») → dialogue final → **écran de fin de Partie 1** + Skin « Braise » débloqué (R) → transition annoncée vers la Partie 2 (sous l'eau).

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
├── scripts/main.gd        # Monde : entités, dialogues, recrutement, rencontres, collisions
├── scripts/battle.gd      # Combat tour par tour (UI + boucle de combat)
├── scripts/data.gd        # Héros, compagnons, ennemis, dialogues
├── scripts/player.gd      # Luce : sprite, lanterne, caméra, mouvement, touche E, suiveurs
├── scripts/map_data.gd    # Carte 30×17 (généré par tools/make_godot_assets.py)
└── assets/                # tileset, sprites, light_radial (générés)
```

## 5. Et après ?

Le **vertical slice Partie 1 est complet** (jalons 1-2-3). Prochaines étapes proposées :
1. **Upgrade visuel HD-2D** du prototype Godot (tileset détaillé, brume, particules, animations) pour approcher la planche cible
2. **Sauvegarde** dans Godot (l'autel de flamme enregistrera vraiment)
3. **Début de la Partie 2 — sous l'eau** (nouvelle carte, nouvelle palette, Thalassa)
4. Passage complet aux **choix narratifs C1-C4** validés en G7

## 6. Si un souci à l'ouverture

- Godot demande « des ressources manquent » → vérifier que le dossier importé est bien `godot/`.
- Écran noir au lancement → menu Déboguer → « Monotoriser » rien à cocher ; relancer F5.
- Tu me décris ce que tu vois (ou capture d'écran), je corrige dans la foulée.
