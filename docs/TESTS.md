# SOLSTICE — Protocole de tests (G6) · v1.0

## 1. Tests automatiques (exécutés à chaque livraison)

| Test | Méthode | Statut v0.1 |
|---|---|---|
| Syntaxe `game.js` | `node --check` | ✅ |
| Collisions (murs, porte d'ombre, mur fissuré, dock) | harnais Node avec stubs DOM/canvas | ✅ |
| Porte d'ombre : fermée sans Pix / ouverte avec Pix | idem | ✅ |
| Mur fissuré : solide avant casse, traversable après | idem | ✅ |
| Étanchéité de la colonne 19 (pas de contournement des Docks) | idem | ✅ |
| Sauvegarde / chargement (localStorage) | idem | ✅ |
| Génération d'entités (coffres, ennemis, boss, PNJ) | idem | ✅ |
| Génération des PDF depuis les `.md` | `tools/make_pdfs.py` | ✅ |

## 2. Checklist manuelle (à cocher pendant ta partie test)

### Progression
- [ ] L'Ancien Fenn donne l'objectif et parle des Docks
- [ ] Pix recrutable dans le bosquet noir, et **suit** le héros
- [ ] Le mur fissuré refuse sans Brak, cède avec (message « ÉBOULEMENT »)
- [ ] Braise-Marteau trouvé dans l'alcôve → Brak recrutable
- [ ] La porte d'ombre ne s'ouvre qu'après Pix
- [ ] Le Gardien refuse le combat tant que l'équipage est incomplet

### Combat
- [ ] Ordre des tours lisible (bandeau)
- [ ] Compétence à recharge : grisée puis disponible
- [ ] Défense réduit les dégâts de moitié
- [ ] **Attaque combinée** quand 2 alliés frappent la même cible au même tour
- [ ] Le boss entre en frénésie à mi-vie (lanterne embrasée, +4 ATK)
- [ ] Défaite → réveil à l'autel de flamme, sans perte d'objets

### Récit & ton
- [ ] Les 3 fresques affichent leur texte (et restent cohérentes entre elles)
- [ ] Le panneau humoristique du village s'affiche
- [ ] La fin de partie 1 enchaîne sur l'écran « Partie 2 » sans coupure
- [ ] L'écran Récompenses compte la fin et débloque le skin « Braise »

### Technique
- [ ] Sauvegarde auto après chaque événement (recharger la page la conserve)
- [ ] Pas de raccourci possible vers les Docks sans Pix ni Brak
- [ ] Le rayon de lanterne s'élargit visuellement avec Pix

## 3. Équilibrage v0.1 (chiffres de référence)

| Unité | PV | ATK | Remarque |
|---|---|---|---|
| Luce | 60 (+8/niveau) | 12 (+2/niveau) | Souffle de Braise ×2,0 (recharge 3) |
| Brak | 62 | 11 | Éboulement AoE ×1,15 (recharge 4) |
| Pix | 44 | 7 | Soin 20 + buff ATK (recharge 2) |
| Rongelot | 24 | 6 | remplisseur |
| Crache-Spore | 30 | 7 | remplisseur |
| Mygale de Cristal | 38 | 9 | élite du bosquet |
| Gardien Éteint | 96 | 11 → 15 | frénésie à 50 % |

Cible de difficulté : un joueur moyen finit la Partie 1 **sans mourir** en jouant
normalement, et **meurt 1-2 fois** s'il fonce sans lire les compétences.
