class_name Journal
extends Node
## Journal de partie (Gwendal, 22 déc., 19 h 44) : « tu saurais ce que j'ai fait, les missions
## accomplies, les personnages rencontrés, les évènements du jeu déclenchés ».
## Un fichier par séance, dans « Rimbaud - à envoyer » sur le Bureau, réécrit au fil du jeu
## (rien n'est perdu si le jeu s'arrête) : résumé en haut, détail ensuite.
## F5 = « signaler ici » : marque l'endroit dans le journal et prend une photo JPEG.
## Rien n'est envoyé par Internet.

static var actif: Journal = null

var jeu: Node
var debut_ms := 0
var horodatage := ""
var chemin := ""
var dossier_photos := ""
var lignes: Array[String] = []
var _sale := false
var _dernier := {}            # dernier état vu (lieu, écran, argent, missions, cale)
var _thalers_depart := 0
var lieux_vus: Array[String] = []
var rencontres: Array[String] = []
var choix_faits := 0
var signalements := 0
var erreurs := 0
var fluidite_min := 999.0
var _lent := 0.0
var _lent_note := -999.0
var _fen_t := 0.0
var _fen_n := 0
var _fen_charge := false


## Le dossier d'envoi : le même pour le journal et l'essai de fluidité F10
static func dossier_envoi() -> String:
	var d := OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP)
	if d == "" or not DirAccess.dir_exists_absolute(d):
		d = OS.get_environment("HOME")
	if d == "":
		d = OS.get_user_data_dir()
	d = d.path_join("Rimbaud - à envoyer")
	DirAccess.make_dir_recursive_absolute(d)
	return d


## Une ligne du journal, appelée de partout dans le jeu (rencontres, choix, annonces…)
static func noter(texte: String) -> void:
	if actif:
		actif._ajouter(texte)


class _Erreurs extends Logger:
	var j: Journal
	func _log_error(fonction: String, fichier: String, ligne: int, code: String, raison: String, _editeur: bool, type: int, _pile: Array[ScriptBacktrace]) -> void:
		if type == ERROR_TYPE_WARNING:
			return
		var t := raison if raison != "" else code
		j.call_deferred("_erreur", "%s (%s:%d %s)" % [t, fichier.get_file(), ligne, fonction])
	func _log_message(_m: String, _e: bool) -> void:
		pass


func _ready() -> void:
	actif = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	debut_ms = Time.get_ticks_msec()
	var t := Time.get_datetime_dict_from_system()
	horodatage = "%04d-%02d-%02d-%02dh%02d" % [t.year, t.month, t.day, t.hour, t.minute]
	var d := dossier_envoi()
	chemin = d.path_join("journal-%s.txt" % horodatage)
	dossier_photos = d.path_join("journal-%s-photos" % horodatage)
	_thalers_depart = jeu.thalers
	_erreurs_vues = _Erreurs.new()
	_erreurs_vues.j = self
	OS.add_logger(_erreurs_vues)
	if _suite.is_empty():
		_ajouter("Début de la partie, version %s." % _version())
	else:
		# Un moment choisi dans le menu de test (F2) : la même séance continue dans le même fichier
		for k in _suite:
			set(k, _suite[k])
		_suite = {}
	_observer()


const GARDE := ["debut_ms", "horodatage", "chemin", "dossier_photos", "lignes", "lieux_vus", "rencontres", "choix_faits",
	"signalements", "erreurs", "fluidite_min", "_blocages", "_blocage_max", "memoire_video_max", "memoire_vive_max"]
static var _suite := {}   # la séance à continuer après le menu de test
var _erreurs_vues: Logger


func passer_la_main() -> void:
	## Avant de relancer la partie (menu de test) : le prochain journal reprend celui-ci
	for k in GARDE:
		_suite[k] = get(k)


func _exit_tree() -> void:
	if _erreurs_vues:
		OS.remove_logger(_erreurs_vues)
		_erreurs_vues = null
	if actif == self:
		if _suite.is_empty():
			_ajouter("Fin de la séance.")
		_ecrire()
		actif = null


