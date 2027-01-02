# NIGHTLINE: STREET PURSUIT — Atlas maestro del mundo

**Versión de trabajo:** Ronda 31  
**Fuente canónica:** `docs/Biblia del juego.txt`, Volumen 6, secciones 1–5.  
**Estado:** atlas documental y grafo topológico inicial; todavía no es un mapa jugable implementado.

## 1. Criterio cartográfico

Este atlas organiza el mundo según la topología y los corredores descritos en la Biblia. El dibujo es **esquemático y no está a escala**. La colocación de las ciudades en el SVG sirve para leer conexiones, no representa coordenadas, orientación cardinal, distancias ni fronteras reales.

Etiquetas editoriales:
- **[CANON]**: identidad y papel narrativo de las seis ciudades.
- **[PROPUESTA BÍBLIA]**: barrios, nombres de vías, alternativas y tiempos propuestos en el Volumen 6; se conservan como propuestas, no se convierten silenciosamente en canon cerrado.
- **[PENDIENTE §21]**: país/ubicación ficticia, escala en kilómetros y dimensión geográfica global. No se fijan aquí.

## 2. Vista general de la región

![Mapa topológico esquemático](ATLAS_MAESTRO_NIGHTLINE.svg)

El concepto de la Biblia es un **anillo costero-montañoso conectado**, con Metrópolis como centro urbano de gravedad. La red inicial incluye ocho corredores bidireccionales:

| ID | Conexión | Corredor principal | Alternativa | Transición natural |
|---|---|---|---|---|
| RTE-01 | Metrópolis ↔ Costa Azul | Autopista Costera (túnel marítimo Este) | Carretera vieja de los hoteles | Túnel costero Este |
| RTE-02 | Metrópolis ↔ Distrito Industrial | Viaducto de Carga Sur / Puerto Interior | Calle de servicio ferroviaria | Paso bajo puente metálico |
| RTE-03 | Metrópolis ↔ Ciudad Antigua | Corredor Sur / Avenida de la Muralla | Camino secundario del río seco | Túnel periférico de piedra |
| RTE-04 | Metrópolis ↔ Sierra Norte | Carretera de Ascenso Norte | Antigua pista del bosque | Viaducto y primer túnel de roca |
| RTE-05 | Costa Azul ↔ Distrito Industrial | Puente de la Bahía Industrial | Muelle pesquero exterior | Puente atirantado largo |
| RTE-06 | Distrito Industrial ↔ Sierra Norte | Corredor de Montaña Oeste | Acceso de la cantera trasera | Paso entre bosques densos |
| RTE-07 | Sierra Norte ↔ Valle del Desierto | Descenso de la Meseta | Pista de grava del cañón | Garganta rocosa curva |
| RTE-08 | Valle del Desierto ↔ Ciudad Antigua | Autopista del Cañón Sur | Cauce seco hacia la vega | Túnel fronterizo del cañón |

**Tiempos de viaje:** la Biblia incluye rangos orientativos para estos corredores, calculados para un coche medio a velocidad arcade. Se mantienen en el Volumen 6 como propuestas de diseño; no se usan todavía como distancias físicas ni se convierten a kilómetros globales.

## 3. Fichas de ciudad y estructura interna

### Metrópolis — LOC-MET [CANON]
**Función:** corazón urbano, punto de entrada y centro narrativo. Vértice es el distrito inicial; Taller Cruz es la zona segura principal.

- **LOC-MET-01 Vértice:** talleres, pasos elevados, mirador Sur, callejones y estacionamientos.
- **LOC-MET-02 Taller Cruz:** taller/garaje de Valeria Cruz.
- **LOC-MET-03 Plaza Financiera / Centro Vertical:** rascacielos de vidrio, avenidas amplias, túneles y Torres de Cristal.
- **Avenida del Neón / Zona Comercial:** carteles ficticios, tráfico denso y atajo tras el mercado.
- **Puerto Interior / Muelle Norte:** dársenas, almacenes, ferry abandonado y faro de salida.
- **Policía:** Comisaría Central del Distrito y base portuaria.
- **Identidad:** skyline vertical, lluvia ocasional, asfalto húmedo, neón cian/magenta y sodio bajo los puentes.
- **Rutas locales:** callejón tras el mercado, túneles bajo Puerto Interior y pasarela de servicio del viaducto.
- **Eventos guía:** EV-01–07 y EV-31–40.

