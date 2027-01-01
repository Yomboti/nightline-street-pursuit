extends RefCounted
class_name NightlineCampaignRegistry

const Chapter03Story = preload("res://scripts/content/chapter_03_story.gd")

# Registro de producción de los 40 eventos de la Fase 0.
# EV-01..EV-10 tienen desarrollo narrativo detallado en la Biblia disponible.
# EV-11..EV-40 conservan el alcance del esquema maestro; sus escenas y diálogos
# deben desarrollarse desde el canon antes de implementar misiones finales.
const EVENTS := [
	["EV-01","Llegada a Vértice","CH-01","LOC-MET","sprint","detailed"],
	["EV-02","Asfalto Mojado","CH-01","LOC-MET","circuit","detailed"],
	["EV-03","Línea Roja","CH-01","LOC-MET","duel","detailed"],
	["EV-04","Sombra en el Estacionamiento","CH-01","LOC-MET","drift","detailed"],
	["EV-05","Sirena Cero","CH-01","LOC-MET","police_escape","detailed"],
	["EV-06","Deuda Ajena","CH-02","LOC-MET","time_trial","detailed"],
	["EV-07","La Mujer del Expediente","CH-02","LOC-MET","intercept","detailed"],
	["EV-08","Muelle de Oro","CH-02","LOC-COS","traffic_challenge","detailed"],
	["EV-09","Faro y Acantilado","CH-02","LOC-COS","elimination","detailed"],
	["EV-10","Salitre y Acero","CH-02","LOC-COS","regional_boss","detailed"],
	["EV-11","Paso de Carga","CH-03","LOC-IND","nitro_trial","outline"],
	["EV-12","Contenedor 44","CH-03","LOC-IND","pursuit","outline"],
	["EV-13","Vía Muerta","CH-03","LOC-IND","team_race","outline"],
	["EV-14","Emboscada en Refinería","CH-03","LOC-IND","police_escape","outline"],
	["EV-15","El Bastión","CH-03","LOC-IND","regional_boss","outline"],
	["EV-16","Mirador de Ceniza","CH-04","LOC-SIE","speed_run","outline"],
	["EV-17","Cantera Cerrada","CH-04","LOC-SIE","drift","outline"],
	["EV-18","Bajada sin Margen","CH-04","LOC-SIE","duel","outline"],
	["EV-19","La Señal Rota","CH-04","LOC-SIE","intercept","outline"],
	["EV-20","Vértigo del Norte","CH-04","LOC-SIE","regional_boss","outline"],
	["EV-21","Recta de Hierro","CH-05","LOC-VAL","endurance","outline"],
	["EV-22","Estación 9","CH-05","LOC-VAL","time_trial","outline"],
	["EV-23","Duna y Chatarra","CH-05","LOC-VAL","pursuit","outline"],
	["EV-24","El Nómada","CH-05","LOC-VAL","regional_boss","outline"],
	["EV-25","Traición en la Noche","CH-05","LOC-VAL","ambush","outline"],
	["EV-26","Arco Viejo","CH-06","LOC-ANT","sprint","outline"],
	["EV-27","El Precio del Silencio","CH-06","LOC-ANT","elimination","outline"],
	["EV-28","Tregua de Acero","CH-06","LOC-ANT","team_race","outline"],
	["EV-29","Bóveda del Mercado","CH-06","LOC-ANT","traffic_intercept","outline"],
	["EV-30","La Corsa","CH-06","LOC-ANT","regional_boss","outline"],
	["EV-31","Prueba de Cargo","CH-07","LOC-ANT","speed_run","outline"],
	["EV-32","Cara a Cara con la Ley","CH-07","LOC-MET","police_escape","outline"],
	["EV-33","Deuda de Sangre","CH-07","LOC-IND","pursuit_intercept","outline"],
	["EV-34","Apagón en Vértice","CH-07","LOC-MET","nitro_sprint","outline"],
	["EV-35","Los Seis Nombres","CH-07","LOC-MET","circuit_endurance","outline"],
	["EV-36","Último Ajuste","CH-08","LOC-MET","time_trial","outline"],
	["EV-37","Convoy Fantasma","CH-08","LOC-IND","pursuit_intercept","outline"],
	["EV-38","Fuego en el Anillo","CH-08","LOC-MET","team_race_police_escape","outline"],
	["EV-39","El Vector","CH-08","LOC-MET","final_duel","outline"],
	["EV-40","Fin de la Tarjeta Gris","CH-08","LOC-MET","finale_epilogue","outline"]
]

static func get_event(event_id: String) -> Dictionary:
	for row in EVENTS:
		if row[0] == event_id:
			return {"id":row[0],"title":row[1],"chapter":row[2],"city":row[3],"type":row[4],"detail_status":row[5]}
	return {}

static func get_events_for_city(city_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for row in EVENTS:
		if row[3] == city_id:
			result.append({"id":row[0],"title":row[1],"chapter":row[2],"city":row[3],"type":row[4],"detail_status":row[5]})
	return result


static func get_full_event(event_id: String) -> Dictionary:
	var base := get_event(event_id)
	if base.is_empty():
		return {}
	var chapter_detail := Chapter03Story.get_event(event_id)
	if not chapter_detail.is_empty():
		base["story_detail"] = chapter_detail
		base["detail_status"] = "authored_data"
	return base
