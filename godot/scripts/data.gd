class_name GameData
## Données de combat — portage de game.js

const HERO := {
	"name": "Luce", "post": "Creusoise", "hp": 60, "atk": 12,
	"skill": {"name": "Souffle de Braise", "cd": 3, "mult": 2.0, "type": "dmg",
		"desc": "Dégâts x2.0 — fait revivre les lumières mortes"},
}

const COMP := {
	"brak": {"id": "brak", "name": "Brak", "race": "Taupe contremaître", "hp": 62, "atk": 11,
		"skill": {"name": "Éboulement", "cd": 4, "aoe": 1.15, "type": "aoe",
			"desc": "Dégâts x1.15 sur TOUS les ennemis — casse aussi les murs fissurés"},
		"lines": [
			"Mon marteau. BRAISE-MARTEAU. Quelqu'un l'a traîné dans l'alcôve du nord, derrière le mur fissuré.",
			"Rapporte-le et je viens. Pas pour te remercier. Pour râler en spectacle.",
			"… D'accord. D'ACCORD. Tu es pas complètement inutile. On y va."]},
	"pix": {"id": "pix", "name": "Pix", "race": "Champignonne lumineuse", "hp": 44, "atk": 7,
		"skill": {"name": "Sporlumières", "cd": 2, "heal": 20, "buff": true, "type": "healbuff",
			"desc": "Soigne un allié de 20 PV + +30% d'ATK au tour suivant"},
		"lines": [
			"Pouf ! Oh. Oh ! Une personne ! Avec une lanterne ! Avec des BRAS !",
			"Tout le monde dort ici. Moi je dors pas. Je brille. C'est différent.",
			"Pouf. Je viens avec toi. Là haut, il paraît qu'il y a du… ciel ? C'est quoi, un ciel ?"]},
	"thalassa": {"id": "thalassa", "name": "Thalassa", "race": "Princesse noyée", "hp": 50, "atk": 9,
		"skill": {"name": "Marée Inversée", "cd": 3, "heal": 14, "type": "teamheal",
			"desc": "Soigne TOUTE l'équipe de 14 PV et repousse l'ombre"},
		"lines": [
			"Thalassa : « Mon royaume dort. Mille ans de silence — et toi, tu frappes à la porte avec un soleil en poche. »",
			"Thalassa : « La Lumière d'abord. Mes questions attendront — elles ont l'habitude. »"]},
}

const FOES := {
	"rongelot": {"key": "rongelot", "name": "Rongelot", "hp": 24, "atk": 6, "xp": 14},
	"spore": {"key": "spore", "name": "Crache-Spore", "hp": 30, "atk": 7, "xp": 18},
	"mygale": {"key": "mygale", "name": "Mygale de Cristal", "hp": 38, "atk": 9, "xp": 26},
	"anguile": {"key": "anguile", "name": "Anguille des Ruines", "hp": 34, "atk": 9, "xp": 22,
		"skill": {"name": "Décharge", "cd": 3, "mult": 1.6, "type": "dmg"}},
	"rodeur": {"key": "rodeur", "name": "Rôdeur-Corail", "hp": 44, "atk": 11, "xp": 30},
	"malded": {"key": "malded", "name": "MALDUC", "hp": 54, "atk": 10, "xp": 60,
		"skill": {"name": "Coin des Abysses", "cd": 2, "mult": 1.5, "type": "dmg"}},
	"gardien": {"key": "gardien", "name": "LE GARDIEN ÉTEINT", "hp": 96, "atk": 11, "xp": 80, "boss": true},
}

