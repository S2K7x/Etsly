class_name Mots extends RefCounted
## Textes de l'interface liés aux règles. Le français sert de clé ; EN et HE sont dans trad/ui.csv.

const COMP := {"cuisine": "Cuisine", "technique": "Technique", "soin": "Soin", "relation": "Relations", "gestion": "Gestion", "creation": "Création"}
const MOMENTS := {"matin": "Matin", "jour": "Après-midi", "soir": "Soir", "nuit": "Nuit"}
const RAYONS := {"lit": "Lits", "cuisine": "Coin cuisine", "travail": "Travail", "salon": "Salon", "nature": "Nature", "passion": "Passions", "déco": "Déco", "mur": "Murs"}
const STYLES := {"parquet": "Parquet", "clair": "Bois clair", "damier": "Damier", "carrelage": "Carrelage", "beton": "Béton", "moquette": "Moquette",
	"creme": "Crème", "soleil": "Soleil", "canard": "Canard", "corail": "Corail", "lilas": "Lilas", "sapin": "Sapin", "ciel": "Ciel", "gris": "Gris"}
const RAISONS := {
	"temps": "Plus assez de temps aujourd'hui.", "energie": "Trop de fatigue pour ça.", "argent": "Pas assez d'argent.", "deja_mange": "Tu as déjà mangé aujourd'hui.",
	"pas_restes": "Aucun reste au frigo.", "pas_metier": "Il te faut d'abord un travail.", "repos": "Repos obligatoire jusqu'au mois prochain.", "deja_cafe": "Un seul café par jour suffit.",
	"deja_cv": "Ton CV est déjà prêt.", "deja_chat": "Il dort, maintenant.", "deja_metier": "C'est déjà ton travail.", "reve_fini": "Ton rêve est réalisé !", "fini": "Ce chapitre est fini.",
	"placard": "Pour les jours sans argent."}
const REFUS := {"dehors": "Ça ne rentre pas ici.", "porte": "Il faut laisser la porte libre.", "fenetre": "Il y a la fenêtre ici.", "pris": "La place est déjà prise.", "bloque": "Tu ne pourrais plus atteindre un objet utile."}
const FACTURES := {"loyer": "Loyer", "electricite": "Électricité", "dette": "Remboursement", "decouvert": "Frais de découvert", "salaire": "Salaire", "aide": "Aide d'urgence"}

# Plusieurs phrases par action : deux journées ne se racontent pas pareil.
const ACTIONS := {
	"cuisiner": ["Ça sent bon jusque dans l'escalier.", "Un peu trop cuit. Délicieux quand même.", "Il en reste pour demain.", "Tu as suivi la recette. Presque."],
	"restes": ["Meilleur le deuxième jour.", "Réchauffé, avalé, parfait.", "Zéro effort, zéro pièce."],
	"placard": ["Des pâtes, sans rien. Ça cale.", "Une boîte de pois chiches et du riz. Merci, le placard."],
	"commander": ["Livré en vingt minutes, avalé en cinq.", "Le livreur connaît ton prénom.", "Cher, chaud, immédiat."],
	"apprendre": ["Ça rentre, petit à petit.", "Tu comprends enfin ce truc d'hier.", "Trois pages de notes, une vraie idée.", "Difficile. Donc utile."],
	"sieste": ["Vingt minutes. Enfin, deux heures.", "Tu as la marque du coussin sur la joue."],
	"ami": ["Noam raconte la même histoire. Elle est toujours drôle.", "Vous refaites le monde avec des frites.", "Vous avez ri pour rien."],
	"marcher": ["L'air fait du bien.", "Tu découvres une rue que tu ne connaissais pas.", "Un chien t'a dit bonjour."],
	"depanner": ["Une étagère montée, quelques pièces gagnées.", "Trois cartons, quatre étages, un merci.", "Tu as réparé une imprimante. Elle a menacé de revenir."],
	"aider": ["Les courses de Mme Costa sont montées.", "On t'a offert un gâteau trop sucré.", "Tu as écouté. C'était ça, l'aide."],
	"appeler": ["Ça fait du bien d'entendre sa voix.", "Cinq minutes sont devenues trente.", "Vous n'avez rien dit d'important. C'était bien."],
	"tele": ["Un épisode. Bon, trois.", "Le méchant était le facteur."],
	"musique": ["Un accord de plus.", "La voisine a tapé au mur. En rythme.", "Cette mélodie, tu la gardes."],
	"peindre": ["Ce n'est pas ce que tu voulais. C'est mieux.", "Tu as de la peinture sur le coude."],
	"lire": ["Un chapitre de plus.", "Tu as corné une page. Pardon, le livre."],
	"yoga": ["Ton dos te remercie.", "Tu touches presque tes pieds."],
	"bricoler": ["Ça tient ! Ça penche, mais ça tient.", "Il reste une vis. Mystère."],
	"cafe": ["Le monde redevient net."], "jouer_chat": ["Il a gagné. Il gagne toujours."],
	"cv": ["Une page claire, avec de vrais exemples."],
	"refus": ["Pas cette fois. « On a aimé votre énergie. » La prochaine sera plus facile."],
	"embauche": ["« Vous commencez quand vous voulez ! »"],
	"travailler": ["Une journée bien remplie.", "Tu as appris un truc sans t'en rendre compte.", "On t'a dit merci. Deux fois."],
	"promotion": ["On te confie plus de responsabilités. Et une meilleure paie."],
	"etape": [""]}

