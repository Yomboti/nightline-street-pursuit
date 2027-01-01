# NIGHTLINE: STREET PURSUIT — Registro de continuidad

> Documento acumulativo. Actualizarlo en cada ronda de trabajo. La Biblia maestra conserva la autoridad; este archivo registra el estado de producción y no la reemplaza.

## Reglas permanentes

- Fuente canónica: [Biblia del juego.txt](Biblia%20del%20juego.txt). No alterar su contenido al registrar avances.
- Mantener el desarrollo en `main`; no crear ramas de trabajo adicionales.
- Mantener identificadores estables (`CHAR`, `CAR`, `LOC`, `CH`, `EV`, `SC`, `DIA`, `SYS`, `ART`).
- No inventar detalles que la Biblia deje pendientes. Marcar claramente `[CANON]`, `[PROPUESTA]` y `[PENDIENTE]`.
- Distinguir código implementado, probado, parcial y pendiente. Un test de módulo no equivale a una función completa del juego.
- Dirección final: núcleo portable C++ y posterior integración Unreal Engine 5 para Android. La antigua implementación Canvas/WebView queda como prototipo heredado.
- No generar APK ni publicar builds de distribución sin autorización expresa.

## Estado de referencia — 1 de enero de 2027

### Ronda 01 — núcleo inicial

Paquete local informado: `NIGHTLINE_Core_Paralelo_Ronda01.zip`.

Módulos trabajados:
- `SYS-01`: núcleo de conducción arcade, superficies, drift, nitro y solicitud de reset. Implementación parcial.
- `SYS-02/03`: reglas iniciales de tráfico y policía; perfiles Heat y restricciones de aparición.
- `SYS-07`: guardado con tres slots, checksum CRC32 y flujo temporal/backup. Serialización completa y durabilidad de plataforma pendientes.
- `SYS-08`: validación de parámetros de HUD móvil; renderizado final pendiente.

Verificación comunicada: compilación C++20 Debug y Release; dos grupos de pruebas. Los tests Debug se ejecutaron con aserciones activas.

### Ronda 02 — correcciones y ampliación

Paquete local informado: `NIGHTLINE_Core_Paralelo_Ronda02.zip`.

Avances comunicados:
- `SYS-01`: corrección de la regla térmica para limitarla a `LOC-VAL` / `EV-21`, temperatura superior a 35 °C y tres cargas de nitro encadenadas; cuatro segundos sin nitro para refrigeración.
- `SYS-02`: pool de tráfico con perfiles de capacidad Bajo 10, Medio 16 y Alto 22; límites de aparición de 90 m en ciudad y 160 m en autopista.
- `SYS-03`: pool policial de seis unidades; fases de persecución, búsqueda y enfriamiento; multiplicador de escondites ×1,8; regla de taller seguro tras perder contacto visual durante más de cinco segundos.
- Pruebas comunicadas: Debug 2/2 y Release 2/2, con comprobaciones que permanecen activas en Release.

**Nota de sincronización:** esta entrada conserva el registro de la ronda comunicada. Los fuentes del paquete de ronda 02 deben incorporarse al repositorio en una sincronización posterior verificando cada archivo y sus pruebas; no se debe reconstruir código ausente a partir de esta descripción.

## Próxima ronda

1. Recuperar y sincronizar los fuentes reales de la ronda 02 en `main`, comparándolos con el árbol existente antes de sobrescribir.
2. Corregir y completar `SYS-07`: modelo de progreso y serialización según los campos exactos de la Biblia, migraciones de esquema y adaptadores de persistencia por plataforma.
3. Completar tráfico `SYS-02`: carriles, señalización, pooling y comportamiento de circulación, sin exceder los presupuestos móviles definidos.
4. Completar policía `SYS-03`: línea de visión, búsqueda por último punto conocido, bloqueos, escondites y transiciones de estado según las reglas canónicas.
5. Abrir contratos de `SYS-04`, `SYS-05` y `SYS-06` únicamente después de extraer sus requisitos de la Biblia.
6. Ejecutar pruebas Debug y Release; registrar exactamente lo que pasó y lo que sigue parcial.

