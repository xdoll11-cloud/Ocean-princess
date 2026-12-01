# SOLSTICE — Game Design Document · v1.0 (à valider)

## 1. Pitch

Un **Zelda-like narratif solo** (coop 2 optionnelle) en **vue du dessus**, découpé
en **5 parties chaînées** : Les Profondeurs → L'Abîme Lumineux → La Mer des Trois
Îles → La Mer de Nuages → La Face Cachée (+ finale au cœur du Soleil). Chaque fin
de partie EST le début de la suivante, sans écran de chargement narratif.

## 2. Boucles de jeu

### Boucle courte (5 min)
Explorer une salle → activer des lumières (pouvoir) → résoudre une énigme de
lumière/ombre → combat tour par tour → coffre/récit.

### Boucle moyenne (1-2 h)
Une zone du royaume : recrue à gagner, mini-boss, compétence nouvelle,
fragment d'histoire (fresque, archive, chanson).

### Boucle de partie (8-12 h)
Un royaume complet : 2 recrues, 1 boss, 1 mécanique exclusive, transition
vers le royaume supérieur. Durée totale du jeu : **40-50 h**.

## 3. Systèmes

### 3.1 La lumière (système signature)
- Le héros porte une **lanterne** : rayon de vision de base (3 cases).
- **Zones noires** : vision réduite à 1 case → nécessite Pix (rayon 6) ou une flamme activée.
- **Portes d'ombre** : infranchissables sans une lumière « vive » (Pix).
- **Murs fissurés** : casables par Brak (Éboulement).
- **Braises mortes** : rallumables par le Souffle de Braise → déclenchent
  plateformes, ascenseurs, révélation de fresques.
- La lumière EST la progression : pas d'arbre de compétences, des **lumières à rallumer**.

### 3.2 Combat tour par tour
- Équipe de 3 max (Luce + 2 compagnons embarqués, parmi les recrutés).
- Actions : Attaquer / Compétence (recharge) / Objet / Défendre / Fuir.
- **Positionnement léger** : 2 lignes (avant/arrière) — l'arrière protège mais
  frappe moins ; changer de ligne consomme l'action.
- **Attaques combinées** : 2 alliés frappent la même cible au même tour → bonus.
- **Énigmes-combats** : certains boss changent les règles (obscurité, silence, gravité).

### 3.3 Recrutement
- Recrues gagnées **par le récit** (jamais par tirage) : quête de recrutement par personnage.
- Compagnons non embarqués restent **sur la base** (le refuge du royaume) et
  offrent des bonus passifs (forge, cuisine, archives).

### 3.4 Sauvegarde / accessibilité
- Sauvegarde auto + autels de flamme (points de contrôle diégétiques).
- Mode « histoire » (combats faciles), taille de texte, daltonisme (palettes alternatives).

## 4. Direction artistique par royaume
Voir HISTOIRE.md §5 (palettes + architectures + musiques). Pixel art 32-48 px,
éclairage dynamique 2D (rayons de lanterne, translucidité de l'eau), cutscenes
en jeu (pas de vidéos prérendues).

## 5. Coop optionnelle
- Écran partagé vertical, drop-in/drop-out.
- Le joueur 2 contrôle le compagnon actif ; énigmes à deux mécanismes dédiées (facultatives).
- Attaques combinées renforcées en coop.

## 6. Technique
- Moteur cible : **Godot 4** (2D, lumière, exports PC/Switch).
- Prototype : HTML5 (ce dépôt) — valider la boucle avant portage Godot.
