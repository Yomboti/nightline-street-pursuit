extends RefCounted
class_name NightlineVehicleCatalog

# Identidad y asociación canónica. No inventar potencia, clase, fabricante,
# dimensiones ni comportamiento: esos datos requieren el Entregable D.
const VEHICLES := {
	"CAR-01":{"name":"Kovak M4 Usado","driver":"CHAR-01","name_status":"propuesta_biblia","class":"D","segment":"compacto urbano 3 puertas","ic":185,"drive":"FWD","transmission":"5M","engine":"Kovak L4 1.8","power_cv":138,"torque_nm":172,"weight_kg":1080,"stats":{"accel":36,"top_speed":38,"braking":40,"grip":44,"stability":46,"nitro":35,"drift":42},"design_status":"blockout_procedural"},
	"CAR-02":{"name":"Vanta R6","driver":"CHAR-04","name_status":"canon","class":"A","segment":"deportivo coupe de precision","ic":615,"drive":"AWD 30/70","transmission":"7DCT","engine":"Vanta T6 3.0 biturbo","power_cv":435,"torque_nm":540,"weight_kg":1390,"stats":{"accel":76,"top_speed":78,"braking":80,"grip":82,"stability":79,"nitro":72,"drift":78},"design_status":"blockout_procedural"},
	"CAR-03":{"name":"Kairo S","driver":"CHAR-03","name_status":"canon","class":"B","segment":"coupe deportivo tuner urbano","ic":460,"drive":"RWD","transmission":"6M","engine":"Kairo 2.2T","power_cv":285,"torque_nm":365,"weight_kg":1220,"stats":{"accel":62,"top_speed":63,"braking":60,"grip":58,"stability":56,"nitro":66,"drift":84},"design_status":"blockout_procedural"},
	"CAR-04":{"name":"Bastion XR","driver":"CHAR-09","name_status":"canon","class":"B alta","segment":"muscle coupe industrial moderno","ic":535,"drive":"RWD","transmission":"8AT","engine":"Bastion V8 5.8 SC","power_cv":515,"torque_nm":680,"weight_kg":1690,"stats":{"accel":74,"top_speed":76,"braking":62,"grip":60,"stability":72,"nitro":75,"drift":70},"design_status":"blockout_procedural"},
	"CAR-05":{"name":"Solara GT","driver":"CHAR-08","name_status":"canon","design_status":"pendiente_entregable_D"},
	"CAR-06":{"name":"Aster RS","driver":"CHAR-10","name_status":"canon","design_status":"pendiente_entregable_D"},
	"CAR-07":{"name":"Nomad V8","driver":"CHAR-11","name_status":"canon","design_status":"pendiente_entregable_D"},
	"CAR-08":{"name":"Belluno Corsa","driver":"CHAR-12","name_status":"canon","design_status":"pendiente_entregable_D"},
	"CAR-09":{"name":"Blackline Vector","driver":"CHAR-13","name_status":"canon","design_status":"pendiente_entregable_D"}
}

static func get_vehicle(vehicle_id: String) -> Dictionary:
	return VEHICLES.get(vehicle_id, {}).duplicate(true)

static func get_all_ids() -> PackedStringArray:
	return PackedStringArray(VEHICLES.keys())
