extends RefCounted
class_name NightlineChapter03Story

# Transcription estructurada de CH-03 según Biblia del juego / Vol. 2A.
# Los diálogos y eventos mantienen la cronología y las consecuencias canónicas.
const EVENTS := {
	"EV-11": {
		"title":"Paso de Carga","day":15,"time":"22:15","city":"LOC-IND","location":"Puente metálico de carga y patio de contenedores Norte",
		"characters":["CHAR-01","CHAR-03","CHAR-09"],"vehicle":"CAR-04","mission_type":"nitro_trial",
		"objective":"Alcanzar cuatro umbrales de velocidad / zonas de carga de nitro antes del cierre de barrera (2 min 20 s).",
		"unlock_after":"EV-10","scene_before":"SC-11-01","scene_after":"SC-11-02","reward_cr":4000,"reward_rep":40,
		"dialogue":[
			{"id":"DIA-11-01-01","speaker":"DAMIÁN","channel":"radio","text":"Bienvenido al lado feo del mapa. Todo lo que ves — los silos, los trenes, el puente — pasa por las firmas de Salvatierra."},
			{"id":"DIA-11-01-02","speaker":"PROTAGONISTA","channel":"radio","text":"¿Y para qué deja correr coches en su patio?"},
			{"id":"DIA-11-01-03","speaker":"DAMIÁN","channel":"radio","text":"Porque cuando eres dueño del puerto y del acero, te aburres… o te conviene saber quién es el más rápido de la región antes de mover tu propia carga."},
			{"id":"DIA-11-01-04","speaker":"DAMIÁN","channel":"radio","text":"Te abren el paso si cruzas las marcas de radar a ritmo. No te guardes el nitro para mañana."},
			{"id":"DIA-11-02-01","speaker":"BRUNO","channel":"scene","text":"Buenas manos en el puente. La mayoría levanta el pie cuando el tren pita en la curva."},
			{"id":"DIA-11-02-02","speaker":"PROTAGONISTA","channel":"scene","text":"La mayoría no viene a ver qué mueve el distrito."},
			{"id":"DIA-11-02-03","speaker":"BRUNO","channel":"scene","text":"Directo. Me gusta. Pero en mis terrenos no se entra solo para mirar contenedores. Reyes. Qué sorpresa verte con un socio nuevo tan pronto. Creía que aún estabas resolviendo tus cuentas."},
			{"id":"DIA-11-02-04","speaker":"DAMIÁN","channel":"scene","text":"Solo le estoy enseñando el mapa, señor Salvatierra."},
			{"id":"DIA-11-02-05","speaker":"BRUNO","channel":"scene","text":"No me interesan los chismes de la calle. Yo mantengo abiertas tres líneas de carga, cuatro almacenes y medio puerto. Si alguien viene a alterar mi calendario… me gusta saber con quién trato."}
		],
		"consequence":"Distrito Industrial abierto; se crea VAR_REL_BRUNO y se confirma que Salvatierra controla logística real."
	},
	"EV-12": {
		"title":"Contenedor 44","day":16,"time":"23:45","city":"LOC-IND","location":"Patio de contenedores Este, vía ferroviaria y rampa Sur",
		"characters":["CHAR-01","CHAR-02","CHAR-05","NPC-IND-TRK"],"vehicle":"CAR-01","mission_type":"pursuit",
		"objective":"Perseguir el furgón escoltado, aislarlo del sedán negro y detenerlo en la rampa Sur antes de la autopista.",
		"unlock_after":"EV-11","scene_before":"SC-12-01","scene_after":"SC-12-02","reward_cr":null,"reward_rep":null,
		"evidence":"PRUEBA #3 — manifiesto de importación adulterado, serie BL-M04 / Contenedor 44.",
		"dialogue":[
			{"id":"DIA-12-01-01","speaker":"VALERIA","channel":"radio","text":"Mira esto. Me pediste que mirara el código BL-M04 porque decías que eran piezas. Un bloque de aluminio pesa ciento cuarenta kilos. La guía que salió del Contenedor 44 declara cuatro toneladas con el mismo número de serie."},
			{"id":"DIA-12-01-02","speaker":"PROTAGONISTA","channel":"radio","text":"¿Y qué llevan ahí?"},
			{"id":"DIA-12-01-03","speaker":"VALERIA","channel":"radio","text":"O dinero efectivo y hardware de apuestas… o algo que nadie quiere que abra la aduana. Acaban de sacar un furgón por la puerta tres. Si los frenas antes de la autopista, me quedo tranquila de que no están usando mi sector para limpiar mierda."},
			{"id":"DIA-12-01-04","speaker":"VALERIA","channel":"radio","text":"Cuidado con el paso de tren. Y no me destroces los bajos."}
		],
		"consequence":"Se recupera el manifiesto adulterado; Valeria actúa como apoyo técnico e investigador activo."
	},
	"EV-13": {
		"title":"Vía Muerta","day":18,"time":"00:45","city":"LOC-IND","location":"Almacenes abandonados, vías paralelas y puentes metálicos",
		"characters":["CHAR-01","CHAR-03","NPC-IND-R1","NPC-IND-R2"],"vehicle":"CAR-03","mission_type":"team_race",
		"objective":"Completar dos vueltas 2 contra 2 y lograr más puntos combinados que el equipo rival.",
		"unlock_after":"EV-12","scene_before":"SC-13-01","scene_after":"SC-13-02","reward_cr":5500,"reward_rep":50,
		"evidence":"INDICIO #3 de Damián: frena en línea recta tras recibir un aviso, 80 m antes del puente.",
		"dialogue":[
			{"id":"DIA-13-01-01","speaker":"DAMIÁN","channel":"scene","text":"Dos contra dos, como en el barrio viejo. Yo tapo el carril interior en la horquilla; tú cruzas el puente y te largas. No me falles."},
			{"id":"DIA-13-01-02","speaker":"PROTAGONISTA","channel":"scene","text":"¿Y tú no me falles a mí?"},
			{"id":"DIA-13-01-03","speaker":"DAMIÁN","channel":"scene","text":"Nunca, socio."},
			{"id":"DIA-13-02-01","speaker":"DAMIÁN","channel":"radio","text":"¡Eso es! Sigue pegado a mi parachoques en la curva del silo, nos los comemos."},
			{"id":"DIA-13-02-02","speaker":"DAMIÁN","channel":"radio","text":"Mierda — se me fue la rueda en el rail… sigo — no, espera, baja tú solo, te cubro detrás."},
			{"id":"DIA-13-03-01","speaker":"DAMIÁN","channel":"scene","text":"Uff… qué animalada hiciste en la última recta. Nos salvaste el pellejo. Perdona, juro que el metal me tiró hacia afuera."},
			{"id":"DIA-13-03-02","speaker":"PROTAGONISTA","channel":"scene","text":"No entraste al metal. Frenaste ochenta metros antes. Justo cuando te entró un aviso."}
		],
		"consequence":"INDICIO #3 registrado; la sospecha sobre Damián aumenta sin revelar todavía la deuda completa."
	},
	"EV-14": {
		"title":"Emboscada en Refinería","day":20,"time":"01:20","city":"LOC-IND","location":"Refinería Norte, puente giratorio y túneles de descarga",
		"characters":["CHAR-01","CHAR-07","CHAR-02","NPC-POL-01"],"vehicle":"CAR-01","mission_type":"police_escape",
		"objective":"Romper dos líneas de bloqueo, sobrevivir 90 segundos a Heat 3 y perder la línea de visión en el túnel ferroviario.",
		"unlock_after":"EV-13","scene_before":"SC-14-01","scene_after":"SC-14-02","reward_cr":6000,"reward_rep":60,
		"evidence":"Elena detecta camiones sin matrícula y avisos anónimos coordinados.",
		"dialogue":[
			{"id":"DIA-14-01-01","speaker":"ELENA","channel":"police_radio","text":"Todas las unidades del sector Industrial. Paso a código tres. Sospechoso identificado desde el incidente de Vértice. Quiero bloqueo en puente Oeste y cierre en embudo hacia la avenida de carga."},
			{"id":"DIA-14-01-02","speaker":"OFICIAL","channel":"police_radio","text":"Comisaria, hay dos camiones sin placa saliendo del depósito cuarenta y cuatro en dirección contraria."},
			{"id":"DIA-14-01-03","speaker":"ELENA","channel":"police_radio","text":"Tomad las matrículas de remolque y seguid el objetivo principal. Pero quiero ese registro sobre mi mesa a las ocho."},
			{"id":"DIA-14-02-01","speaker":"OFICIAL","channel":"scene","text":"Se nos fue bajo el viaducto, comisaria. Otra vez."},
			{"id":"DIA-14-02-02","speaker":"ELENA","channel":"scene","text":"¿Quién llamó al 911?"},
			{"id":"DIA-14-02-03","speaker":"OFICIAL","channel":"scene","text":"Número desechable. Igual que el aviso de hace diez días en Torre de Cristal."},
			{"id":"DIA-14-02-04","speaker":"ELENA","channel":"scene","text":"No nos llaman para que paremos una carrera. Nos están usando para limpiar el patio de alguien. Pide los permisos de carga del almacén 44 a primera hora."}
		],
		"consequence":"Heat 3 se habilita en mundo abierto; VAR_ELENA_SOSPECHA = 1."
	},
	"EV-15": {
		"title":"El Bastión","day":22,"time":"02:30","city":"LOC-IND","location":"Fundiciones, puente metálico, hornos Sur y Salvatierra Logística",
		"characters":["CHAR-01","CHAR-09","CHAR-03"],"vehicle":"CAR-04","mission_type":"regional_boss",
		"objective":"Vencer el duelo de 6,0 km contra el Bastion XR en rectas, puentes, chicanes de contenedores y curvas de acero húmedo.",
		"unlock_after":"EV-14","scene_before":"SC-15-01","scene_after":"SC-15-02","reward_cr":12000,"reward_rep":120,
		"evidence":"INDICIO #4: Bruno expone la deuda antigua de Damián vinculada a Voss.",
		"dialogue":[
			{"id":"DIA-15-01-01","speaker":"BRUNO","channel":"scene","text":"Esta semana me costó un camión, una redada policial y dos horas de preguntas de mis abogados. No voy a fingir que no sé de dónde vino."},
			{"id":"DIA-15-01-02","speaker":"PROTAGONISTA","channel":"scene","text":"Entonces sabes que la carga no llevaba piezas."},
			{"id":"DIA-15-01-03","speaker":"BRUNO","channel":"scene","text":"Yo alquilo espacio y muevo metal. No abro cajas ajenas. Pero si quieres venir a mi fábrica a quitarme el sueño, al menos demuestra que tienes motor para sostenerte."},
			{"id":"DIA-15-02-01","speaker":"BRUNO","channel":"scene","text":"Nadie había tumbado al Bastion entre las grúas. Bien."},
			{"id":"DIA-15-02-02","speaker":"BRUNO","channel":"scene","text":"Voy a ser franco porque eres útil de entender: a mí las guerras de calle me cuestan dinero. Esta misma mañana cancelo el arrendamiento del almacén 44. Si Adrián Voss quiere mover sus apuestas y sus cuentas, que lo haga fuera de mis fábricas."},
			{"id":"DIA-15-02-03","speaker":"PROTAGONISTA","channel":"scene","text":"¿Y hacia dónde mueve eso?"},
			{"id":"DIA-15-02-04","speaker":"BRUNO","channel":"scene","text":"Arriba. Hacia los túneles de Sierra Norte. Allí tienen antenas, repetidores… y a Iván Montenegro cuidando las curvas."},
			{"id":"DIA-15-02-05","speaker":"BRUNO","channel":"scene","text":"Por cierto, Reyes. La línea de crédito de tu hermano… digo, de tu taller de antes… sigue venciendo el mes que viene. Con los intereses de Voss, esa factura ya no se paga ganando carreras de barrio."},
			{"id":"DIA-15-02-06","speaker":"PROTAGONISTA","channel":"scene","text":"¿Qué factura, Damián?"},
			{"id":"DIA-15-02-07","speaker":"DAMIÁN","channel":"scene","text":"No… es una deuda vieja de un coche que destrocé hace dos años. Le… le prometí a mi gente que la cerraría sin meter a nadie."}
		],
		"consequence":"Distrito Industrial queda bajo respeto del protagonista; Bruno se aparta del negocio directo de Voss; se abre el corredor hacia Sierra Norte."
	}
}

static func get_event(event_id: String) -> Dictionary:
	return EVENTS.get(event_id, {}).duplicate(true)

static func get_event_ids() -> PackedStringArray:
	return PackedStringArray(EVENTS.keys())

static func get_events_in_order() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for event_id in ["EV-11","EV-12","EV-13","EV-14","EV-15"]:
		result.append(EVENTS[event_id].duplicate(true))
	return result
