# Revisión técnica Ronda 47 — continuidad transversal del relieve

Fecha: 2 de enero de 2027  
Rama: `main`  
Motor: Godot 4.8 / Mobile-Vulkan objetivo

## Objetivo

Aumentar la cobertura de QA de terreno en el streaming sectorial. La comprobación anterior comparaba la cota en el eje de la carretera en cada junta. R47 amplía la prueba a todo el ancho del terreno.

## Cambios implementados

- `game/scripts/world/city_streamer.gd`: en cada par de sectores consecutivos, toma nueve muestras transversales uniformemente distribuidas desde un borde del terreno al otro. Compara la elevación del final del sector actual con el inicio del siguiente.
- Métricas añadidas: `terrain_edge_samples`, `terrain_edge_mismatches`, `max_terrain_edge_gap_m`.
- `game/tests/world_stream_smoke.gd`: exige seis sectores, cinco juntas, 45 muestras transversales, cero desajustes, y diferencia máxima de 0,01 m tanto en el eje como en los bordes. Conserva la prueba de carretera, colisión y anchura.
- La misma prueba coteja los ocho IDs, extremos y nombres de ruta principal/alternativa contra el grafo; recalcula los rangos de longitud provisionales desde tiempos y velocidades declarados con tolerancia de 0,02 km.

## Commits

- `1e72332f8c1f23e3f9db9d42db0fd029d140a033` — métricas de continuidad de relieve a ancho completo.
- `969c0067e8e0c2778dbdf4373278190f5ecaad76` — aserción QA de las 45 muestras.
- `ce656128b0f7c637122abe2906b90de98b97d247` — trazabilidad de los ocho targets de carretera y su fórmula.

## Alcance y límites

- **Implementado:** muestreo transversal en las cinco juntas entre seis sectores activos.
- **Pendiente de probar:** ejecución CI de Godot tras estos commits.
- **No cubierto:** uniones entre ciudades, transiciones entre biomas, carreteras interurbanas y puentes/túneles definitivos.
- El grafo de rutas sigue siendo topología, no geometría espacial. No se inventaron coordenadas ni se declararon distancias definitivas.
- No se modificó `docs/Biblia del juego.txt`; no se creó rama ni APK.

## Próximos trabajos paralelos

1. Ejecutar y corregir CI R47.
2. Ampliar QA de carretera regional: continuidad de tangente, pendiente y peralte entre tramos, además de colisión.
3. Preparar la especificación de anclajes geográficos para las seis ciudades y ocho corredores sin fijar ubicaciones globales no aprobadas.
4. Inspeccionar capturas reales del terreno y comparar con la referencia anterior antes de valorar la calidad visual.
5. Validar carga/runtime y rendimiento en Android físico después de disponer de una build de prueba autorizada.