## Plantilla obligatoria para cada nueva ronda

### Ronda NN — fecha
- **Base revisada:** commit de partida y archivos relevantes.
- **Requisitos de Biblia:** secciones/IDs aplicables.
- **Cambios:** archivos y comportamiento implementado.
- **Pruebas:** comandos, entorno y resultados.
- **Estado:** implementado / probado / parcial / pendiente.
- **Decisiones abiertas:** sin cerrar parámetros pendientes.
- **Commit:** SHA y enlace.
- **Siguiente paso:** tarea concreta y dependencias.

## Ronda 03 — 1 de enero de 2027: continuidad y auditoría del repositorio

- **Base revisada:** rama `main`; Biblia maestra, README y este registro.
- **Biblia:** se confirmó el archivo íntegro `docs/Biblia del juego.txt` (4.257 líneas en la lectura de este corte). No se modificó.
- **Requisitos:** continuidad de producción, preservación de canon, 16 decisiones pendientes de §21, rama única `main`.
- **Cambios publicados:** `INICIO_NUEVO_CHAT.md`, `docs/ESTADO_ACTUAL.md`, `docs/DECISIONES.md`, `docs/CHANGELOG.md`.
- **Auditoría técnica:** no se localizaron `CMakeLists.txt`, `include/nightline/*`, `src/*` ni `tests/*` de las rondas técnicas anteriores en las rutas esperadas. Los ZIP de rondas anteriores no están disponibles en el entorno actual.
- **Estado:** infraestructura documental publicada; fuentes técnicos anteriores pendientes de recuperación e integración. No se ejecutó compilación ni pruebas de código en esta ronda.
- **Decisiones:** las 16 decisiones de §21 permanecen pendientes; no se ha aprobado ninguna.
- **Siguiente paso:** recuperar los ZIP/fuentes originales de rondas 01/02, compararlos con `main`, integrarlos sin sobrescribir contenido válido y repetir pruebas Debug/Release.

## Ronda 04 — 1 de enero de 2027: SYS-07 guardado y recuperación

- **Canon consultado:** `docs/Biblia del juego.txt`, SYS-07 y matriz QA de guardado; Biblia sin modificaciones.
- **Implementación publicada:** núcleo C++20 portable en `core/save/` con tres ranuras, CRC32, escritura temporal, rotación .bak, respaldo espejo, recuperación, migrador delegado y `UserSettings.sav` separado.
- **Protección de ranuras:** respaldo espejo por ranura además del espejo global, para evitar recuperar por error el contenido de otra ranura.
- **Pruebas locales:** compilación C++20 Debug y Release; CTest 1/1 en cada configuración. Incluye round-trip, independencia de ranuras, ajustes separados, corrupción y recuperación, migración delegada.
- **Integración:** todavía no conectado a UE5, MissionDirector ni ProgressionAndWorldState; sin prueba física Android.
- **Límite técnico:** falta sincronización durable específica de plataforma y pruebas de apagado/Force Close real.
- **Continuidad:** añadidos `docs/SYS-07_IMPLEMENTACION.md` y workflow `.github/workflows/sys07-tests.yml`; README, estado y changelog actualizados.
- **Siguiente paso:** ejecutar CI en GitHub, ampliar pruebas de fallo inducido y diseñar adaptador durable UE5/Android. Recuperar en paralelo los fuentes exactos SYS-01/02/03/08 de rondas 01/02.

## Nota de CI y automatización — Ronda 04

- El primer CI estricto encontró warnings de indentación en el archivo C++; se corrigieron antes de dar por buena la ronda.
- Nueva ejecución de CI en Debug/Release lanzada sobre el commit `6bb9f1543474ce65f67a6b4a4f2ef5e83554b16d`; confirmar su resultado antes de marcar CI remoto como aprobado.
- El workflow previo de APK disparaba compilaciones con cada push. Se cambió a `workflow_dispatch` para que futuras APK solo se construyan manualmente. Los jobs anteriores ya iniciados no se pudieron cancelar con las acciones disponibles.
