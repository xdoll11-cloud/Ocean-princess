# 🎬 SOLSTICE — Démo technique Unreal Engine 5 · HD-2D en 3D

Objectif : **voir le même style HD-2D (style 2) en 3D** — pixel art, lumières réelles, brume volumétrique, bloom — avant de décider si on passe le projet sous Unreal.

⏱️ Temps total de ta part : **~1h à 1h30** (dont 40–60 min de téléchargement la première fois).

La salle de démo contient : la **caverne de la Partie 1** (sol, murs, piliers, cristaux orange lumineux), **Luce** en pixel art, sa **lanterne** qui éclaire vraiment (ombres dynamiques Lumen), et sur la droite un **aperçu sous-marin** (sable, kelp, corail, lumière bleue) pour comparer les deux ambiances.

---

## 1. Installer Unreal Engine (~40–60 min, une seule fois)

1. Télécharger l'**Epic Games Launcher** : https://store.epicgames.com/download (lance le téléchargement, ~2 min).
2. Créer/connecter un compte Epic (gratuit, ~5 min).
3. Onglet **Unreal Engine** → **Bibliothèque** → **+** pour installer la dernière version **5.x** → choisir un dossier avec **au moins 50 Go libres** (~40 min selon connexion).

> ⚠️ Vérifie ta config : Windows 10/11, 16 Go de RAM conseillé (8 Go minimum), carte graphique récente. Sur un PC modeste, préviens-moi avant d'installer.

## 2. Ouvrir le projet (~10–20 min la première fois)

1. Récupérer le dossier **`unreal/`** du dépôt (GitHub Desktop : Fetch origin → Pull origin).
2. Double-cliquer sur **`unreal/SolsticeHD.uproject`** → Unreal demande quelle version utiliser → choisir la **5.x** installée → OK.
3. Première ouverture : compilation des shaders (~10–20 min, barre de progression). C'est normal, ça n'arrive qu'une fois.

## 3. Générer la démo (~1 min)

Dans Unreal :

1. Menu **Tools** → **Execute Python Script**.
2. Sélectionner le fichier **`unreal/Content/Python/build_cave_demo.py`**.
3. Regarder le journal en bas (onglet **Output Log**) : tu dois voir plusieurs lignes `[SOLSTICE] ...` dont :
   `DEMO OK ! Caverne HD-2D générée et sauvegardée.`
4. Appuyer sur **▶ Play** (barre d'outils en haut).

**Contrôles en vol** : flèches ou WASD pour se déplacer, **souris** pour regarder (la souris est libre, pas besoin de cliquer).

## 4. Ce qu'il faut comparer avec Godot

| Critère | Godot 4 (actuel) | Unreal 5 (démo) |
|---|---|---|
| Ombres portées | Correctes (occluders) | **Réalistes, douces (Lumen)** |
| Brume / rayons | Nappes en overlay | **Volumétrique 3D** |
| Profondeur de champ / bloom | Simple | **Cinématique** |
| Poids du projet | ~2 Mo | ~2 Go installés |
| Facilité de modifs | GDScript lisible | Blueprint/Python + éditeur 3D |
| Objectif mobile | ✅ léger | ⚠️ lourd |

## 5. Dépannage

- **« Python script » introuvable dans le menu Tools** → le plugin Python est déjà activé dans le `.uproject` ; relance l'éditeur une fois.
- **Une erreur rouge dans l'Output Log pendant le script** → copie-colle-la moi telle quelle, je corrige (l'API varie légèrement selon les versions 5.x).
- **La scène est trop sombre / trop claire** → normal, on ajuste l'exposition ensemble d'un mot.
- **« Choose an engine version » en boucle** → dans l'Epic Launcher, vérifie que la 5.x est bien installée puis rouvre le `.uproject`.

## 6. Et après ?

- Si tu **valides** : on définit la cible de production (Unreal pour la qualité HD-2D finale ; Godot reste le prototype rapide).
- Si tu **préfères Godot** : on continue la Partie 2 (Prêcheur des Abysses) sans rien perdre — la démo aura servi à décider avec des faits.