func _version() -> String:
	var v := OS.get_executable_path().get_base_dir().path_join("version.txt")
	if FileAccess.file_exists(v):
		return FileAccess.get_file_as_string(v).strip_edges()
	return "de travail"


func _quand() -> String:
	var s := (Time.get_ticks_msec() - debut_ms) / 1000
	var lieu: String = jeu.lieu if jeu.ecran == jeu.port else "en mer"
	return "%02d:%02d | %s | %s" % [s / 60, s % 60, jeu.date_texte(), lieu]


func _ajouter(texte: String) -> void:
	if lignes.size() > 0 and lignes[-1].ends_with("| " + texte):
		return   # même annonce répétée
	lignes.append("%s | %s" % [_quand(), texte])
	_sale = true


func _erreur(texte: String) -> void:
	erreurs += 1
	if erreurs <= 50:
		_ajouter("ERREUR du jeu : " + texte)


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F5:
		get_viewport().set_input_as_handled()
		_signaler()


func _signaler() -> void:
	signalements += 1
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(dossier_photos)
	var photo := dossier_photos.path_join("signalement-%d.jpg" % signalements)
	var img := get_viewport().get_texture().get_image()
	var ok := img.save_jpg(photo, 0.9) == OK
	var ou := ""
	var q = jeu.port.quai_couche if jeu.ecran == jeu.port else null
	if q and q.has_method("_position_joueur"):
		var p = q._position_joueur()
		ou = " (à pied, position %s)" % str(p)
	_ajouter("★ SIGNALÉ ICI n° %d%s, photo %s" % [signalements, ou, photo.get_file() if ok else "impossible"])
	_zip_vite = true
	_ecrire()
	if jeu.ecran == jeu.port:
		jeu.port.annoncer("Signalé n° %d : noté dans le journal, photo prise." % signalements)


func _process(_delta: float) -> void:
	# Le vrai temps entre deux images : Godot plafonne delta à 0,13 s, et le journal ne voyait donc
	# jamais moins de 7 images/s, ni les blocages (Gwendal, 0.14.12).
	var us := Time.get_ticks_usec()
	var duree := (us - _image_us) / 1000000.0 if _image_us > 0 else 0.0
	_image_us = us
	var travail := travail_du_jeu()
	if duree >= BLOCAGE:
		_blocages += 1
		_blocage_max = maxf(_blocage_max, duree)
		if _blocages <= 60:
			_ajouter("BLOCAGE : une image a duré %.1f s%s. %s" % [duree, _pourquoi(travail, duree), _memoire()])
	_travail = travail
	# Chute de fluidité : moins de 6 images/s pendant 3 s de suite (une note par minute au plus).
	# Compté par secondes pleines ; une image de plus de 0,5 s est un chargement ou un blocage, noté à part.
	_fen_t += duree
	_fen_n += 1
	_fen_charge = _fen_charge or duree > 0.5
	if _fen_t < 1.0:
		return
	var ips: float = _fen_n / _fen_t
	var valable := not _fen_charge
	_lent = _lent + _fen_t if ips < 6 else 0.0
	_fen_t = 0.0
	_fen_n = 0
	_fen_charge = false
	if valable:
		fluidite_min = minf(fluidite_min, ips)
	var maintenant := us / 1000000.0
	if _lent >= 3.0 and maintenant - _lent_note > 60.0:
		_lent_note = maintenant
		_ajouter("Fluidité basse : %.1f images/s. %s" % [ips, _memoire()])
	if maintenant - _memoire_note > 60.0:
		_memoire_note = maintenant
		_ajouter(_memoire())
	_observer()
	if _sale:
		_ecrire()


const BLOCAGE := 1.5     # secondes
var _travail := {}       # compteurs du système à l'image d'avant


