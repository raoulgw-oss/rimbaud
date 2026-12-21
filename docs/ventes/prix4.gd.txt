extends SceneTree
## Comparer la réplique, le prix du bouton et le versement avec une cale de 20 unités.
## Sur une copie du jeu, lancer godot --path . -s res://prix4.gd.
var jeu
func _initialize(): go.call_deferred()
func go():
	jeu=load("res://scenes/jeu.tscn").instantiate()
	root.add_child(jeu)
	await create_timer(1.5).timeout
	var total=0
	var erreurs=0
	for id in Reglages.MARCHES:
		jeu.lieu=id
		jeu.port.construire(id)
		jeu.port.etat="a_quai"
		await process_frame
		for sorte in Reglages.sortes_achetees(id):
			jeu.cale={sorte:20}
			jeu.port.ouvrir_marche()
			var e=jeu.port.etal
			await process_frame
			for jour in [1,10,24]:
				for lot in [1,5,99]:
					jeu.commerce.saturation.clear()
					jeu.cale={sorte:20}
					jeu.thalers=100
					jeu.temps_jeu=jour*Reglages.SECONDES_PAR_JOUR
					e._cle_totaux=""
					e._maj_lots()
					e._annoncer_lot("nous",lot)
					var annonce=e.bulle_texte.text
					var btn=e.totaux.nous[[1,5,99].find(lot)][1].text
					var r=jeu.port.vendre(lot)
					total+=1
					if jeu.thalers != 100 + r[1] or r[0]!=min(lot,20) or not annonce.contains("donne %d thalers"%r[1]) or not (" "+btn).contains(" %d th"%r[1]):
						erreurs+=1
						print("ECART ",id," ",sorte," ",jour," ",lot," ",annonce," ",btn," ",r)
			e.visible=false
	print("MATRICE ",total," ",erreurs)
	quit(1 if erreurs else 0)
