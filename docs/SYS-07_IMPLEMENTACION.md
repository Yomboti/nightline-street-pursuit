# SYS-07 — Implementación inicial del sistema de guardado

**Estado:** implementación C++ portable inicial; todavía no integrada en Unreal Engine 5 ni validada en Android real.  
**Canon:** `docs/Biblia del juego.txt`, sección SYS-07 y QA de guardado.

## Contrato canónico cubierto

- Tres ranuras independientes: Slot 1, Slot 2 y Slot 3.
- Respaldo automático `Slot_Backup` y respaldo rotativo `.bak`.
- Escritura mediante `.tmp`, verificación de bytes y rotación `actual → .bak`, seguida de promoción `.tmp → actual`.
- CRC32 para detectar corrupción.
- Recuperación automática desde respaldo válido.
- Versión de esquema y punto de extensión `SaveMigrator` para migraciones.
- Guardado de perfil CHAR-01, eventos EV-01–EV-40, estado post-historia, variables VAR_*, coches poseídos, tuning mecánico/visual y configuraciones, CR, REP regional/global, tarjetas grises, coleccionables, talleres ocultos, miradores, récords, ciudad y último garaje seguro.
- Ajustes de accesibilidad separados en `UserSettings.sav`.

## Protección de las ranuras

La Biblia nombra un respaldo espejo global `Slot_Backup`. Para impedir que el respaldo reciente de Slot 2 se restaure accidentalmente en Slot 1, el prototipo conserva espejos identificados por ranura bajo `Slot_Backup/Slot_1.sav` etc., además del espejo global `Slot_Backup.sav`. Cada archivo contiene el identificador de ranura y solo puede restaurarse en la ranura correspondiente.

## Archivos

- `core/save/include/nightline/save/SaveSystem.h`
- `core/save/src/SaveSystem.cpp`
- `core/save/tests/SaveSystemTests.cpp`
- `core/save/CMakeLists.txt`

## Pruebas ejecutadas en el entorno local

- C++20 Debug: compilación correcta; CTest 1/1 aprobado.
- C++20 Release: compilación correcta; CTest 1/1 aprobado.
- Casos: round-trip de progreso, independencia de ranuras, ajustes separados, recuperación tras corrupción del archivo actual, fallo inducido de restauración, recuperación posterior y migración delegada.
- En la revisión remota Ronda 06 se añadió verificación de persistencia: una segunda instancia sin migrador lee el esquema ya migrado.
- GitHub Actions: Ronda 04 run `53168502003`, Ronda 05 run `53168904647` y Ronda 06 run `53168987049`; Debug y Release aprobados en las tres ejecuciones.

## Límites y trabajo pendiente

1. `std::ofstream::flush()` y el renombrado no garantizan por sí solos persistencia ante corte de energía. La capa UE5/Android debe implementar sincronización durable (fsync/FlushFileBuffers o equivalente) y probarla en dispositivo.
2. La migración real de cada versión futura debe definir transformaciones de campos aprobadas; no se inventan valores por defecto aquí.
3. El serializador usa un formato binario versionado propio. Antes de congelarlo para producción se necesita política formal de compatibilidad y fixtures de versiones anteriores.
4. Añadir pruebas de fallo inducido en cada etapa, corrupción de cada respaldo y actualización real de la app.
5. Los disparadores de autosave se conectarán a MissionDirector, compras/ventas, configuración, coleccionables y salida de taller mediante `RequestAutoSave(Reason)`. Este módulo no llama directamente a gameplay ni UI.
6. No se fija aquí un número canónico de versión: el valor se inyecta en el constructor.

## Criterio de aceptación

No se considera terminado. Es una primera implementación portable con pruebas locales. Para cerrarlo debe integrarse con ProgressionAndWorldState y MissionDirector, recibir el adaptador durable de plataforma y superar QA Android real: Force Close durante guardado, corrupción forzada y migración sin pérdida de coches ni créditos.


## Cobertura añadida en Ronda 07

- Prueba de truncado del archivo principal y corrupción de todos los respaldos disponibles; el sistema debe devolver ausencia de guardado válido en vez de restaurar datos dañados.
- CI ampliado para ejecutar SYS-07 junto con SYS-02 y SYS-03 en Debug y Release.
- GitHub Actions run 53169563484: los seis jobs save/traffic/police × Debug/Release terminaron en success.

## Validaciones adicionales — Ronda 14

- `save` y `load` rechazan identificadores de ranura fuera de Slot 1–3 antes de acceder al sistema de archivos.
- Pruebas nuevas: rechazo de ranuras inválidas; migración no disponible sin modificar la ranura de esquema antiguo; detección de corrupción CRC con recuperación desde respaldo.
- Resultado de CI de esta ampliación: pendiente de ejecución GitHub Actions.
- No se altera el formato binario ni se afirma persistencia durable Android.

### Resultado de Ronda 14

- CI GitHub Actions run `53175708554`: Debug SUCCESS y Release SUCCESS.
- Cobertura añadida: ranuras inválidas, payload excesivo, migración no disponible sin alterar el esquema antiguo y recuperación ante CRC inválido.
- Esto valida el núcleo portable en CI, no persistencia durable ni almacenamiento Android.
