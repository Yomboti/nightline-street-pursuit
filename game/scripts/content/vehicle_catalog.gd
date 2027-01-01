extends RefCounted
class_name NightlineVehicleCatalog

# Identidad y asociación canónica. No inventar potencia, clase, fabricante,
# dimensiones ni comportamiento: esos datos requieren el Entregable D.
const VEHICLES := {
	"CAR-01":{"name":"Compacto usado del protagonista","driver":"CHAR-01","name_status":"provisional","design_status":"pendiente_entregable_D"},
	"CAR-02":{"name":"Vanta R6","driver":"CHAR-04","name_status":"canon","design_status":"pendiente_entregable_D"},
	"CAR-03":{"name":"Kairo S","driver":"CHAR-03","name_status":"canon","design_status":"pendiente_entregable_D"},
	"CAR-04":{"name":"Bastion XR","driver":"CHAR-09","name_status":"canon","design_status":"pendiente_entregable_D"},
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
