extends SceneTree
# Coupe du tissu à la ligne médiane du galon. Les pièces ont un unique os commun.
func _initialize():
 var m=load("res://bas28.res")
 var origine=m.surface_get_arrays(0)
 var source=m.get("_surfaces")[0]
 var ruban={}
 for i in origine[0].size():
  var p=origine[0][i]*1000.
  var u=Vector2((absf(p.x)-173.)/62.,(p.z-23.)/70.)
  for y in [208.,221.]:
   if absf(p.y-y)<9.01 and absf(u.length_squared()+pow((p.y-y)/9.,2.)-1.)<.0001:ruban[i]=y
 assert(ruban.size()==704)
 print("version,volume,cote,hauteur,coupes,marge_min_mm,hors_contour")
 for chemin in OS.get_cmdline_user_args():
  var mesh=load(chemin)
  var surf=mesh.get("_surfaces")[0]
  for k in ["index_data","lods","skin_data","attribute_data"]:assert(surf[k]==source[k])
  var a=mesh.surface_get_arrays(0)
  var idx=a[Mesh.ARRAY_INDEX]
  var nom="29" if chemin.begins_with("res://") else chemin.get_base_dir().get_file()
  for q in 2:
   var v=a[0] if not q else mesh.surface_get_blend_shape_arrays(0)[0][0]
   var base=origine[0] if not q else m.surface_get_blend_shape_arrays(0)[0][0]
   for i in v.size():
    if base[i].y<.189 or base[i].y>.247:assert(base[i]==v[i])
   for s in [-1,1]:
    var os=-1
    for y in [208.,221.]:
     var points=PackedVector2Array()
     for i in ruban:
      var p=v[i]*1000.
      if s*p.x<=0.:continue
      if os==-1:os=a[Mesh.ARRAY_BONES][4*i]
      assert(a[Mesh.ARRAY_WEIGHTS][4*i]==1. and a[Mesh.ARRAY_BONES][4*i]==os)
      if absf(p.y-y)<.01:points.append(Vector2(p.x,p.z))
     var hull=Geometry2D.convex_hull(points)
     assert(hull.size()==17)
     var marge=INF
     var hors=0
     var coupes=0
     for k in range(0,idx.size(),3):
      if ruban.has(idx[k]) or v[idx[k]].x*s<0.:continue
      for j in 3:
       var i=idx[k+j]
       var l=idx[k+(j+1)%3]
       var p=v[i]*1000.
       var b=v[l]*1000.
       if p.y>y or b.y<=y:continue
       for id in [i,l]:
        assert(a[Mesh.ARRAY_WEIGHTS][4*id]==1. and a[Mesh.ARRAY_BONES][4*id]==os)
       var u=p.lerp(b,(y-p.y)/(b.y-p.y))
       var pos=Vector2(u.x,u.z)
       var distance=INF
       for t in 16:distance=minf(distance,pos.distance_to(Geometry2D.get_closest_point_to_segment(pos,hull[t],hull[t+1])))
       if not Geometry2D.is_point_in_polygon(pos,hull):
        hors+=1
        distance=-distance
       marge=minf(marge,distance)
       coupes+=1
     print("%s,%d,%d,%.0f,%d,%.5f,%d"%[nom,q,s,y,coupes,marge,hors])
 quit()
