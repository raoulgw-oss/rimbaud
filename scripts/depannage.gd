extends RefCounted
## Bourse vide : le marchand du port confie dix sacs à porter à un confrère d'un autre port, et le
## port se paie à l'arrivée (règle du commerce acceptée par Gwendal, 23 déc. ; revue, défaut 6 :
## « 0 thaler sans issue »). On ne peut pas perdre : on y gagne juste de quoi repartir.

const Rencontre := preload("res://scripts/rencontre.gd")
const SACS := 10
const PAYE := 20


static func confie(jeu: Node) -> Dictionary:
	return jeu.quete.get("confie", {})


static func fret(jeu: Node) -> int:
	return SACS if not confie(jeu).is_empty() else 0


static func sacs(jeu: Node, sorte: String) -> int:
	## Pour les montrer sur le pont du sambouk
	return SACS if confie(jeu).get("sorte", "") == sorte else 0


static func nom(port: String) -> String:
	return String(Reglages.MARCHES[port].marchand).get_slice(",", 0)


static func a_sec(jeu: Node, port: String) -> bool:
	## Ni de quoi acheter un seul sac, ni rien à vendre, ni affaire en cours dans la cale
	return not jeu.fini and confie(jeu).is_empty() and jeu.sacs() == 0 \
		and int(jeu.thalers) < jeu.commerce.prix_vente(port, jeu.jour()) \
		and jeu.quete.etat != "a_bord" and jeu.quete.get("foire", "") != "a_bord" \
		and jeu.cale_max() >= Reglages.CALE


static func destination(port: String) -> String:
	var sorte: String = Reglages.MARCHES[port].vend
	var mieux := ""
	for autre in Reglages.MARCHES:
		if autre != port and Reglages.prix_achat_de(autre, sorte) > (Reglages.prix_achat_de(mieux, sorte) if mieux != "" else 0):
			mieux = autre
	return mieux


static func au_comptoir(jeu: Node, port: String) -> bool:
	## Appelé quand on arrive devant le marchand. Vrai s'il a dit quelque chose avant de commercer.
	var c := confie(jeu)
	if not c.is_empty() and c.vers == port:
		jeu.quete.erase("confie")
		jeu.thalers += PAYE
		jeu.maj_bourse()
		_dire(jeu, port, "Les dix sacs sont arrivés",
			"%s compte les sacs un par un, puis pose les pièces sur le comptoir.\n\n« Dix, le compte y est. Voici vos %d thalers, capitaine. Avec cela, on recommence. »" % [nom(port), PAYE],
			[["Prendre les %d thalers" % PAYE, func(): jeu.port.ouvrir_marche.call_deferred()]])
		return true
	if not a_sec(jeu, port):
		return false
	var vers := destination(port)
	if vers == "":
		return false
	var sorte: String = Reglages.MARCHES[port].vend
	_dire(jeu, port, "La bourse vide",
		"%s regarde votre bourse plate et votre cale vide.\n\n« On ne laisse pas un nakhoda à terre. J'ai dix %s de %s promis à %s, à %s. Portez-les : il vous paiera %d thalers à l'arrivée. »" % [nom(port), Reglages.unite(sorte, 10), Reglages.MARCHANDISES[sorte], nom(vers), Geo.PORTS[vers].nom, PAYE],
		[["Charger les dix %s" % Reglages.unite(sorte, 10), func():
			jeu.quete["confie"] = {"sorte": sorte, "de": port, "vers": vers}
			jeu.maj_bourse()
			jeu.port.annoncer("Dix %s de %s chargés pour %s, à %s." % [Reglages.unite(sorte, 10), Reglages.MARCHANDISES[sorte], nom(vers), Geo.PORTS[vers].nom])],
		["Plus tard", func(): pass]])
	return true


static func consigne(jeu: Node) -> String:
	var c := confie(jeu)
	if c.is_empty():
		return ""
	return "Porter les dix %s de %s à %s, à %s (%d thalers)" % [Reglages.unite(c.sorte, 10), nom(c.de), nom(c.vers), Geo.PORTS[c.vers].nom, PAYE]


static func _dire(jeu: Node, port: String, titre: String, texte: String, choix: Array) -> void:
	var r := Rencontre.new()
	r.portrait_chemin = "res://art/portraits/%s.png" % Reglages.MARCHES[port].portrait
	r.titre = titre
	r.texte = texte
	r.choix = choix
	var couche := CanvasLayer.new()
	couche.layer = 12
	jeu.add_child(couche)
	couche.add_child(r)
	r.tree_exited.connect(couche.queue_free)
