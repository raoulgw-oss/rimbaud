extends SceneTree
## Range les images préparées (ombres du soleil au sol, dalles avec leur relief) pour le jeu.
func _initialize():
 for n in [["jour.png","jour_sol.res",Image.FORMAT_L8],["dalles_relief.png","dalles_relief.res",Image.FORMAT_RGBA8]]:
  var im=Image.load_from_file("/tmp/"+n[0])
  im.convert(n[2])
  im.generate_mipmaps()
  print(n[1]," ",ResourceSaver.save(ImageTexture.create_from_image(im),"res://art/ports/aden/"+n[1],ResourceSaver.FLAG_COMPRESS))
 quit()
