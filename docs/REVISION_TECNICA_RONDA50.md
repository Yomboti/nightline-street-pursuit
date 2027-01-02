# Revisión técnica Ronda 50 — mapa geográfico y atlas urbano

Fecha: 2 de enero de 2027  
Rama: `main`  
Motor objetivo: Godot 4.8 / Mobile-Vulkan

## Entregables R50

- `docs/ATLAS_GEOGRAFICO_R50.svg`: mapa regional sobre marco 13,5 × 11,5 km (155,25 km²), dentro del objetivo aprobado de 120–180 km².
- `docs/ATLAS_CIUDADES_R50.svg`: seis esquemas urbanos con POI ya documentados en el atlas maestro.
- `game/data/world/world_geography_layout.json`: anclas globales, corredores principales y alternativas, y seis regiones de bioma.
- `game/data/world/city_district_layouts.json`: posiciones locales normalizadas de POI, sin afirmar calles finales.
- Se preserva la topología y orientación relativa del Atlas Maestro original. La Biblia no se modifica.

## Incidencia detectada y corregida

La ejecución Godot R49 run 53303066262 terminó en failure en el smoke test de corredores. El log muestra error de inferencia de tipo en `corridor_structure.gd` dentro de `_make_bridge_rails()` (offset, a, b, top_a, top_b). Se tiparon explícitamente como `Vector3` en commit `9779db3bfc804b115832f29fa219d437852f011d`. La corrección requiere una nueva ejecución CI antes de considerarse validada.

## Estado de implementación

- El atlas geográfico y los seis planos urbanos están documentados como layout de diseño.
- Los ocho perfiles 3D de carretera existentes siguen siendo locales; los nuevos puntos globales todavía no están consumidos por el runtime.
- Las alternativas están dibujadas/documentadas en el marco global; sus mallas de carretera y colisiones no están implementadas.
- El segundo túnel de roca de RTE-04 aún necesita subtrazado 3D específico.
- Las posiciones de POI urbanos son relativas; no representan calles, parcelas ni geometría final.
- Los 155,25 km² describen la envolvente de layout, no área jugable ya generada ni validada.

## QA pendiente

- Smoke test del mapa global y consistencia con el grafo de seis ciudades/ocho corredores.
- Godot 4.8: importación, arranque, carretera/estructura y mapa global.
- Inspección de logs y captura visual de la escena.
- Registro de perfiles locales en coordenadas globales, continuidad de terreno y uniones.
- Pruebas de contacto/gálibo con las dimensiones de las clases finales de vehículo.
- Validación de streaming/rendimiento en Android físico.

Sin APK de distribución.

 
## Addendum R50 — registro mundial y continuidad de cotas

- Los ocho perfiles locales ahora se registran sobre las alineaciones primarias del marco global. El muestreo conserva la progresión de distancia del perfil y usa sus cotas locales como forma base.
- Se añadieron cotas de diseño compartidas: Metrópolis 120 m, Costa Azul 8 m, Distrito Industrial 25 m, Sierra Norte 500 m, Valle del Desierto 180 m y Ciudad Antigua 70 m. El registro corrige suavemente la altura entre anclas para que los corredores que confluyen en una ciudad compartan elevación.
- Medición independiente de los perfiles transformados: pendientes máximas estimadas entre 0,87% y 10,37%; todas por debajo del límite de diseño del 12%. Longitudes resultantes estimadas: RTE-01 4,692 km; RTE-02 3,345 km; RTE-03 4,267 km; RTE-04 5,087 km; RTE-05 3,881 km; RTE-06 5,096 km; RTE-07 5,785 km; RTE-08 5,315 km. Estas son mediciones de geometría generada, pendientes de CI Godot 4.8.
- QA ahora comprueba longitud de alineación vs perfil, extremos X/Z y cotas de ciudad, seis mapas urbanos con POI y los ocho pares de rutas.
- RTE-04 conserva viaducto (0,48–0,61) y túnel de roca secundario (0,84–0,95), después de completar la transición de bioma (0,20–0,82).
- Último workflow Godot visible en este corte: run 53308304344 (commit 07508b8a997d255174d4413bccb1f881caaf84a5) queued; el workflow más reciente debe consultarse antes de declarar validación.

## Addendum final R50 — relieve, calles urbanas y orientación

- Se corrigió el eje norte-sur del marco para que coincida con el Atlas Maestro: Sierra Norte al norte, Distrito Industrial al suroeste y Ciudad Antigua al sureste. El eje Y del JSON aumenta hacia el norte.
- `world_geography_layout.json` incorpora seis bandas regionales de relieve, rangos de cota y anclas compartidas; las cotas de ciudad son de diseño y se mantienen explícitamente como propuestas.
- `city_district_layouts.json` incorpora redes esquemáticas de calles arteriales, colectoras, servicio, montaña, grava e históricas. El SVG urbano ahora dibuja las calles y los POI; no son todavía mallas 3D ni colisiones.
- El registro runtime interpola las cotas locales hacia las cotas compartidas de las ciudades, evitando que corredores que llegan a un mismo nodo terminen a alturas distintas.
- Runs de validación/captura/GDExtension creados en los commits R50 aparecen queued en la última consulta; la CI sigue pendiente. No declarar estos cambios probados hasta inspeccionar el resultado final.

