# Revisión técnica — Ronda 31

## Objetivo
Iniciar el mapa completo de NIGHTLINE a partir del atlas geográfico del Volumen 6 de la Biblia, manteniendo la Biblia intacta y sin resolver decisiones §21 por inferencia.

## Auditoría de fuente
Se leyó directamente el Volumen 6 (secciones 1–5). La fuente describe un anillo costero-montañoso, seis ciudades, ocho corredores bidireccionales, rutas alternativas, transiciones naturales de streaming, barrios/sectores y POI. La ubicación/país ficticio y la escala global siguen pendientes.

## Entregables
- docs/ATLAS_MAESTRO_NIGHTLINE.md: atlas de producción con las seis ciudades y sus sectores, corredores, servicios y límites.
- docs/ATLAS_MAESTRO_NIGHTLINE.svg: esquema visual topológico no a escala.
- game/data/world/world_route_graph.json: contrato de datos de seis ciudades y ocho corredores.
- game/scripts/world/world_route_graph.gd: lector, validador y búsqueda BFS de rutas entre ciudades.
- game/tests/world_stream_smoke.gd: QA de integridad del grafo, seis nodos, ocho enlaces, conectividad y ausencia de coordenadas globales inventadas.

## Estado real de implementación
El prototipo Godot conserva perfiles visuales por ciudad y streaming local de sectores repetibles. El nuevo módulo puede leer el grafo, validar extremos/IDs y calcular rutas topológicas. Todavía no hay geometría regional de carreteras, navegación en el mundo, túneles/puentes físicos ni transiciones reales de viaje. El JSON es contrato de datos, no está integrado al mundo 3D. El SVG es esquema de lectura, no mapa geográfico a escala ni arte final.

## Pendientes siguientes
1. Normalizar el catálogo completo de POI del Volumen 6 en datos verificables.
2. Definir subredes de calles por ciudad, entradas/salidas y navegación local.
3. Integrar el grafo con un director de mundo Godot y streaming regional.
4. Construir un primer corredor físico vertical con carretera, puentes/túneles y uniones.
5. Resolver §21 antes de convertir el esquema en mapa a escala.

## Restricciones
Rama main únicamente; Godot 4.8 Mobile/Vulkan. No editar la Biblia. No generar APK ni release. No declarar QA/captura visual hasta ejecutar y revisar evidencia.
