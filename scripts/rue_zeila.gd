extends RefCounted
## Zeila à pied (scène 3D de Codex, #76) : qui est là, et ce qu'il dit à 1,5 m.
## Comme à Aden (rue_aden.gd), le décor et les personnes en volume sont à Codex ;
## ici, seulement qui est présent selon l'avancée des quêtes.

const Quete := preload("res://scripts/quete_bardey.gd")
const Rue := preload("res://scripts/rue_aden.gd")

const PORTRAITS := {
	"rimbaud": "res://art/rimbaud/portrait.png",
	"righas": "res://art/rimbaud/righas.png",
	"abban": "res://art/portraits/abban.png",
	"pacha": "res://art/portraits/abou_bakr.png",
	"agent_bardey": "res://art/portraits/banian.png",
	"houmed": "res://art/portraits/houmed.png",
}


static func _caravane(jeu: Node) -> String:
	return str(jeu.quete.get("caravane", ""))


static func presents(jeu: Node) -> Dictionary:
	## nom du personnage (repère pnj_<nom>) → vrai s'il est dans la scène
	var avec_rimbaud: bool = jeu.quete.etat == "a_bord" or _caravane(jeu) in ["retenue", "dattes"] \
		or Quete.lettre_attend(jeu) == "rimbaud"   # il attend de nous parler avant de partir
	return {
		# Rimbaud et Righas débarquent avec nous, puis attendent au caravansérail que l'abban parte
		"rimbaud": avec_rimbaud,
		"righas": avec_rimbaud,
		# L'abban part avec la caravane
		"abban": _caravane(jeu) != "partie" or Quete.lettre_attend(jeu) == "rimbaud",
		"pacha": true,
		"agent_bardey": true,
		"houmed": true,
		# Tolosa : sa quête se joue à Tadjourah, pas ici (règle 11 : rien de montré sans raison)
		"tolosa": false,
	}


static func a_bord(_jeu: Node) -> Dictionary:
	return {}


static func marques(jeu: Node) -> Dictionary:
	## Les personnes de quête, en rouge sur le plan M
	var m := {}
	var p := presents(jeu)
	if jeu.quete.etat == "a_bord":
		m["pnj_rimbaud"] = ["quete", "Rimbaud"]
	if Quete.caravane_ouverte(jeu):
		m["pnj_abban"] = ["quete", "L'abban"]
		m["pnj_pacha"] = ["quete", "Abou Bakr pacha"]
	if Quete.lettre_attend(jeu) == "rimbaud":
		m["pnj_rimbaud"] = ["quete", "Rimbaud"]
	if Quete.commande(jeu) == "ballots" or (Quete.lettre_attend(jeu) == "commis" and not jeu.quete.get("lettre_refus", false)):
		m["pnj_agent_bardey"] = ["quete", "Commis de Bardey"]
	for r in m.keys():
		if not p.get(str(r).trim_prefix("pnj_"), false):
			m.erase(r)
	return m


static func _encore_sur_la_plage(jeu: Node, nom: String) -> bool:
	var v = jeu.port.quai_couche
	return v != null and v._places.get(nom, false)


static func parler(jeu: Node, nom: String) -> bool:
	## Vrai si quelqu'un répond
	if not presents(jeu).get(nom, false):
		return false
	var p: String = PORTRAITS.get(nom, PORTRAITS.rimbaud)
	match nom:
		"rimbaud", "righas":
			# Gwendal (23 déc.) : « j'ai parlé à Righas, et c'est Rimbaud qui est parti ». Celui qu'on
			# aborde est celui qui parle ; la rencontre « À faire » est celle de Rimbaud, et lui seul s'en va.
			if jeu.quete.etat == "a_bord":
				if nom == "rimbaud":
					Quete.arrivee_zeila(jeu)
				else:
					Rue._dire(jeu, p, "Righas, commis de Bardey",
						"Righas compte les ballots posés sur le sable. « Monsieur Rimbaud vous attend, capitaine. C'est lui qui règle la traversée. »",
						[["J'y vais", func(): pass]])
			elif _encore_sur_la_plage(jeu, nom):
				Rue._dire(jeu, p, "Rimbaud, commis de Bardey" if nom == "rimbaud" else "Righas, commis de Bardey",
					"« Allez devant, capitaine. Je vous rejoins au caravansérail. »" if nom == "rimbaud" else
					"Righas n'a pas quitté les ballots des yeux. « Monsieur Rimbaud est parti devant. J'attends les porteurs, et je vous rejoins au caravansérail. »",
					[["À tout à l'heure", func(): pass]])
			elif Quete.lettre_attend(jeu) == "rimbaud":
				if nom == "rimbaud":
					Quete.confier_lettre(jeu)
				else:
					Rue._dire(jeu, p, "Righas, commis de Bardey",
						"Righas referme son registre. « Monsieur Rimbaud a une lettre pour vous, capitaine. Là, à côté. »",
						[["Je le vois", func(): pass]])
			elif nom == "righas" and Quete.caravane_ouverte(jeu):
				Quete.ouvrir_caravane(jeu)
			else:
				Rue._dire(jeu, p, "Rimbaud, commis de Bardey",
					"Rimbaud attend à l'ombre, sa sacoche en travers de la poitrine. « L'abban ne veut pas partir. Voyez Righas, ou l'abban lui-même. »",
					[["Plus tard", func(): pass]])
		"abban":
			if Quete.caravane_ouverte(jeu):
				Quete.ouvrir_caravane(jeu)
			elif _caravane(jeu) == "partie":
				Rue._dire(jeu, p, "L'abban, guide issa",
					"L'abban regarde charger les chameaux. « Nous partons. Dites au Français de se presser. »",
					[["Bonne route", func(): pass]])
			else:
				Rue._dire(jeu, p, "L'abban, guide issa",
					"Il ne lève pas les yeux. « J'attends une caravane pour Harar. »",
					[["Plus tard", func(): pass]])
		"pacha":
			if Quete.caravane_ouverte(jeu):
				Quete.voir_pacha(jeu)
			else:
				Rue._dire(jeu, p, "Abou Bakr pacha, gouverneur de Zeila",
					"Le gouverneur vous salue d'un signe de tête. « Les caravanes de Harar passent par chez moi, capitaine. »",
					[["Plus tard", func(): pass]])
		"agent_bardey":
			if Quete.commande(jeu) == "ballots":
				Quete.magasin_zeila(jeu)
			elif Quete.lettre_attend(jeu) == "commis":
				Quete.confier_lettre(jeu)
			else:
				Rue._dire(jeu, p, "Le commis de Bardey à Zeila",
					"Il écrit dans son registre. « Le café de Harar descend par caravane. La maison l'envoie à Aden. »",
					[["Plus tard", func(): pass]])
		"houmed":
			Rue._dire(jeu, p, "Houmed, marchand de sel",
				"« Le sel du lac Assal. Je le vends à Tadjourah, et ici quand Abdi en veut. »",
				[["Plus tard", func(): pass]])
	return true


