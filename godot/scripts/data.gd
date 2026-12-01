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
}

const FOES := {
	"rongelot": {"key": "rongelot", "name": "Rongelot", "hp": 24, "atk": 6, "xp": 14},
	"spore": {"key": "spore", "name": "Crache-Spore", "hp": 30, "atk": 7, "xp": 18},
	"mygale": {"key": "mygale", "name": "Mygale de Cristal", "hp": 38, "atk": 9, "xp": 26},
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
	"torpille": [
		"Brrr. Enfin quelqu'un. Tombé dans le courant du Creux il y a trois hivers. Personne ne m'a remarqué — je suis un pingouin DANS UNE CAVERNE, il faut le faire.",
		"Ce bateau-lanterne ? Il sent la GRANDE EAU. La vraie. Quand tu remonteras, prends-moi : je flotte, je pêche, et je critique les capitaines. Trois talents.",
		"Ma grand-mère jurait qu'au nord du monde dort un trône de glace… qui CHANTE. Et qu'il répond aux lanternes. … J'y ai jamais cru. Jusqu'à ce que les lanternes s'éteignent."],
	"coin": [
		"Coin. Écarte-toi de ma mare. C'est une mare de GUERRE.",
		"Vingt ans de service. J'ai vu ce monde s'endormir et les lanternes s'éteindre, une à une. Pas de médaille. Du pain moisi.",
		"Le trou noir au fond de ma mare descend plus bas que le Creux. J'y ai laissé une plume, à l'époque. … Elle n'est jamais remontée.",
		"Le bateau des gravures ? IL PLONGERA ENCORE, qu'ils disent. Mouais. S'il plonge, j'embarque. Les canards flottent. C'est littéralement notre métier."],
	"hammer": ["BRAISE-MARTEAU, le marteau de Brak. Il est lourd, tiède, et frappé d'un emblème… de soleil ? Personne ne le commente."],
	"pain": ["Un Pain des Profondeurs. Encore chaud. Étrange, il n'y a pas de fournaise ici."],
	"pain2": ["Deux Pains des Profondeurs, et une note : « Pour ceux qui montent. »"],
}
