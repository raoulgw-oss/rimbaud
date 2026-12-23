extends SceneTree
## Portrait du berger de l'Ogaden : le personnage de l'atelier devant son troupeau, à Berbera.
## xvfb-run godot --rendering-method gl_compatibility -s portrait.gd -- berger.res berger.png sortie.png
const TAILLE := Vector2i(960, 1200)


func _initialize() -> void:
	_faire.call_deferred()


func _faire() -> void:
	var a := OS.get_cmdline_user_args()
	var v := SubViewport.new()
	v.size = TAILLE
	v.own_world_3d = true
	v.msaa_3d = Viewport.MSAA_8X
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var e := WorldEnvironment.new()
	e.environment = Environment.new()
	e.environment.background_mode = Environment.BG_SKY
	e.environment.sky = Sky.new()
	var ciel := ShaderMaterial.new()
	ciel.shader = Shader.new()
	ciel.shader.code = "shader_type sky;
float h(vec2 p){return fract(sin(dot(p,vec2(12.9,78.2)))*43758.5);}
float b(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void sky(){float y=EYEDIR.y;vec3 c=mix(vec3(.84,.76,.66),vec3(.30,.50,.72),smoothstep(-.03,.26,y));
vec2 q=vec2(atan(EYEDIR.x,-EYEDIR.z)*3.,y*13.);float n=b(q)*.5+b(q*2.1)*.3+b(q*4.3)*.2;c=mix(c,vec3(.97,.90,.80),.85*smoothstep(.42,.66,n)*smoothstep(.0,.08,y));COLOR=c;}"
	e.environment.sky.sky_material = ciel
	e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.environment.ambient_light_color = Color(.70, .74, .85)
	e.environment.ambient_light_energy = .46
	v.add_child(e)
	for l in [[Vector3(-34, 42, 0), Color(1, .92, .80), .86, true], [Vector3(-16, -138, 0), Color(1, .74, .50), .42, false]]:
		var s := DirectionalLight3D.new()
		s.rotation_degrees = l[0]
		s.light_color = l[1]
		s.light_energy = l[2]
		s.shadow_enabled = l[3]
		s.directional_shadow_max_distance = 12.0
		v.add_child(s)
	var sol := MeshInstance3D.new()
	sol.mesh = PlaneMesh.new()
	sol.mesh.size = Vector2(300, 300)
	var sable := ShaderMaterial.new()
	sable.shader = Shader.new()
	sable.shader.code = "shader_type spatial;render_mode specular_disabled;varying vec3 p;
float h(vec2 q){return fract(sin(dot(q,vec2(12.9,78.2)))*43758.5);}
float b(vec2 q){vec2 i=floor(q),f=fract(q);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void vertex(){p=VERTEX;}void fragment(){float n=b(p.xz*.6)*.6+b(p.xz*3.)*.4;float d=smoothstep(8.,70.,length(p.xz));vec3 c=mix(vec3(.62,.46,.30),vec3(.78,.62,.43),n);ALBEDO=mix(c,vec3(.86,.72,.55),d);}"
	sol.material_override = sable
	v.add_child(sol)
	# Troupeau : le mouton du jeu, sa propre matière
	var code := FileAccess.get_file_as_string("res://art/ports/aden/cargaison.gd")
	var debut := code.find("shader_type spatial;", code.find("animaux.shader"))
	var laine := ShaderMaterial.new()
	laine.shader = Shader.new()
	laine.shader.code = code.substr(debut, code.find("\"\"\"", debut) - debut)
	laine.set_shader_parameter("poil", load("res://art/ports/aden/t3.png"))
	var g := RandomNumberGenerator.new()
	g.seed = 5
	for i in 190:
		var m := MeshInstance3D.new()
		m.mesh = load("res://art/bibliotheque/animaux/mouton.res")
		m.material_override = laine
		var z := -2.4 - 60.0 * pow(i / 190.0, 2.0)
		m.position = Vector3(g.randf_range(-.36, .36) * absf(z - 1.8), 0, z)
		m.rotation.y = g.randf_range(-2.4, 2.4)
		v.add_child(m)
	var p := MeshInstance3D.new()
	p.mesh = load(a[0]) if a[0].begins_with("res:") else ResourceLoader.load(a[0])
	var peint := ShaderMaterial.new()
	peint.shader = Shader.new()
	peint.shader.code = "shader_type spatial;render_mode cull_disabled,specular_schlick_ggx;uniform sampler2D visage:filter_linear_mipmap;uniform sampler2D fibre:repeat_enable,filter_linear_mipmap;varying vec3 p;
void vertex(){p=VERTEX;}void fragment(){vec3 t=texture(visage,UV).rgb*.86;float f=texture(fibre,vec2(p.x+.7*p.z,p.y)*9.).r+.6*texture(fibre,vec2(p.y,p.x+p.z)*2.3).r-1.2;vec3 c=mix(COLOR.rgb*(1.+.22*f),t,COLOR.a);ALBEDO=pow(c,vec3(1.52,1.44,1.38))*1.04;ROUGHNESS=.72;SPECULAR=.25;BACKLIGHT=vec3(.03,.012,.008);}"
	peint.set_shader_parameter("visage", ImageTexture.create_from_image(Image.load_from_file(a[1])))
	peint.set_shader_parameter("fibre", load("res://art/ports/aden/t1.png"))
	p.material_override = peint
	v.add_child(p)
	var c := Camera3D.new()
	v.add_child(c)
	c.fov = 23.5
	c.position = Vector3(.22, 1.60, 1.72)
	c.look_at(Vector3(.0, 1.435, 0))
	c.make_current()
	for i in 6:
		await process_frame
	v.get_texture().get_image().save_png(a[2])
	quit()
