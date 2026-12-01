# 🎮 SOLSTICE — Portage Godot 4 · Jalons 1 & 2

Version du jeu réel dans **Godot 4.3+** (compatible avec toutes les 4.x, dont 4.7), rendu **HD-2D** retenu (style 2) :
tilemap pixel art + `CanvasModulate` sombre + **glow** (`WorldEnvironment`) + **PointLight2D** (lanterne).

**Jalon 2 ajouté** : combat tour par tour complet (porté du prototype HTML), recrutement réel de Brak et Pix, dialogues, coffres, rencontres, XP/niveaux.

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
| **E** | Interagir (parler, coffres, fresques, autel) · avancer les dialogues · casser un mur fissuré (une fois Brak recruté) |

**Le parcours complet est jouable :** Ancien Fenn → coffre du marteau (derrière le mur fissuré en haut, accessible par le couloir nord) → Brak rejoint l'équipage → Pix (bosquet noir, au sud) rejoint et élargit la lanterne → la porte d'ombre s'ouvre. Les ennemis errants (Rongelots, Crache-Spores, Mygales) déclenchent le **combat tour par tour** au contact. Les murs fissurés ne cèdent qu'avec Brak.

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

## 5. Jalon 3 (à venir après ta validation)

**Boss Gardien Éteint** (2 phases, frénésie) + le Plongeon + écran de fin de Partie 1 + skin « Braise » + transition vers la Partie 2 (sous l'eau).

## 6. Si un souci à l'ouverture

- Godot demande « des ressources manquent » → vérifier que le dossier importé est bien `godot/`.
- Écran noir au lancement → menu Déboguer → « Monotoriser » rien à cocher ; relancer F5.
- Tu me décris ce que tu vois (ou capture d'écran), je corrige dans la foulée.
