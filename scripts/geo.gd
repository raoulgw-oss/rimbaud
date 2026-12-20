class_name Geo
## Géographie de la carte marine : golfe d'Aden, de Bab el-Mandeb à Aden et Zeila.
## Les côtes sont simplifiées à partir des vraies latitudes et longitudes.

const LON_MIN := 42.0
const LON_MAX := 46.2
const LAT_MAX := 13.25
const LAT_MIN := 10.9
const TAILLE := Vector2(1280, 720)

static func px(lat: float, lon: float) -> Vector2:
	return Vector2((lon - LON_MIN) / (LON_MAX - LON_MIN) * TAILLE.x, (LAT_MAX - lat) / (LAT_MAX - LAT_MIN) * TAILLE.y)


static func ligne(points: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(px(p[0], p[1]))
	return out


# Côte d'Arabie, d'ouest en est (latitude, longitude)
const COTE_ARABIE := [
	[13.30, 43.24], [13.05, 43.27], [12.85, 43.33], [12.72, 43.44], [12.66, 43.56],
	[12.62, 43.78], [12.63, 43.95], [12.67, 44.15], [12.71, 44.40], [12.74, 44.60],
	[12.78, 44.74], [12.74, 44.80], [12.69, 44.86], [12.72, 44.90], [12.78, 44.91],
	[12.83, 44.93], [12.84, 44.97], [12.80, 44.98], [12.77, 44.99], [12.75, 45.03],
	[12.77, 45.07], [12.84, 45.10], [12.92, 45.22], [13.00, 45.40], [13.09, 45.60],
	[13.18, 45.85], [13.28, 46.10], [13.32, 46.30],
]

# Côte d'Afrique, du nord (mer Rouge) vers le sud-est (pays somali)
const COTE_AFRIQUE := [
	[13.30, 42.48], [13.10, 42.70], [12.90, 42.92], [12.72, 43.12], [12.55, 43.26],
	[12.30, 43.33], [12.10, 43.34], [11.98, 43.30], [11.95, 43.22], [11.88, 43.10],
	[11.80, 42.98], [11.78, 42.86], [11.72, 42.72], [11.62, 42.56], [11.55, 42.62],
	[11.53, 42.80], [11.56, 42.98], [11.60, 43.12], [11.55, 43.19], [11.47, 43.26],
	[11.40, 43.36], [11.35, 43.46], [11.31, 43.58], [11.21, 43.78], [11.06, 44.02],
	[10.92, 44.25], [10.80, 44.45], [10.70, 44.70], [10.60, 45.00], [10.70, 45.50],
	[10.86, 46.05], [10.92, 46.30],
]

const ILES := [
	{"nom": "Périm", "lat": 12.66, "lon": 43.42, "r": 7.0},
	{"nom": "", "lat": 12.47, "lon": 43.43, "r": 3.5},
	{"nom": "", "lat": 12.44, "lon": 43.46, "r": 3.0},
	{"nom": "", "lat": 11.72, "lon": 43.20, "r": 4.0},
	{"nom": "", "lat": 11.43, "lon": 43.53, "r": 4.5},
	{"nom": "", "lat": 11.46, "lon": 43.62, "r": 3.0},
]

# Hauts-fonds (eau turquoise), seulement pour l'image en version 0.4
const HAUTS_FONDS := [
	{"lat": 11.42, "lon": 43.55, "r": 34.0},
	{"lat": 11.50, "lon": 43.40, "r": 22.0},
	{"lat": 11.73, "lon": 43.22, "r": 18.0},
	{"lat": 12.55, "lon": 43.44, "r": 20.0},
]

const PORTS := {
	"aden": {"nom": "Aden", "lat": 12.765, "lon": 44.945, "sortie": [12.66, 44.93], "etiquette": Vector2(18, -40)},
	"zeila": {"nom": "Zeila", "lat": 11.40, "lon": 43.47, "sortie": [11.50, 43.62], "etiquette": Vector2(-30, 22)},
}

const ETIQUETTES := [
	{"texte": "ARABIE", "lat": 13.12, "lon": 44.30, "taille": 30},
	{"texte": "PAYS SOMALI", "lat": 11.12, "lon": 43.05, "taille": 26},
	{"texte": "Golfe d'Aden", "lat": 12.05, "lon": 44.70, "taille": 34, "eau": true},
	{"texte": "Bab el-Mandeb", "lat": 12.40, "lon": 43.80, "taille": 18, "eau": true},
	{"texte": "Golfe de Tadjoura", "lat": 11.69, "lon": 42.88, "taille": 14, "eau": true},
	{"texte": "Obock", "lat": 12.02, "lon": 43.42, "taille": 16},
	{"texte": "Tadjoura", "lat": 11.86, "lon": 42.75, "taille": 15},
	{"texte": "Périm", "lat": 12.70, "lon": 43.56, "taille": 15},
	{"texte": "Mer Rouge", "lat": 12.92, "lon": 43.08, "taille": 14, "eau": true},
]


static var _terres: Array[PackedVector2Array] = []

static func terres() -> Array[PackedVector2Array]:
	## Les deux grandes terres, fermées par les bords de la carte.
	if not _terres.is_empty():
		return _terres
	var arabie := ligne(COTE_ARABIE)
	arabie.append(Vector2(TAILLE.x + 60, -60))
	arabie.append(Vector2(-60, -60))
	arabie.append(px(13.30, 43.24))
	var afrique := ligne(COTE_AFRIQUE)
	afrique.append(Vector2(TAILLE.x + 60, TAILLE.y + 400))
	afrique.append(Vector2(-60, TAILLE.y + 400))
	afrique.append(Vector2(-60, -60))
	_terres = [arabie, afrique]
	return _terres


static func est_sur_terre(p: Vector2) -> bool:
	for poly in terres():
		if Geometry2D.is_point_in_polygon(p, poly):
			return true
	for ile in ILES:
		if p.distance_to(px(ile.lat, ile.lon)) < ile.r:
			return true
	return false
