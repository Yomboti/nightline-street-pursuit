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