static func travail_du_jeu() -> Dictionary:
	## Ce que le système dit du jeu : temps de calcul (s) et pages relues sur le disque.
	## Vide hors de Linux.
	var f := FileAccess.open("/proc/self/stat", FileAccess.READ)
	if f == null:
		return {}
	var l := f.get_line()
	var c := l.substr(l.rfind(")") + 2).split(" ")   # le 1er champ ici est l'état (champ 3 de proc)
	if c.size() < 13:
		return {}
	return {"disque": c[9].to_int(), "calcul": c[11].to_int() / 100.0, "systeme": c[12].to_int() / 100.0}


func _pourquoi(travail: Dictionary, duree: float) -> String:
	## Sans cela, impossible de dire de loin si le jeu calculait, lisait le disque ou attendait la carte
	if travail.is_empty() or _travail.is_empty():
		return ""
	var calcul: float = travail.calcul - _travail.calcul
	var systeme: float = travail.systeme - _travail.systeme
	var disque: int = travail.disque - _travail.disque
	var t := " (calcul du jeu %.1f s, système %.1f s, %d pages relues sur le disque" % [calcul, systeme, disque]
	if not get_window().has_focus():
		t += ", fenêtre à l'arrière-plan"
	if disque > 300:
		return t + " : la mémoire du PC débordait)"
	if calcul + systeme > duree * 0.7:
		return t + " : le jeu préparait quelque chose)"
	return t + " : le jeu attendait la carte graphique ou le PC)"
var _image_us := 0
var _blocages := 0
var _blocage_max := 0.0
var _memoire_note := 0.0
var memoire_video_max := 0
var memoire_vive_max := 0


static func _lignes(chemin: String, cles: Array) -> Dictionary:
	## Les fichiers de /proc n'ont pas de taille : on les lit ligne par ligne (Mo)
	var r := {}
	var f := FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return r
	for i in 80:
		var l := f.get_line()
		if l == "":
			break
		var nom := l.get_slice(":", 0)
		if nom in cles:
			r[nom] = int(l.get_slice(":", 1).to_int() / 1024.0)
	return r


## Mémoire vive, en Mo : {"jeu", "libre"}. Hors de Linux, le système ne dit pas ce que prend le jeu :
## on compte ce que le PC a perdu depuis le lancement, à peu près.
static var _libre_au_depart := 0


static func memoire_vive() -> Dictionary:
	var moi := _lignes("/proc/self/status", ["VmRSS", "VmSwap"])
	if not moi.is_empty():
		return {"jeu": moi.get("VmRSS", 0) + moi.get("VmSwap", 0), "libre": _lignes("/proc/meminfo", ["MemAvailable"]).get("MemAvailable", 999999)}
	var pc := OS.get_memory_info()
	var libre := int(pc.get("free", -1) / 1048576.0)
	if libre <= 0:
		return {"jeu": 0, "libre": 999999}
	_libre_au_depart = maxi(_libre_au_depart, libre)
	return {"jeu": _libre_au_depart - libre, "libre": libre}


func _memoire() -> String:
	## Mémoire de la carte graphique et mémoire vive : ce qui a bloqué le PC de Gwendal (0.14.12)
	var video := int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)
	memoire_video_max = maxi(memoire_video_max, video)
	var jeu_mo := _lignes("/proc/self/status", ["VmRSS", "VmSwap"])
	var pc := _lignes("/proc/meminfo", ["MemAvailable", "SwapTotal", "SwapFree"])
	var vive := memoire_vive()
	memoire_vive_max = maxi(memoire_vive_max, vive.jeu)
	var t := "Mémoire : carte graphique %d Mo" % video
	if jeu_mo.has("VmRSS"):
		t += ", jeu %d Mo (dont %d sur le disque)" % [vive.jeu, jeu_mo.get("VmSwap", 0)]
	elif vive.jeu > 0:
		t += ", jeu %d Mo environ, PC %d Mo libres" % [vive.jeu, vive.libre]
	if pc.has("MemAvailable"):
		t += ", PC %d Mo libres, disque d'échange %d Mo utilisés" % [pc.MemAvailable, pc.get("SwapTotal", 0) - pc.get("SwapFree", 0)]
	return t + "."


