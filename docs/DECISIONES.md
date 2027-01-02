# NIGHTLINE — Registro de decisiones

Este registro no reemplaza la sección 21 de la Biblia. Conserva sus 16 asuntos y registra las aprobaciones explícitas posteriores del responsable. La Biblia se mantiene intacta como documento canónico; las aprobaciones se reflejan aquí y en la continuidad técnica.

## Pendientes oficiales de §21

| Nº | Decisión pendiente | Estado |
|---:|---|---|
| 1 | Nombre definitivo/selector de CHAR-01 | [PENDIENTE] |
| 2 | Edades exactas del reparto | [PENDIENTE] |
| 3 | País/ubicación ficticia exacta | [PENDIENTE] |
| 4 | Escala del mundo en kilómetros | [APROBADO — objetivo de diseño 120–180 km²; sujeto a validación técnica] |
| 5 | Número final de vehículos | [APROBADO — objetivo 80–120 vehículos; ampliable posteriormente] |
| 6 | Clasificación por edades | [APROBADO — objetivo PEGI 12 / ESRB Teen; clasificación oficial sujeta al contenido final] |
| 7 | Duración objetivo de campaña (12–16 h propuesta) | [PENDIENTE] |
| 8 | Número definitivo de finales (1 + 3 variantes de epílogo propuestas) | [PENDIENTE] |
| 9 | Nivel exacto de violencia | [PENDIENTE] |
| 10 | Profundidad de daños realistas | [PENDIENTE] |
| 11 | Modo online futuro opcional (base 100 % offline) | [PENDIENTE] |
| 12 | Monetización (sin compras obligatorias) | [PENDIENTE] |
| 13 | Alcance de soporte de mando HID | [PENDIENTE] |
| 14 | Idiomas adicionales además de español | [PENDIENTE] |
| 15 | Modelo de publicación (Play Asset Delivery) | [PENDIENTE] |
| 16 | Especificaciones mínimas finales de Android, tras perfilado real | [PENDIENTE] |

## Decisión técnica aprobada fuera de §21

- **Motor principal Android:** Godot 4.8 estable.
- **Renderizador principal de evaluación:** Mobile (Vulkan), con perfiles de calidad escalables y fallback Compatibility solo si las pruebas de compatibilidad lo requieren.
- **Unity 6.7 LTS + URP:** dirección anterior, sustituida por la decisión explícita del 1 de enero de 2027; conservar sus fuentes/documentación como histórico, sin continuar producción en Unity.
- **Unreal Engine 5:** pausado; conservar documentación y avances existentes.
- **Núcleo de reglas:** mantener C++20 portable y separado del motor; integrar mediante GDExtension o frontera nativa estable después de validar ABI Android.
- **Fecha de confirmación:** 1 de enero de 2027.
- **Estado:** [APROBADO por instrucción explícita del responsable].
- **Alcance:** decisión de tecnología de producción. No modifica la Biblia ni resuelve/reinterpreta ninguna de las 16 decisiones anteriores de §21.

## Registro de aprobación

La decisión técnica vigente es Godot 4.8 Mobile/Vulkan y fue confirmada explícitamente por el responsable. De los 16 puntos de §21, los puntos 4, 5 y 6 están aprobados como objetivos de diseño; los otros 13 permanecen [PENDIENTE]. La aprobación de un objetivo no demuestra que el mapa, la flota o la clasificación final estén terminados/validados. Solo una confirmación explícita del responsable puede cambiar el estado de cada punto. Las propuestas técnicas o creativas deben seguir marcadas [PROPUESTA] hasta su aprobación.

## Regla de resolución

Para cada punto de §21, registrar: opciones consideradas, impacto narrativo/técnico/comercial, recomendación razonada, decisión textual del responsable, fecha y commit. No resolver varios puntos por suposición ni inferir aprobación de un comentario general.


## Aprobaciones explícitas posteriores — 1 de enero de 2027

- **§21.4 — Escala del mundo:** aprobado como objetivo de diseño de **120–180 km²**, con seis ciudades y regiones conectadas. La cifra sigue sujeta a validación de rendimiento, streaming y tiempos de viaje en Godot 4.8/Android; no acredita superficie construida ni recorrible.
- **§21.5 — Vehículos:** aprobado como objetivo de catálogo de **80–120 vehículos**, ampliable posteriormente. Los modelos deben conservar nombres ficticios y los diseños de referencia alemanes/estadounidenses no deben mostrar marcas ni nombres reales en el juego.
- **§21.6 — Clasificación:** aprobado como objetivo **PEGI 12 / ESRB Teen**, contenido moderado y sin adoptar el nivel adulto de la alternativa más alta. La clasificación oficial dependerá del contenido terminado y de la evaluación correspondiente.
- La Biblia `docs/Biblia del juego.txt` no se modifica. Su lista de pendientes se conserva como texto de origen; este registro refleja las decisiones posteriores aprobadas.