### Costa Azul — LOC-COS [CANON]
**Función:** ciudad costera turística y portuaria, asociada a Marcos Vidal y el Solara GT.

- **LOC-COS-01 Paseo Marítimo Sur:** avenidas frente al mar, hoteles y palmeras.
- **LOC-COS-02 Puerto Deportivo / Espigón VIP:** muelles, yates y cafeterías.
- **LOC-COS-03 Almacén portuario trasero:** zona de investigación.
- **Cornisa de Cabo Alto / Faro:** curvas de acantilado y mirador.
- **Policía:** Comisaría Marítima.
- **Identidad:** estuco claro, piedra salina, mar azul profundo, luz dorada, bruma ligera.
- **Atajo:** terraza trasera del complejo hotelero.
- **Eventos guía:** EV-08–10.

### Distrito Industrial — LOC-IND [CANON]
**Función:** polo fabril, logístico y portuario asociado a Bruno Salvatierra y el Bastion XR.

- **LOC-IND-01 Complejo Siderúrgico Norte / Patio Norte:** hornos, grúas pórtico y contenedores.
- **Patio de Contenedores Este / Almacén 44:** cuadrícula de acero y vías ferroviarias.
- **LOC-IND-02 Rampa de la Refinería Sur:** tuberías, vapor y persecuciones.
- **LOC-IND-03 Explanada Salvatierra Logística:** patios amplios y salida hacia Sierra Norte.
- **LOC-IND-04 Puente Metálico Oeste:** conexión y zona de rescate.
- **Policía:** puesto de vigilancia del puente.
- **Identidad:** chapa, celosías, hormigón, hornos naranjas, humo bajo y lluvia sobre metal.
- **Atajos:** bajo tuberías y entre grúas.
- **Eventos guía:** EV-11–15, EV-33 y EV-37.

### Sierra Norte — LOC-SIE [CANON]
**Función:** región montañosa de precisión y altitud, asociada a Iván Montenegro y el Aster RS.

- **LOC-SIE-01 Mirador de Ceniza:** cornisa sobre el mar de nubes.
- **LOC-SIE-02 Cantera Escalonada:** bancales de piedra para drift.
- **LOC-SIE-03 Paso Alto de los Pinos / Refugio:** horquillas, bosque y aguanieve en cotas altas.
- **LOC-SIE-04 Cresta de las Antenas / Túnel Sur / Mirador Oeste:** repetidores, túneles y descenso al valle.
- **Policía:** destacamento rural.
- **Identidad:** pinos, muros de contención, roca húmeda, niebla y balizas amarillas.
- **Atajos:** curva interior de cantera y pista forestal lateral.
- **Eventos guía:** EV-16–20.

### Valle del Desierto — LOC-VAL [CANON]
**Función:** periferia árida de resistencia, calor y polvo, asociada a Camila Torres y el Nomad V8.

- **LOC-VAL-01 Río Seco:** pueblo de carretera, gasolinera y taller de Camila.
- **LOC-VAL-02 Estación 9:** surtidor y garaje tras el cañón.
- **LOC-VAL-03 Apartadero de carretera vieja / Complejo abandonado Oeste:** silos, naves y tierra roja.
- **LOC-VAL-04 Mirador de las Turbinas / Mesa de las Turbinas:** parque eólico y autopista desértica.
- **Cañón Seco:** referencia del evento EV-25.
- **Policía:** estación de carretera.
- **Identidad:** terracota, ocre, asfalto cuarteado, cañones, polvo y atardeceres cobrizos.
- **Atajos:** cauce seco y desvío de tierra entre turbinas.
- **Eventos guía:** EV-21–25.

### Ciudad Antigua — LOC-ANT [CANON]
**Función:** casco histórico ficticio conectado a periferia moderna, asociado a Gabriel Moretti y el Belluno Corsa.