func _observer() -> void:
	## Ce qui change dans la partie, vu de l'extérieur : rien à brancher ailleurs
	var lieu: String = jeu.lieu
	var ecran := "port" if jeu.ecran == jeu.port else "carte"
	if ecran == "port" and (_dernier.get("ecran", "") != "port" or _dernier.get("lieu", "") != lieu):
		_ajouter("Arrivée au port : %s. %s" % [lieu.capitalize(), _memoire()])
		if not lieu in lieux_vus:
			lieux_vus.append(lieu)
	elif ecran == "carte" and _dernier.get("ecran", "") == "port":
		_ajouter("Départ en mer depuis %s." % String(_dernier.get("lieu", "")).capitalize())
	var a_pied: bool = jeu.ecran == jeu.port and jeu.port.quai_couche != null
	if ecran == "port" and _dernier.get("ecran", "") == "port" and _dernier.get("a_pied", false) != a_pied:
		_ajouter("À pied sur le quai." if a_pied else "Retour à la vue du port.")
	var argent: int = jeu.thalers
	if _dernier.has("argent") and _dernier.argent != argent:
		_ajouter("Argent : %d → %d thalers (%+d)." % [_dernier.argent, argent, argent - _dernier.argent])
	var cale: Dictionary = jeu.cale.duplicate(true)
	if _dernier.has("cale") and _dernier.cale != cale:
		_ajouter("Cale : %s." % _texte_cale(cale))
	var quete: Dictionary = jeu.quete.duplicate(true)
	if _dernier.has("quete"):
		for k in quete:
			if MISSIONS.has(k) and (not _dernier.quete.has(k) or _dernier.quete[k] != quete[k]):
				_ajouter("Mission « %s » : %s → %s." % [MISSIONS[k], _etat(_dernier.quete.get(k, "")), _etat(quete[k])])
	_dernier = {"ecran": ecran, "lieu": lieu, "a_pied": a_pied, "argent": argent, "cale": cale, "quete": quete}


## Les missions et leurs états, en clair (le reste de jeu.quete est du détail technique)
const MISSIONS := {
	"etat": "Le commis de Bardey", "caravane": "La caravane de Zeila", "commande": "La commande de Harar",
	"foire": "Les moutons de Berbera", "fugitif": "Tolosa", "rachat": "Le rachat du sambouk",
}
const ETATS := {
	"": "pas commencée", "rumeur": "on en parle", "offre": "proposée", "achat": "en cours",
	"a_bord": "à bord", "faite": "réussie", "livree": "réussie", "refusee": "refusée",
	"manquee": "manquée", "passee": "confiée à un autre nakhoda", "retenue": "retenue", "partie": "partie", "dattes": "dattes à rapporter",
	"cache": "caché à bord", "affranchi": "racheté, à bord", "libre": "libre à Aden",
	"rendu": "rendu à la plage", "repris": "repris par son maître",
	"lettre": "lettre à porter", "ballots": "ballots à porter", "cafe": "café à rapporter",
	"vendue": "café vendu ailleurs", "ratee": "manquée",
	"comptant": "sambouk racheté comptant", "pret": "sambouk racheté avec le prêt de Nusserwanjee",
	"bardey": "sambouk racheté avec l'avance de Bardey",
}


func _etat(v) -> String:
	return ETATS.get(str(v), _court(v))


func _court(v) -> String:
	var t := str(v)
	return t if t.length() <= 80 else t.substr(0, 77) + "…"


func _texte_cale(cale: Dictionary) -> String:
	var l: Array[String] = []
	for k in cale:
		if int(cale[k]) != 0:
			l.append("%s %d" % [k, int(cale[k])])
	return ", ".join(l) if l.size() > 0 else "vide"