static func raison(r: String) -> String:
	if RAISONS.has(r): return UI.T(RAISONS[r])
	var m := r.split(">=")
	if m.size() == 2:
		if m[0].begins_with("comp:"): return UI.T("Il faut : %s niveau %s") % [UI.T(COMP[m[0].substr(5)]), m[1]]
		if m[0] == "mois": return UI.T("À partir du mois %s") % m[1]
		if m[0] == "epargne": return UI.T("Il faut %s dans ton coussin.") % m[1]
		if m[0] == "proches": return UI.T("Il faut plus de liens avec tes proches.")
	return UI.T("Pas encore possible.")

static func action(a: String) -> String:
	var l: Array = ACTIONS.get(a, [""])
	return UI.T(l[randi() % l.size()]) if l[0] else ""

static func facture(cle: String) -> String:
	if cle.begins_with("contrat:"): return Fiches.contrats[cle.substr(8)].nom
	if cle.begins_with("fin:"): return UI.T("Terminé : %s") % Fiches.contrats[cle.substr(4)].nom
	return UI.T(FACTURES[cle])

## Un changement → [icône, texte, positif]. null si rien à montrer.
static func effet(e: Array) -> Variant:
	var n: String = e[0]
	var v = e[1]
	match n:
		"argent", "energie", "moral", "proches": return [n, UI.signe(v), v > 0]
		"du": return ["travail", UI.T("Paie à venir : %s") % UI.signe(v), true]
		"epargne": return ["banque", UI.T("Coussin : %s") % UI.signe(v), v > 0]
		"dette": return ["banque", UI.T("À rembourser : %s") % UI.signe(v), v < 0]
		"perf": return ["travail", UI.T("Ton équipe apprécie") if v > 0 else UI.T("Ton équipe tique un peu"), v > 0]
		"contrat": return ["banque", UI.T("Nouveau contrat : %s") % Fiches.contrats[v].nom, true]
		"objet": return ["maison", UI.T("Reçu : %s") % Fiches.objets[v].nom, true]
		"renvoi": return ["travail", UI.T("Tu perds ton travail."), false]
		"notion": return null
	if n.begins_with("comp:"): return ["apprendre", "%s %s" % [UI.T(COMP[n.substr(5)]), UI.signe(v)], true]
	if n.begins_with("niveau:"): return ["reve", UI.T("%s : niveau %d !") % [UI.T(COMP[n.substr(7)]), v], true]
	if n.begins_with("lien:"): return ["proches", "%s %s" % [Fiches.personnes[n.substr(5)].nom, UI.signe(v)], v > 0]
	return null
