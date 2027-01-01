# Ronda 28 — giro de producción: mundo, flota e historia

**Motor:** Godot 4.8 / Mobile-Vulkan  
**Rama:** main  
**Biblia:** `docs/Biblia del juego.txt`, SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368` (intacta)

## Cambio de prioridad
Se reduce el peso de ajustes técnicos aislados. La producción se concentra en tres entregables visibles: atlas jugable de seis ciudades, flota de vehículos canónicos y campaña narrativa implementable.

## Auditoría de la Biblia
- Seis ciudades obligatorias: Metrópolis, Costa Azul, Distrito Industrial, Sierra Norte, Valle del Desierto y Ciudad Antigua.
- Vértice es el acceso inicial propuesto dentro de Metrópolis; Taller Cruz es base narrativa de inicio.
- El tono es nocturno, urbano, cinematográfico y dramático; el contraste ambiental entre regiones es parte de la narración.
- La campaña tiene 8 capítulos y 40 eventos. EV-01 a EV-10 tienen desarrollo de escenas y diálogos en los volúmenes 1A/1B disponibles. EV-11 a EV-40 están definidos como estructura de eventos en Fase 0, pero necesitan desarrollo íntegro de escenas, diálogos, objetivos y consecuencias.
- Los nueve vehículos CAR-01..CAR-09 y sus asociaciones de personajes están registrados. El nombre de CAR-01 sigue siendo propuesta; las fichas técnicas/diseño del resto corresponden al Entregable D.
- La escala total, la ubicación ficticia, el número final de coches y otras decisiones de §21 siguen pendientes. No se fijan coordenadas ni distancias de mapa en esta ronda.

## Trabajo implementado
### Identidad visual de ciudades
Añadido `game/scripts/world/city_identity.gd` con perfiles para las seis ciudades. Los colores y etiquetas se derivan de la paleta/clima descritos en la Biblia. No define límites, geometría ni clima dinámico. El streamer conserva Metrópolis como perfil predeterminado del prototipo.

### Catálogo canónico de coches
Añadido `game/scripts/content/vehicle_catalog.gd`. Registra CAR-01..CAR-09, sus nombres/estado de canon y pilotos asociados. No inventa potencias, clases, fabricantes, dimensiones ni estadísticas; quedan pendientes del Entregable D. Todavía no sustituye el modelo provisional de la escena.

### Registro de campaña
Añadido `game/scripts/content/campaign_registry.gd` con EV-01..EV-40 y sus asociaciones de capítulo/ciudad/tipo. Distingue eventos detallados (EV-01..EV-10) de eventos definidos solo a nivel de esquema (EV-11..EV-40); no simula escenas que aún no están escritas.

## Siguiente tramo de producción
1. Integrar perfiles de ciudad en la generación de sectores y crear tramos de carretera diferenciados.
2. Construir el grafo de conexiones entre ciudades sin cerrar la escala pendiente de §21.
3. Diseñar modelos 3D de los nueve coches con hojas de proporciones y rasgos distintivos antes de sustituir el coche provisional.
4. Desarrollar Volúmenes 2–4 de historia (EV-11..EV-40) respetando pruebas, indicios, cronología, conocimiento de personajes y arcos.
5. Añadir misiones al runtime solo cuando las escenas y condiciones estén trazadas contra la Biblia.

## Límites y QA
- Estos registros son infraestructura de producción, no el mapa completo ni los modelos finales.
- No se ha modificado la Biblia.
- No se ha generado APK de distribución ni se ha validado en Android físico.
- Debe ejecutarse Godot CI antes de dar por aprobados los nuevos scripts.


## Ronda 28 — ampliación de arquitectura regional
- La geometría procedural ahora consume parámetros de altura y anchura por ciudad, además de materiales de carretera y aceras diferenciados.
- Metrópolis prioriza torres; Costa Azul y Ciudad Antigua mantienen escalas menores; Distrito Industrial usa volúmenes más anchos; Sierra Norte conserva alturas intermedias/variables; Valle del Desierto utiliza construcciones bajas.
- QA ampliado para generar los seis perfiles y comprobar sus inventarios y bandas de altura. El test de CI debe confirmar el resultado.
- No se fijan coordenadas, distancias ni fronteras del mapa: §21 permanece abierto. El grafo vial definitivo requiere respetar las conexiones explícitas de cada capítulo y no improvisar una geografía global.
- La flota aún no se sustituye por modelos finales: las fichas del Entregable D son la referencia pendiente para evitar siluetas no canónicas.


## Corrección QA Ronda 28 — selección de malla arquitectónica
- La primera validación de los seis perfiles falló porque el helper de test seleccionaba el primer MultiMesh del sector (marcas viales) en lugar del nodo `Building_Massings`; el resultado de escala 1.0 era una lectura del objeto equivocado, no un fallo de los perfiles de altura.
- Corregido el helper para localizar por nombre el MultiMesh arquitectónico antes de comparar alturas.
- Nueva ejecución Godot CI pendiente.


## Ronda 28 — primeros modelos de coches canónicos
- Consultado el Vol. 7 / Entregable D de la Biblia (sin modificarlo): CAR-01 es un compacto hatchback usado de 3 puertas; CAR-02 coupé de precisión; CAR-03 coupé tuner de drift; CAR-04 muscle coupé industrial.
- Añadido `game/scripts/content/vehicle_visual_factory.gd`: blockouts 3D procedurales diferenciados para CAR-01..CAR-04, con proporciones, color de fábrica y rasgos identificativos de frontal, capó, laterales, zaga y escape descritos en la Biblia.
- El coche jugable del prototipo pasa a usar CAR-01 en blanco hueso gastado. No se modifican estadísticas de conducción ni se afirma que los blockouts sean modelos finales.
- QA incorpora una prueba de construcción de los cuatro blockouts. Pendiente de CI.
- CAR-05..CAR-09 no se inventan en esta fase: deben implementarse con sus fichas exactas del mismo Entregable D.


## Corrección QA adicional — medición de altura
- El test no debe inferir la altura de los edificios a partir de la escala devuelta por MultiMesh (la representación transform puede normalizar la base). El sector ahora expone la altura máxima calculada durante la generación procedural y el test verifica ese dato de generación directamente.
- Esta métrica comprueba que los perfiles regionales se aplican; no sustituye una inspección visual de las siluetas.


## Ronda 28 — narrativa jugable del Capítulo 3
- Añadido `game/scripts/content/chapter_03_story.gd` con los eventos EV-11..EV-15 transcritos/estructurados desde el Vol. 2A de la Biblia: cronología, localizaciones, personajes, coches, objetivos, requisitos, escenas, recompensas, consecuencias y diálogos principales.
- Preservados los indicios #3 y #4 de Damián, la participación activa de Valeria, la investigación paralela de Elena y la retirada pragmática de Bruno del negocio de Voss.
- QA verifica los cinco eventos, la secuencia de desbloqueo y presencia de diálogos. Este registro de contenido todavía no equivale a cinemáticas ni misiones runtime terminadas.


## Integración de contenido de campaña
- `NightlineCampaignRegistry.get_full_event()` combina la ficha de campaña con el contenido narrativo detallado de CH-03 cuando existe, sin alterar el esquema de los eventos aún no desarrollados.
- QA comprueba que EV-11 se resuelve desde el registro general y expone sus diálogos de capítulo.


## Fichas técnicas iniciales verificadas
- CAR-01..CAR-04 incorporan clase, índice, tracción, transmisión, motor ficticio, potencia/par/peso y estadísticas base transcritos del Vol. 7 / Entregable D.
- CAR-01 figura como propuesta de nombre (no se convierte en canon); CAR-02..CAR-04 conservan sus nombres canónicos.
- EV-12 deja sus recompensas como no especificadas en el registro, en vez de asumir cero.

 
## Continuación de producción paralela — Ronda 28
### Vehículos
- Se añadieron conjuntos de cuatro ruedas a los blockouts CAR-01..CAR-04, con neumáticos, llantas y bujes separados. Las dimensiones longitudinales se anclan al wheelbase registrado en cada ficha.
- QA verifica 12 componentes por coche (4 neumáticos, 4 llantas y 4 bujes) y la presencia del grupo WheelSet.
- Se mantiene la regla artística: inspiración de diseño alemana/americana, sin marcas ni nombres reales dentro del juego. No se han inventado fichas CAR-05..CAR-09 porque el Entregable D aún no ofrece descripciones técnicas completas para ellos.
### Mapa
- La geometría regional ya diferencia alturas, anchuras, pavimento y aceras en los seis perfiles. La escala global y conexiones siguen sin fijarse hasta resolver §21 y el atlas de mundo.
### Historia
- EV-11..EV-15 están estructurados en chapter_03_story.gd con secuencia, condiciones, escenas, objetivos, pruebas, consecuencias y diálogos principales. Se preservan indicios #3/#4, prueba #3 y transición narrativa hacia Sierra Norte.
- Todavía falta integrar escenas/cinemáticas y mecánicas runtime; el registro de contenido no se presenta como misiones terminadas.
