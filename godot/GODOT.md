# 🎮 SOLSTICE — Portage Godot 4 · Jalon 1

Première version du jeu réel dans **Godot 4.3**, avec le rendu **HD-2D** retenu (style 2) :
tilemap pixel art + `CanvasModulate` sombre + **glow** (`WorldEnvironment`) + **PointLight2D** (lanterne).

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
| **E** | Casser le mur fissuré (essai : mur près de la case (15, 2), en haut de la caverne) |
| **L** | Démo « Pix rejoint l'équipage » : la lanterne s'élargit et éclaire plus fort |

La **porte d'ombre** (`D`, en bas à gauche de la caverne) est solide tant que Pix n'est pas là : c'est la même logique que dans le prototype HTML — elle s'ouvrira dans le jalon 2 via le vrai recrutement.

## 3. Ce que contient le jalon 1 (périmètre)

- ✅ Tilemap construit depuis `scripts/map_data.gd` (carte 30×17, même caverne que le prototype HTML)
- ✅ Déplacement fluide + collision par cellule (murs, cristaux, fresques, porte d'ombre)
- ✅ **Lanterne** : `PointLight2D` chaud + halo radial pré-généré
- ✅ **Ambiance HD-2D** : `CanvasModulate` bleu nuit + glow (`glow_enabled`) sur les lumières
- ✅ Lumières cyan émissives sur les champignons
- ✅ Mur fissuré cassable (touche E)
- ✅ Caméra bornée au cadre de la caverne (960×544, comme le prototype)

## 4. Structure

```
godot/
├── project.godot          # Godot 4.3, GL Compatibility, 960×544, glow, filtre "nearest" (pixel art net)
├── scenes/main.tscn       # Scène racine
├── scripts/main.gd        # Construit tilemap + ambiance + lumières, règles de collision
├── scripts/player.gd      # Luce : sprite, lanterne, caméra, mouvement, touche E
├── scripts/map_data.gd    # Carte 30×17 (généré par tools/make_godot_assets.py)
└── assets/                # tileset.png, luce.png, light_radial.png (générés)
```

## 5. Jalon 2 (à venir après ta validation)

Portage du **combat tour par tour** depuis `game.js` : recrutement de Brak et de Pix (touche L deviendra l'interaction réelle près de Pix), attaques combinées, boss Gardien Éteint 2 phases, puis jalon 3 : transition vers la Partie 2 (sous l'eau).

## 6. Si un souci à l'ouverture

- Godot demande « des ressources manquent » → vérifier que le dossier importé est bien `godot/`.
- Écran noir au lancement → menu Déboguer → « Monotoriser » rien à cocher ; relancer F5.
- Tu me décris ce que tu vois (ou capture d'écran), je corrige dans la foulée.
