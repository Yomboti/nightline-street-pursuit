extends RefCounted
class_name NightlineCityIdentity

# Identidad visual basada únicamente en los climas y paletas descritos en la Biblia.
# No fija fronteras, coordenadas ni escala mundial (pendientes en §21).
const PROFILES := {
	"LOC-MET": {"name":"Metrópolis","height_min":18.0,"height_max":46.0,"width_min":5.0,"width_max":8.0,"road":Color("#111821"),"sidewalk":Color("#30313a"),"palette":[Color("#202b3a"),Color("#382a3b"),Color("#1b3945"),Color("#34313b")],"window":Color("#27bde8"),"accent":Color("#e83e87"),"ground":Color("#20232b"),"vegetation":Color("#153b34"),"weather":"lluvia_intermitente","identity":"neon_vertical"},
	"LOC-COS": {"name":"Costa Azul","height_min":8.0,"height_max":20.0,"width_min":6.0,"width_max":10.0,"road":Color("#343b40"),"sidewalk":Color("#a99a83"),"palette":[Color("#d2b58a"),Color("#526c79"),Color("#9b795d"),Color("#d8c9ae")],"window":Color("#ffc879"),"accent":Color("#36a9c4"),"ground":Color("#77716a"),"vegetation":Color("#27634e"),"weather":"brisa_marina","identity":"coastal_harbor"},
	"LOC-IND": {"name":"Distrito Industrial","height_min":8.0,"height_max":23.0,"width_min":8.0,"width_max":13.0,"road":Color("#242729"),"sidewalk":Color("#55524c"),"palette":[Color("#45494b"),Color("#5b5148"),Color("#343e42"),Color("#71685c")],"window":Color("#f2a45a"),"accent":Color("#d76b39"),"ground":Color("#292c2e"),"vegetation":Color("#3a493d"),"weather":"humo_lluvia_metal","identity":"industrial_corridors"},
	"LOC-SIE": {"name":"Sierra Norte","height_min":11.0,"height_max":34.0,"width_min":5.0,"width_max":8.0,"road":Color("#30363a"),"sidewalk":Color("#686d70"),"palette":[Color("#626b72"),Color("#77766e"),Color("#45525c"),Color("#a0a29a")],"window":Color("#d5e5ef"),"accent":Color("#9bb8cb"),"ground":Color("#51585a"),"vegetation":Color("#314b42"),"weather":"niebla_nieve_ligera","identity":"mountain_passes"},
	"LOC-VAL": {"name":"Valle del Desierto","height_min":5.0,"height_max":15.0,"width_min":6.0,"width_max":11.0,"road":Color("#4c382c"),"sidewalk":Color("#92765b"),"palette":[Color("#a56f45"),Color("#c18a54"),Color("#76513c"),Color("#d0a36b")],"window":Color("#ffc16e"),"accent":Color("#d85e32"),"ground":Color("#76543b"),"vegetation":Color("#53603a"),"weather":"polvo_tormenta_arena","identity":"desert_outskirts"},
	"LOC-ANT": {"name":"Ciudad Antigua","height_min":7.0,"height_max":18.0,"width_min":5.0,"width_max":9.0,"road":Color("#3b3630"),"sidewalk":Color("#887b69"),"palette":[Color("#88745e"),Color("#a18d72"),Color("#665d52"),Color("#b5a184")],"window":Color("#f0c98d"),"accent":Color("#a64e37"),"ground":Color("#645b50"),"vegetation":Color("#40523d"),"weather":"noche_mercados_piedra","identity":"historic_stone"}
}

static func get_profile(city_id: String) -> Dictionary:
	return PROFILES.get(city_id, PROFILES["LOC-MET"]).duplicate(true)

static func get_city_ids() -> PackedStringArray:
	return PackedStringArray(PROFILES.keys())
