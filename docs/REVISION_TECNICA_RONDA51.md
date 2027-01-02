# NIGHTLINE — Revisión técnica Ronda 51
Fecha: 2 de enero de 2027  
Rama: main  
Motor: Godot 4.8 / Mobile-Vulkan (validación Android física pendiente)

## Alcance
Auditoría del corte R50 desde GitHub, lectura del documento de inicio, revisión de la Biblia maestra y de los documentos de estado/continuidad, inspección de mapas/datos globales y seguimiento de CI.

## Integridad canónica
- docs/Biblia del juego.txt conserva SHA 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368.
- No se ha modificado la Biblia.
- §21.4, §21.5 y §21.6 se registran como aprobados en docs/DECISIONES.md: escala objetivo 120–180 km²; objetivo de 80–120 vehículos; objetivo PEGI 12 / ESRB Teen. Los otros 13 puntos siguen pendientes.
- La aprobación de objetivos no acredita implementación física ni clasificación oficial.

## Mapas auditados
- Atlas Maestro original sigue siendo autoridad de orientación/topología.
- Atlas geográfico R50: 13,5 × 11,5 km = 155,25 km².
- Seis anclas: Metrópolis central, Costa Azul oeste, Distrito Industrial suroeste, Sierra Norte norte, Valle del Desierto este, Ciudad Antigua sureste.
- Ocho corredores principales RTE-01..RTE-08; alineaciones alternativas documentadas.
- Seis planos urbanos, 35 POI y 31 trazas esquemáticas.
- No declarar mundo completo: rutas alternativas y calles urbanas aún no tienen toda su geometría 3D/colisión; recorrido extremo a extremo y validación Android pendientes.

## Cambios técnicos
1. ed6fccc6e54955b97e962dc2f41d756b88f6e031: corregida indentación del cuerpo del if en la validación de puntos de calles (world_stream_smoke.gd).
2. 0d666a55b0718485476223a922d782e5d4cdfc31: corregida aserción obsoleta que prohibía global_coordinates; ahora exige la referencia exacta game/data/world/world_geography_layout.json, y el mensaje del test deja de decir que no hay coordenadas globales.
3. dedef351a5f03b7e88e837a71d29a59442b172f1: reconciliado el registro de decisiones §21 con las aprobaciones expresas posteriores.

## CI observado
- Godot #205 (53308729454): FAILURE por parse error de indentación en línea 923.
- Godot #206 (53311508573): importación y arranque headless SUCCESS; smoke test FAILURE por la aserción obsoleta de referencia geográfica.
- Godot #207 (53311585774): QUEUED al último chequeo, sobre la corrección 0d666a5.
- GDExtension #176 (53311585763): QUEUED al último chequeo.
- Captura visual #158 (53311508523): IN_PROGRESS al último chequeo; inspección de artefacto pendiente.
- No se ha generado APK de distribución ni se ha validado el juego en Android físico.

## Próxima puerta de aceptación
Revisar los resultados de Godot #207, GDExtension #176 y captura #158; corregir fallos nuevos con evidencia de logs; después continuar integración física de corredores, rutas alternativas y calles urbanas. No declarar R50/R51 finalizadas hasta pasar las pruebas pertinentes.

## Regla de continuidad
Solo main; no crear ramas; no editar la Biblia; no iniciar APK de distribución sin autorización. Mantener los mapas R50 y el Atlas Maestro dentro de cada corte de continuidad.