## Corte verificable de R50 — HEAD `fc0a43a617b3d22e8baf79fa81b615cc04d044f1`

- Datos parseados correctamente: seis ciudades, ocho corredores, seis envolventes de relieve, seis planos urbanos, 35 POI y 31 trazas de calles locales.
- La orientación comprobada conserva las cinco relaciones geográficas del Atlas Maestro: Costa Azul al oeste, Distrito Industrial al suroeste, Sierra Norte al norte, Valle del Desierto al este y Ciudad Antigua al sureste de Metrópolis.
- Diferencia de longitud horizontal entre alineación global y perfil fuente: 0,001–0,113 km en los ocho corredores.
- SHA de `docs/Biblia del juego.txt`: `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`, sin cambios.
- CI vinculada al HEAD consultado: Godot `53308729454`, GDExtension `53308729473`, captura visual `53308729443`; las tres seguían `queued`. No hay validación CI final en este corte.


## Corrección de consistencia y corte consolidado — HEAD e02c04e

Este addendum prevalece sobre cualquier frase anterior de este informe que indique que los ocho perfiles no se registraron globalmente o que el túnel secundario RTE-04 siga pendiente. El historial se conserva, pero el estado vigente es:

- `corridor_spatial_profiles.gd` contiene ocho perfiles y `get_world_registered_points()` registra los puntos en las alineaciones globales primarias, reconciliando las cotas de ciudad.
- RTE-04 contiene viaducto principal (0,48–0,61) y túnel secundario (0,84–0,95). La existencia en el perfil/código no sustituye la validación de la estructura instanciada y sus colisiones.
- `ATLAS_GEOGRAFICO_R50.svg` y `ATLAS_CIUDADES_R50.svg` son los dos mapas visuales R50 que deben abrirse junto con `ATLAS_MAESTRO_NIGHTLINE.md/.svg`.
- Los seis planos urbanos contienen 35 POI y 31 trazas esquemáticas de calles. Estas trazas no son aún mallas 3D ni calles jugables.
- Los ocho perfiles primarios se registran en el marco global; esto no demuestra que los ocho corredores estén instanciados y conectados en la escena jugable de extremo a extremo.
- Las rutas alternativas siguen siendo datos/alineaciones cartográficas sin mallas viales ni colisión.
- La envolvente 13,5 × 11,5 km (155,25 km²) es un layout de diseño, no una superficie construida/recorrible validada.

### Mapas y archivos de referencia obligatoria

![Mapa geográfico global R50](ATLAS_GEOGRAFICO_R50.svg)

![Atlas urbano R50](ATLAS_CIUDADES_R50.svg)

- Atlas Maestro: [ATLAS_MAESTRO_NIGHTLINE.md](ATLAS_MAESTRO_NIGHTLINE.md) y [ATLAS_MAESTRO_NIGHTLINE.svg](ATLAS_MAESTRO_NIGHTLINE.svg).
- Datos: `game/data/world/world_geography_layout.json`, `city_district_layouts.json`, `world_route_graph.json`, `corridor_design_targets.json`.
- Runtime: `corridor_spatial_profiles.gd`, `regional_corridor.gd`, `physical_corridor.gd`, `corridor_structure.gd`, `terrain_sector.gd`, `city_sector.gd`, `city_streamer.gd`.
- QA: `game/tests/world_stream_smoke.gd`.

### Corte de repositorio y CI
- HEAD de `main`: `e02c04e40b559aacda61535ae6514af19163ede6`.
- Pages run `53308813487`: SUCCESS en ese HEAD; no es una validación del juego.
- Godot `53308729454`, GDExtension `53308729473` y visual capture `53308729443`: QUEUED en el HEAD anterior `fc0a43a617b3d22e8baf79fa81b615cc04d044f1` al último chequeo. No hay aprobación final registrada para R50.
- La Biblia conserva SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`.

### Pendientes críticos
- Ejecutar/revisar CI en el HEAD más reciente.
- Instanciar y validar los ocho corredores primarios en mundo jugable; crear las alternativas físicas.
- Construir calles urbanas 3D desde las 31 trazas y conectarlas con POI y corredores.
- Integrar relieve regional continuo y verificar transiciones interurbanas.
- Validar estructuras y gálibos con vehículos finales.
- Inspeccionar captura visual y probar rendimiento/controles en Android físico.
