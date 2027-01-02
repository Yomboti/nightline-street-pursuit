# Revisión técnica Ronda 34 — navegación por corredores regionales

Fecha: 2 de enero de 2027
Rama: main
Motor: Godot 4.8 / Mobile-Vulkan
Alcance: navegación topológica, contratos regionales y QA.

## Trabajo realizado

1. game/scripts/world/world_route_graph.gd
   - Añadida find_corridor_path(graph, start_city, target_city).
   - Resuelve la ruta con BFS a nivel de corredor, conservando ID del corredor, orientación de recorrido, extremos, ruta principal, alternativa y transición de streaming.
   - No genera coordenadas ni geometría física.

2. game/scripts/world/world_director.gd
   - Añadido get_corridor_route(from_city, to_city) como interfaz del runtime para consultar la secuencia de corredores.

3. game/tests/world_stream_smoke.gd
   - Comprueba que Metrópolis y Valle del Desierto se conectan mediante dos corredores.
   - Comprueba continuidad de extremos y reversibilidad de la ruta.
   - Comprueba que el rango 120–180 km² está declarado como objetivo aprobado.
   - Comprueba que las coordenadas globales siguen sin inventarse.
   - Añadida comprobación de la ruta a través del WorldDirector.

4. game/data/world/world_route_graph.json
   - Sincronizado con decisiones §21 aprobadas: territorio ficticio realista, escala objetivo, catálogo 80–120 ampliable y orientación PEGI 12 / ESRB Teen.
   - Corregido implementation_status: el grafo topológico sí se consume en runtime; las geometrías físicas regionales siguen pendientes.

## Evidencia y límites

- Commits: 7ea1b7f, 554854d, 2fb4ec0, d903597, 5818acf.
- El smoke test actualizado está publicado, pero su ejecución CI debe verificarse antes de marcar la ronda como aprobada.
- El resultado de BFS no equivale a conducir físicamente entre ciudades.
- physical_corridor.gd sigue siendo un generador local que necesita puntos geométricos diseñados; no se han trazado las ocho rutas 3D.
- El streaming actual crea sectores procedurales en una franja local y cambia perfiles de ciudad; no representa todavía el territorio completo de 120–180 km².
- El clima está conectado a la adherencia provisional, pero requiere pruebas adicionales de límites y Android físico.
- No se afirma arte final ni seis ciudades completas.

## Decisiones y protección

- §21 puntos 1–6 tienen decisiones de diseño aprobadas, registradas en docs/DECISIONES_APROBADAS_SECCION_21.md.
- Biblia intacta: SHA 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368.
- Sin APK de distribución; no se cambió la firma ni el package ID.

## Próximos pasos

1. Verificar GitHub Actions para esta revisión.
2. Diseñar y revisar geometría local de cada corredor, con pendientes, curvas, puentes/túneles y colisiones.
3. Extender streaming a identidad regional/sector persistente, sin fijar distancias no aprobadas.
4. Desarrollar módulos visuales diferenciados de las seis ciudades y verificar con capturas.
5. Validar clima, física y rendimiento en el Xiaomi Mi 10T Pro real.


## Resultado de CI — Godot validation

- Run 53235602729, commit d204cdaaf2ba10dfa7aa07a99917d309158a1184: SUCCESS.
- Importación/validación Godot 4.8, arranque de escena, revisión de errores de script y smoke test completo aprobados.
- Run anterior 53235428538: FAILURE en una aserción de prueba que exigía que ida y vuelta escogieran exactamente los mismos corredores. No era un fallo del grafo: había dos rutas mínimas válidas. Se corrigió la aserción para validar continuidad, extremos y orientación de cada corredor; el siguiente run pasó.
- Visual capture 53235602732 y GDExtension 53235602749 permanecen pendientes de resultado.


## Hallazgo adicional de captura y corrección

- La captura Linux run 53235602732 terminó con artefacto, pero al inspeccionar capture.log se detectó que el proyecto aislado no resolvía el nombre global NightlineWorldRouteGraph en world_director.gd. Por tanto, esa captura no se acepta como validación limpia de scripts, aunque la imagen se haya renderizado.
- Corregido en commit 912234cba46a4b774571162dda2b3e6fbfcce658: WorldDirector ahora hace preload explícito del script del grafo y llama a través de ese recurso, evitando depender del caché global de clases del editor.
- Nuevas ejecuciones Godot validation 53235774360 y visual capture 53235774367 están pendientes para verificar la corrección. GDExtension validation 53235774343 también está en curso.