const DIALOGS := {
	"fenn_first": [
		"Les lanternes s'éteignent, Luce. Une à une. Bientôt, le Creux dormira — et personne ne se réveillera.",
		"Les Docks, au fond à l'est ? Fermés. La porte d'ombre ne s'ouvre que pour une lumière VIVE, et le chantier est bloqué par un mur fissuré.",
		"Il te faut du monde : Brak, le contremaître, au village. Et… je ne sais pas. Quelque chose qui brille.",
		"Et Luce ? Si tu vois des étincelles que les autres ne voient pas… ne les ignore pas. Jamais."],
	"fenn_again": [
		"Les Docks sont à l'est. Porte d'ombre : lumière vive. Mur fissuré : un contremaître. Le reste, c'est ton métier.",
		"… Et si le Gardien bouge, ne regarde pas sa lanterne trop longtemps."],
	"brak_join": [
		"BRAISE-MARTEAU ! … Bien. Bien !",
		"Tu es pas complètement inutile. On y va. Les murs fissurés, c'est MON affaire — appuie E devant, et dégage le passage."],
	"pix_join": [
		"Pouf ! Oh. Oh ! Une personne ! Avec une lanterne ! Avec des BRAS !",
		"Tout le monde dort ici. Moi je dors pas. Je brille. C'est différent.",
		"Pouf. Je viens avec toi. Là haut, il paraît qu'il y a du… ciel ? C'est quoi, un ciel ?"],
	"mural1": [
		"Deux étoiles jumelles, gravées main dans la main. L'une est barrée d'un trait noir profond.",
		"Sous la gravure, une lettre fatiguée : « NE PAS OUBLIER L'AUTRE. »"],
	"mural2": [
		"Un bateau rond, avec une lanterne à l'avant, plonge vers des eaux noires.",
		"Sous le bateau : « IL PLONGERA ENCORE. »",
		"… Ce bateau ressemble beaucoup au Plongeon qui dort derrière vous."],
	"mural3": [
		"Une princesse dort au fond de l'eau. Autour d'elle, des poissons tiennent des lanternes… toutes éteintes.",
		"Un murmure, impossible à situer : « Elle dort encore. »"],
	"sign1": ["ICI ON NE CREUSE PAS.\nSIGNÉ : CEUX QUI ONT CRÉUSÉ TROP VITE."],
	"sign2": ["SALLE DES FRESQUES.\nMERCI DE NE PAS RÉVEILLER LES GRAVURES."],
	"malded": [
		"Un gloussement sort du noir. Quelque chose se dresse sur la mare — des plumes noires, un œil rouge.",
		"« COIN. » Il incline la tête, très lentement. La mare bouge derrière lui, comme si elle lui obéissait.",
		"« COIN. EN. BAS. » — puis il attaque sans prévenir. Les canards ne préviennent jamais."],
	"part2_intro": [
		"L'eau. Noire, épaisse, calme. Le Plongeon s'enfonce dans l'Abîme — et la coque s'assombrit à mesure qu'on monte.",
		"Pix : « Pouf… c'est GRAND ici. Et ça dort. Encore. »",
		"Brak : « Trouvons la Lumière, remontons, et que ça saute. Dans cet ordre. »",
		"PARTIE 2 — L'ABÎME LUMINEUX. Objectif : explorer les ruines noyées. Une princesse dormirait à Marée-Basse, à l'est."],
	"thalassa_wake": [
		"Au centre du sanctuaire, une princesse dort dans un bloc de corail translucide. Mille ans. Peut-être plus.",
		"Le Souffle de Braise de Luce se reflète dans le corail… qui se fissure, doucement.",
		"Thalassa : « … Le soleil ? Tu portes le soleil dans ta poche, petite Créusoise ? »",
		"Thalassa : « Mon royaume dort. J'ai mille questions — elles attendront. La Lumière d'abord. Je viens. »",
		"Thalassa rejoint l'équipage ! (Compétence : Marée Inversée — soigne toute l'équipe)"],
	"thalassa_again": [
		"Thalassa : « Les cartes de ces ruines… Regarde la lune. Rayée. Qui efface une lune ? »",
		"Thalassa : « La coque du Plongeon grise à mesure qu'on monte. La profondeur mange la lumière. Il nous faut la vraie. »"],
	"carte_ciel": [
		"Une CARTE DU CIEL gravée dans la pierre — les étoiles, les mers… et la lune, rayée à l'encre noire.",
		"Qui efface la lune sur une carte sous-marine ? (Mystère — Partie 2)"],
	"plongeon2": [
		"Le Plongeon, posé sur le sable. Sa coque grise à mesure qu'on monte — la profondeur mange la lumière.",
		"Il faut trouver la Lumière pour percer la surface."],
	"hammer": ["BRAISE-MARTEAU, le marteau de Brak. Il est lourd, tiède, et frappé d'un emblème… de soleil ? Personne ne le commente."],
	"pain": ["Un Pain des Profondeurs. Encore chaud. Étrange, il n'y a pas de fournaise ici."],
	"pain2": ["Deux Pains des Profondeurs, et une note : « Pour ceux qui montent. »"],
}
