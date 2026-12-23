extends RefCounted
## Une instance par interlocuteur. Entrée en radians dans le repère du corps.
var temps := 0.
var voix := 0.
var ouverture := 0.
var cap := 0.
var cible := 0.
var en_parole := false

func avancer(dt:float) -> Basis:
 temps += dt
 voix = move_toward(voix,1. if en_parole else 0.,dt*6.)
 cap = lerpf(cap,clampf(cible,-.81,.81),1.-exp(-7.*dt))
 # Syllabes irrégulières avec pauses. Pas de synchronisation phonétique.
 var phrase := smoothstep(-.91,-.36,cos(temps*2.65))
 var syllabe := .53+.34*sin(temps*25.+sin(temps*7.))+.13*sin(temps*41.)
 ouverture = voix*phrase*clampf(syllabe,0.,1.)
 var hochement := .008*sin(temps*1.92)+voix*(.025*sin(temps*6.1)+.017*ouverture)
 return Basis(Vector3.UP,cap+.019*voix*sin(temps*4.))*Basis(Vector3.RIGHT,hochement)
