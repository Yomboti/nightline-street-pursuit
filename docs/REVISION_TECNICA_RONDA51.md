# NIGHTLINE — Revisión técnica Ronda 51
Fecha: 2 de enero de 2027  
Rama: main  
Motor: Godot 4.8 / Mobile-Vulkan (validación Android física pendiente)

## Integridad canónica y decisiones
- Biblia maestra docs/Biblia del juego.txt intacta; SHA 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368.
- §21.4, §21.5 y §21.6 aprobados como objetivos: 120–180 km²; 80–120 vehículos; PEGI 12 / ESRB Teen. Los otros 13 puntos siguen pendientes. No confundir objetivos con implementación ni clasificación oficial.
- No editar la Biblia.

## Mapas auditados
- Atlas Maestro original mantiene autoridad de topología/orientación.
- Atlas geográfico R50: marco 13,5 × 11,5 km = 155,25 km².
- Seis anclas en la disposición aprobada; ocho corredores principales y alternativas documentadas.
- Seis planos urbanos, 35 POI y 31 trazas esquemáticas. Las trazas no son todavía calles 3D jugables.
- La red alternativa no tiene aún geometría vial/colisión completa; recorrido extremo a extremo y validación Android pendientes.

## Cambios técnicos en main
1. ed6fccc6e54955b97e962dc2f41d756b88f6e031: corregida indentación de world_stream_smoke.gd.
2. 0d666a55b0718485476223a922d782e5d4cdfc31: corregida aserción obsoleta de global_coordinates para exigir la referencia al layout R50.
3. 57f3c941d16ef4b2804214d1f4a1ed3c91fc04c6: perfil de carretera curva sintética QA ajustado a pendiente menor del 12 %; no se relajó el límite de diseño.
4. 76ac27950f6658ed09cf590efab72d4e09da5f47: grep del workflow actualizado al mensaje real del smoke test.
5. dedef351a5f03b7e88e837a71d29a59442b172f1: registro §21 reconciliado con las aprobaciones posteriores.

## CI
- Godot #205 `53308729454`: FAILURE por indentación/parseo; corregido.
- Godot #206 `53311508573`: importación y arranque SUCCESS; falló la aserción obsoleta de coordenadas; corregida.
- Godot #207 `53311585774`: falló por pendiente 19,7 % en el probe sintético QA; corregido sin relajar el límite.
- Godot #208 `53311707145`: smoke test interno llegó al mensaje de éxito; el job falló por grep del workflow desactualizado; corregido.
- Godot #209 `53311775191`: SUCCESS completo, importación, arranque, script checks y smoke test.
- Captura visual #160 `53311707200`: SUCCESS; artefacto `18471521723` inspeccionado (PNG 1920×1080, OGV y log). La imagen muestra blockout de edificios/carretera y HUD; el coche no aparece en el frame inspeccionado. No es arte final. Render de CI usa llvmpipe/software; no es benchmark del Xiaomi.
- GDExtension #177 `53311707229`: en progreso en la última consulta; validar build Linux, build Android ARM64, arquitectura y runtime antes de declarar integración.

## Arquitectura real observada
- world_director.gd carga y valida el grafo, calcula rutas y cambia perfil de ciudad; no instancia los ocho corredores regionales en la escena principal.
- city_streamer.gd genera carreteras locales rectas por sector. Los ocho perfiles regionales se crean en el smoke test, no constituyen todavía la red física recorrible del mundo principal.
- Próximo trabajo: integración regional con streaming/transformación global y presupuesto Android, seguida de calles urbanas físicas basadas en las trazas R50 sin inventar dimensiones internas.

## Próxima puerta de aceptación
Cerrar GDExtension #177 y revisar runtime/ABI; diseñar e implementar la carga regional bajo streaming, integrar corredores con extremos/colisiones/transiciones, después construir calles urbanas. Validar en Android físico antes de afirmar rendimiento.

Solo main; no crear ramas; no editar la Biblia; no APK de distribución sin autorización.
