# NIGHTLINE: STREET PURSUIT — Registro de continuidad

Documento acumulativo y punto de reanudación. La Biblia maestra conserva la autoridad y no se reemplaza por este resumen.

## Reglas permanentes

- Fuente canónica: docs/Biblia del juego.txt. No modificarla al registrar avances.
- Trabajar en main; no crear ramas.
- Mantener IDs CHAR, CAR, LOC, CH, EV, SC, DIA, SYS y ART estables.
- No inventar datos o decisiones que la Biblia deje pendientes.
- Distinguir documentado, implementado, probado, parcial e integrado.
- No generar APK/builds de distribución sin autorización.
- Arquitectura final: núcleo C++ portable y adaptadores Unreal Engine 5 para Android; Canvas/WebView es legado.

## Referencia canónica

Seis ciudades conectadas: Metrópolis, Costa Azul, Distrito Industrial, Sierra Norte, Valle del Desierto y Ciudad Antigua. Campaña/mundo abierto offline. 40 eventos principales, ocho capítulos y cinco actos. Biblia sin cambios; SHA verificado 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368.

## Registro histórico

### Rondas 01–02 — avances técnicos comunicados anteriormente
- Se comunicaron paquetes locales con trabajo parcial SYS-01/02/03/07/08 y pruebas C++20.
- En la auditoría del repositorio no se encontraron las fuentes originales en las rutas esperadas.
- No reconstruir esos fuentes a partir de resúmenes; recuperar ZIP o archivos originales antes de integrarlos.
- Los parámetros históricos de pruebas no se convierten en canon; prevalece la Biblia.

### Ronda 03 — continuidad y auditoría
- Publicados archivos de continuidad, estado y decisiones.
- Confirmada la Biblia íntegra y sus 16 decisiones pendientes.
- Detectada ausencia de fuentes originales de rondas anteriores.

### Ronda 04 — SYS-07 guardado inicial
- Añadido núcleo C++20 core/save: tres ranuras, CRC32, escritura temporal, rotación .bak, espejos, recuperación, migrador delegado y ajustes separados.
- Pruebas locales Debug/Release aprobadas.
- Workflow APK cambiado a manual para evitar builds automáticos por push.
- Pendiente: durabilidad de plataforma, integración UE5 y QA Android.

### Ronda 05 — recuperación de respaldo
- Corregido load() para no reportar recuperación si falla restaurar el respaldo.
- Añadida prueba de fallo inducido del temporal de restauración.
- CI run 53168904647: Debug y Release success.

### Ronda 06 — persistencia de migración
- Corregido load() para no declarar migración completada si no se persiste el esquema nuevo en el archivo principal.
- Añadida prueba de recarga con instancia sin migrador.
- CI run 53168987049: Debug y Release success.

### Ronda 07 — SYS-02, SYS-03 y ampliación de SYS-07
- Añadidos módulos C++20 core/traffic y core/police, cada uno con biblioteca, API y pruebas independientes.
- SYS-02 cubre capacidad 12–22, umbrales de aparición 90/160 m, protección conservadora del semiplano frontal, señalización previa, cues de cruce y bloqueo de frenazo brusco en curva ciega durante carrera.
- SYS-03 cubre tabla Heat 1–5, fases persecución/búsqueda/enfriamiento, enfriamiento ×1,8 en escondites, acceso al taller, anti-spawn 220 m, bloqueo con hueco señalizado y condición de arresto.
- SYS-07 añade caso de archivo truncado y corrupción simultánea de .bak, espejo por ranura y espejo global.
- Pruebas locales: SYS-02 Debug/Release 1/1; SYS-03 Debug/Release 1/1. Prueba ampliada SYS-07 aprobada en CI remoto.
- Workflow ampliado a tres módulos × Debug/Release; run 53169563484 completado con los seis jobs en success.
- Ningún módulo está integrado todavía en UE5 ni probado en Android físico.

## Próximos pasos

1. Confirmar CI de los seis jobs.
2. Añadir más pruebas de fallos de escritura/recuperación en SYS-07.
3. Implementar pooling real y comportamiento de carriles en SYS-02.
4. Implementar visión espacial, búsqueda y tácticas de patrulla en SYS-03.
5. Definir adaptadores UE5 y persistencia durable Android.
6. Recuperar fuentes originales SYS-01/08; no reemplazarlos con implementaciones especulativas.


### Ronda 08 — build unificado y robustez de tráfico
- Añadido core/CMakeLists.txt, que compone save, traffic y police en un único build CMake.
- CI run 53169782147: build unificado Debug y Release aprobados.
- SYS-02 ahora reutiliza slots desactivados y rechaza posiciones/vectores no finitos; se añade test de que el contenedor no crece al reciclar.
- Pruebas locales integradas: Debug 3/3 y Release 3/3.
- CI run 53169902379 para la corrección SYS-02 en curso en el momento de esta entrada.

- Ronda 08: el primer CI de hardening SYS-02 (run 53169902379) falló en ambos modos por un guard NaN ausente en el archivo remoto. Se publicó la corrección en 1ca426c; run 53170009629 finalizó con Debug y Release success. El fallo queda registrado, no ocultado.