- **LOC-ANT-01 Cochera Plaza de los Arcos:** cochera segura y reparación.
- **LOC-ANT-02 Plaza de la Fuente Baja:** plaza monumental y túnel bajo la muralla.
- **LOC-ANT-03 Mercado Viejo:** soportales, sótano de carga y pasajes.
- **LOC-ANT-04 Arco Monumental / Vía Periférica Moderna:** contraste entre piedra y vidrio/acero.
- **Policía:** comisaría histórica periférica.
- **Identidad:** piedra caliza, adoquín húmedo, arcos ficticios, balcones sobrios y mercados.
- **Atajos:** soportal del mercado y túnel de la muralla.
- **Eventos guía:** EV-26–30.

## 4. Red narrativa y continuidad de viaje

La progresión de campaña confirma viajes y transiciones regionales: Metrópolis inicia; Costa Azul introduce la ruta costera; Distrito Industrial desarrolla el eje logístico; Sierra Norte introduce montaña y niebla; Valle del Desierto continúa desde el descenso de Sierra; Ciudad Antigua recibe al grupo tras la crisis de EV-25; y la operación final vuelve a involucrar varias ciudades con cierre en Metrópolis.

La secuencia narrativa no elimina las conexiones alternativas del atlas. El mundo libre debe permitir recorrer la red en ambos sentidos una vez desbloqueado el contenido correspondiente, sujeto a diseño final de progresión.

## 5. Zonas de actividad y servicios

El Volumen 6 define, por ciudad, límites naturales de Heat, talleres ocultos, radares, zonas de drift, miradores, entregas y registros narrativos. El detalle numérico permanece en la tabla de actividades de la Biblia y debe importarse sin duplicar ni reinterpretar valores. Los servicios principales que deben convertirse en POI del mapa son:

- Garajes/talleres seguros y secundarios.
- Comisarías y puestos policiales.
- Miradores y puntos panorámicos.
- Zonas de drift, radares y retos de velocidad.
- Mercados, puertos, canteras, estaciones de servicio y puntos narrativos.

## 6. Contrato inicial de implementación

El archivo `game/data/world/world_route_graph.json` acompaña este documento. Define seis nodos de ciudad y ocho enlaces bidireccionales. Cada corredor guarda:

- Identificador estable `RTE-01..08`.
- Origen/destino por ID `LOC-*`.
- Nombre de vía principal y alternativa tal como aparecen en el Volumen 6.
- Transición natural propuesta para streaming.
- Referencia a eventos relacionados cuando está explícita.
- Estado editorial `proposal_from_master_bible`.

**No incluye** coordenadas globales, distancias, límites, tiempos convertidos a kilómetros ni geometría de carretera. El runtime actual no consume todavía este JSON; es una fuente estructurada para la siguiente fase de integración Godot.

## 7. Pendientes antes de un mapa geográfico a escala

1. Resolver §21: país/ubicación ficticia y escala global.
2. Convertir el esquema topológico en un layout geográfico con proporciones aprobadas.
3. Definir longitud real de corredores, alturas, anchuras y densidad de intersecciones.
4. Diseñar subredes de calles por ciudad, entradas/salidas y navegación.
5. Conectar el grafo con streaming por regiones y pruebas de continuidad en Godot.
6. Sustituir marcadores esquemáticos por terreno, carreteras, puentes, túneles y barrios jugables.

**Criterio de aceptación:** ninguna de las seis ciudades desaparece; los ocho corredores del Volumen 6 están representados; las rutas alternativas se conservan; las etiquetas editoriales son visibles; y no se afirma que el mapa sea jugable hasta recorrerlo en Godot.

---

**Autoridad:** si este atlas y la Biblia parecen discrepar, prevalece `docs/Biblia del juego.txt`. La Biblia no se modifica en esta ronda.


## Actualización R50 — desarrollo geográfico del atlas

El esquema topológico de esta página sigue siendo la referencia de distribución. El desarrollo geográfico y los seis planos urbanos se encuentran en:

- [Atlas geográfico R50](ATLAS_GEOGRAFICO_R50.svg)
- [Atlas urbano de las seis ciudades](ATLAS_CIUDADES_R50.svg)
- [Especificación y estado técnico](ATLAS_GEOGRAFICO_R50.md)

La nueva capa de diseño conserva la posición relativa de las ciudades y los ocho corredores del esquema original. Sus coordenadas son anclas de trabajo y todavía deben validarse con la geometría 3D y el streaming del mundo.
