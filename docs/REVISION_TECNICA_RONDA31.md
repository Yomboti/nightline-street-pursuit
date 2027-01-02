# Revisión técnica — Ronda 31

## Objetivo
Iniciar el mapa completo de NIGHTLINE a partir del atlas geográfico del Volumen 6 de la Biblia, manteniendo la Biblia intacta y sin resolver decisiones §21 por inferencia.

## Auditoría de fuente
Se leyó directamente el Volumen 6 (líneas 3071–3288 del archivo canónico actual). La fuente describe un anillo costero-montañoso, seis ciudades, ocho corredores bidireccionales, rutas alternativas, transiciones naturales de streaming, barrios/sectores y POI. El mismo documento marca como pendientes la ubicación/país ficticio y la escala global.

## Entregables de esta ronda
- `docs/ATLAS_MAESTRO_NIGHTLINE.md`: atlas de producción con la estructura completa de ciudades y corredores, servicios y límites.
- `docs/ATLAS_MAESTRO_NIGHTLINE.svg`: esquema visual topológico no a escala.
- `game/data/world/world_route_graph.json`: contrato de datos de seis ciudades y ocho corredores, sin coordenadas ni longitudes inventadas.

## Trazabilidad
- Ciudades: LOC-MET, LOC-COS, LOC-IND, LOC-SIE, LOC-VAL, LOC-ANT.
- Corredores: RTE-01 a RTE-08; nombres de vías, alternativas y transiciones copiados de Vol. 6.
- Puntos de interés: se conservan IDs LOC existentes; no se generan IDs nuevos para lugares sin soporte documental.
- Los eventos asociados se indican solo cuando el vínculo es explícito en el atlas o en el nombre del corredor.

## Estado real de implementación
- El prototipo Godot tiene perfiles visuales por ciudad y streaming local de sectores repetibles.
- No tiene todavía la red regional física, geometría de carreteras, navegación entre ciudades ni transiciones reales de túnel/puente/puerto.
- El JSON de esta ronda es un contrato de datos; no está consumido por el runtime. No se declara mundo abierto completo ni mapa jugable.
- El SVG es una vista esquemática, no un mapa geográfico a escala ni arte de entorno final.

## Pendientes siguientes
1. Auditar y normalizar todos los POI del glosario LOC del Vol. 6 en un catálogo de datos verificable.
2. Definir una representación regional sin coordenadas absolutas: nodos, corredores y subredes locales.
3. Preparar la integración Godot del grafo, con validación de IDs, bidireccionalidad y conectividad de las seis ciudades.
4. Diseñar primero un tramo de carretera vertical (Metrópolis–Vértice–Taller Cruz) y sus uniones, sin fingir que las otras ciudades ya son recorribles.
5. Resolver §21 antes de convertir el esquema topológico en mapa con escala, kilómetros y coordenadas globales.

## Restricciones
- Rama `main` únicamente.
- Godot 4.8 Mobile/Vulkan.
- No editar `docs/Biblia del juego.txt`.
- No generar APK ni release.
- No declarar QA o captura visual sin ejecutar y revisar evidencia.