func _ecrire() -> void:
	_sale = false
	var s := (Time.get_ticks_msec() - debut_ms) / 1000
	var r: Array[String] = []
	r.append("JOURNAL DE PARTIE — ADEN, Je est un autre — version %s" % _version())
	if signalements > 0:
		r.append("À envoyer : %s.zip (journal et photos dans un seul fichier)." % chemin.get_basename().get_file())
	r.append("Séance du %s, durée %d min %02d s. Date du jeu : %s." % [horodatage, s / 60, s % 60, jeu.date_texte()])
	r.append("")
	r.append("RÉSUMÉ")
	r.append("- Ports visités : %s." % (", ".join(lieux_vus.map(func(x): return x.capitalize())) if lieux_vus.size() > 0 else "aucun"))
	r.append("- Rencontres : %s." % (", ".join(rencontres) if rencontres.size() > 0 else "aucune"))
	r.append("- Choix faits dans les rencontres : %d." % choix_faits)
	var m: Array[String] = []
	for k in MISSIONS:
		if jeu.quete.has(k) and str(jeu.quete[k]) != "":
			m.append("%s : %s" % [MISSIONS[k], _etat(jeu.quete[k])])
	r.append("- Missions : %s." % ("; ".join(m) if m.size() > 0 else "aucune"))
	r.append("- Argent : %d au départ, %d maintenant. Cale : %s." % [_thalers_depart, jeu.thalers, _texte_cale(jeu.cale)])
	r.append("- Signalements (F5) : %d. Erreurs du jeu : %d. Fluidité la plus basse : %s images/s." % [signalements, erreurs, "?" if fluidite_min > 900 else str(int(fluidite_min))])
	r.append("- Mémoire la plus haute : carte graphique %d Mo, jeu %d Mo. Blocages de plus de %.1f s : %d (le plus long : %.1f s)." % [memoire_video_max, memoire_vive_max, BLOCAGE, _blocages, _blocage_max])
	var pas_vus := _pas_vus()
	if pas_vus.size() > 0:
		r.append("- Pas encore vu : %s." % ", ".join(pas_vus))
	r.append("")
	r.append("DÉTAIL (temps réel | date du jeu | lieu | ce qui s'est passé)")
	r.append_array(lignes)
	_texte = "\n".join(r) + "\n"
	var f := FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		chemin = OS.get_user_data_dir().path_join(chemin.get_file())
		f = FileAccess.open(chemin, FileAccess.WRITE)
	if f:
		f.store_string(_texte)
		f.close()
	if signalements > 0 and (Time.get_ticks_msec() - _zip_ms > 20000 or not is_inside_tree() or _zip_vite):
		_paquet()


var _texte := ""
var _zip_ms := -999999
var _zip_vite := false


func _paquet() -> void:
	## Un seul fichier à envoyer : le journal et ses photos réunis (journal-<date>.zip)
	_zip_ms = Time.get_ticks_msec()
	_zip_vite = false
	var z := ZIPPacker.new()
	if z.open(chemin.get_basename() + ".zip") != OK:
		return
	z.start_file(chemin.get_file())
	z.write_file(_texte.to_utf8_buffer())
	z.close_file()
	for i in range(1, signalements + 1):
		var photo := dossier_photos.path_join("signalement-%d.jpg" % i)
		if FileAccess.file_exists(photo):
			z.start_file("photos/" + photo.get_file())
			z.write_file(FileAccess.get_file_as_bytes(photo))
			z.close_file()
	z.close()


func _pas_vus() -> Array[String]:
	var l: Array[String] = []
	for p in ["aden", "zeila", "tadjourah", "berbera"]:
		if not p in lieux_vus:
			l.append("port de " + p.capitalize())
	if str(jeu.quete.get("etat", "")) != "faite":
		l.append("fin de la mission du commis de Bardey")
	return l


## Appelé par les rencontres (scripts/rencontre.gd)
static func rencontre(titre: String) -> void:
	if actif:
		if titre != "" and not titre in actif.rencontres:
			actif.rencontres.append(titre)
		actif._ajouter("Rencontre : %s." % titre)


static func choix(titre: String, libelle: String) -> void:
	if actif:
		actif.choix_faits += 1
		actif._ajouter("Choix « %s » (%s)." % [libelle.strip_edges(), titre])