## Gwendal (22 déc., 13 h 29) : « je n'ai pas vu Rimbaud ni Righas une fois emmenés à Zeila ».
## Ils débarquent avec nous : tant que la traversée n'est pas réglée, ils attendent sur la plage,
## près de la barque ; ensuite ils rejoignent le caravansérail (places de Codex).
const SUR_LA_PLAGE := {
	"Expedition": [Vector2(1.7, -3.2), -0.49],
	"Righas": [Vector2(-1.5, -3.6), 0.39],
}
const REPERES := {"Expedition": "pnj_rimbaud", "Righas": "pnj_righas"}


static func deplaces(jeu: Node) -> Dictionary:
	## Qui change de place selon la quête (port3d.gd attend que le joueur ne le voie plus)
	var plage: bool = jeu.quete.etat == "a_bord"
	return {"rimbaud": plage, "righas": plage}


static func placer(scene: Node, jeu: Node) -> void:
	var plage: bool = jeu.quete.etat == "a_bord"
	var marche = scene.get_script().get_script_constant_map().get("MARCHE")
	for nom in SUR_LA_PLAGE:
		if nom == "Expedition" and scene.get("trajet") != null:
			continue   # il marche déjà vers la ville
		var n: Node3D = scene.get_node_or_null(nom)
		var rep: Node3D = scene.get_node_or_null("Reperes/" + REPERES[nom])
		if n == null or rep == null:
			continue   # (dans la barque pendant l'arrivée : voir barque())
		if not n.has_meta("place_codex"):
			n.set_meta("place_codex", [n.position, n.rotation.y, rep.position, rep.rotation.y])
		var orig: Array = n.get_meta("place_codex")
		if plage:
			var p: Vector2 = SUR_LA_PLAGE[nom][0]
			var y: float = marche.hauteur(p) if marche else 0.0
			n.position = Vector3(p.x, y, p.y)
			n.rotation.y = SUR_LA_PLAGE[nom][1]
			rep.position = n.position
			rep.rotation.y = n.rotation.y
		else:
			n.position = orig[0]
			n.rotation.y = orig[1]
			rep.position = orig[2]
			rep.rotation.y = orig[3]


## Gwendal (0.14.10) : « Rimbaud et Righas sont déjà sur la plage quand je débarque ». Ils voyagent
## avec le capitaine : pendant que la barque approche, ils y sont debout, et ils mettent pied à
## terre avec lui, à trois pas du débarcadère. (Assis et ramant, ou marchant : Humain commun, Codex #85.)
const DANS_LA_BARQUE := {"Expedition": Vector3(1.25, 0.12, 0.15), "Righas": Vector3(-1.1, 0.12, -0.1)}


static func barque(scene: Node, jeu: Node, dans: bool) -> void:
	if jeu.quete.etat != "a_bord":
		return
	var b: Node3D = scene.get_node_or_null("Barque")
	if b == null:
		return
	for nom in DANS_LA_BARQUE:
		var n: Node3D = scene.get_node_or_null(nom)
		if n == null:
			n = b.get_node_or_null(nom)
		if n == null:
			continue
		if dans and n.get_parent() != b:
			n.reparent(b, false)
			n.position = DANS_LA_BARQUE[nom]
			n.rotation = Vector3(0, PI, 0)
		elif not dans and n.get_parent() == b:
			n.reparent(scene, false)
	if not dans:
		placer(scene, jeu)
