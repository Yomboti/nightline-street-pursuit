# NIGHTLINE — Historial de cambios

Registro acumulativo. Las entradas anteriores se conservan.

## 2027-01-01 — Ronda 04: primera implementación SYS-07

- Añadido workflow CI `.github/workflows/sys07-tests.yml` para ejecutar Debug y Release en GitHub Actions.
- La primera ejecución estricta detectó warnings de indentación en el serializador; se corrigió el flujo y se relanzó CI. El resultado de la ejecución corregida queda pendiente de confirmación.
- El workflow antiguo de APK se cambió de `push` automático a `workflow_dispatch` manual. Los jobs ya iniciados por commits previos pueden seguir en curso; no se han solicitado ni descargado artefactos.
- Añadido núcleo C++20 portable de guardado bajo `core/save/`.
- Modelado el estado persistente indicado por SYS-07: perfil, campaña, VAR_*, vehículos/tuning, CR, REP, tarjetas grises, coleccionables, talleres, miradores, récords, ciudad y garaje.
- Implementadas tres ranuras, respaldo rotativo .bak, espejo global y espejos identificados por ranura para evitar restauración cruzada.
- Implementados CRC32, verificación del temporal, recuperación y punto de extensión SaveMigrator.
- Separados los ajustes de accesibilidad en UserSettings.sav.
- Pruebas locales C++20 Debug y Release: 1/1 aprobada en cada configuración.
- Límite: falta sincronización durable específica de plataforma; no probado en Android ni integrado en un motor.
- Archivos: core/save/CMakeLists.txt, core/save/include/nightline/save/SaveSystem.h, core/save/src/SaveSystem.cpp, core/save/tests/SaveSystemTests.cpp, docs/SYS-07_IMPLEMENTACION.md.

## 2027-01-01 — Ronda 03: continuidad y auditoría

- Añadidos INICIO_NUEVO_CHAT.md, docs/ESTADO_ACTUAL.md, docs/DECISIONES.md y este changelog.
- Confirmada Biblia maestra íntegra; no modificada.
- Fuentes de rondas técnicas 01/02 no localizados en el árbol auditado; recuperación pendiente.
- No se ejecutó compilación de esos fuentes en esa ronda.

## Rondas técnicas anteriores — registro histórico

### Ronda 01 (paquete local comunicado)
- SYS-01: núcleo parcial de conducción, superficies, drift, nitro y solicitud de reset.
- SYS-02/03: reglas iniciales de tráfico y policía.
- SYS-07: guardado con tres slots, CRC32 y flujo temporal/backup; serializer completo y durabilidad de plataforma pendientes.
- SYS-08: validación de parámetros del HUD móvil.
- Pruebas comunicadas: C++20 Debug/Release, dos grupos; Debug con aserciones activas.
- Estado GitHub al auditar el 2027-01-01: fuentes no localizados en las rutas esperadas.

### Ronda 02 (paquete local comunicado)
- SYS-01: regla térmica para LOC-VAL/EV-21, >35 °C, tres cargas encadenadas y enfriamiento de cuatro segundos.
- SYS-02: TrafficPool con capacidades de prueba Bajo 10, Medio 16 y Alto 22; distancias 90 m ciudad / 160 m autopista.
- SYS-03: PolicePool de seis unidades, fases persecución/búsqueda/enfriamiento, escondites ×1,8 y acceso seguro al taller tras más de cinco segundos sin contacto visual.
- Pruebas comunicadas: Debug 2/2 y Release 2/2 con comprobaciones activas en Release.
- Estado GitHub al auditar el 2027-01-01: fuentes no localizados en las rutas esperadas.

## Política

Añadir una entrada por ronda con fecha, resumen, archivos, pruebas, commit y pendientes. No borrar entradas históricas para ocultar errores o cambios de criterio.

## 2027-01-01 — Ronda 05: restauración de respaldo SYS-07

- Corregido `SaveSystem::load`: si encuentra un respaldo válido pero no puede restaurarlo en la ranura activa, ahora devuelve error en lugar de informar una recuperación que no ocurrió.
- Añadida prueba de fallo inducido: bloquea el temporal de restauración, verifica que la carga falla de forma explícita y luego retira el bloqueo para confirmar que la recuperación sí funciona.
- Commits: `90e62d68c7eaeb13eb3c9c7df600fc94a6308f94` (código) y `88d2223128c1c3c181f807023940ca240bfbb0ba` (prueba).
- CI Debug/Release de la revisión nueva está en ejecución; no se marca como aprobado hasta ver ambos trabajos en `success`.
- **Resultado CI Ronda 05:** ejecución `53168904647` finalizada; `test (Debug)` y `test (Release)` completados con `success`.

## 2027-01-01 — Ronda 06: persistencia de migraciones SYS-07

- Corregido `SaveSystem::load`: si una migración se ejecuta pero no se puede persistir el nuevo esquema en el archivo principal, la carga devuelve error en vez de presentar la migración como guardada.
- Añadida comprobación de persistencia: tras migrar, una segunda instancia sin `SaveMigrator` carga el archivo con el esquema nuevo y confirma que no necesita migrar de nuevo.
- Commits: `d6c47b686fe09f97a7ccb25a3e440651576a50d5` (código) y `22ca708d546c5af1f733af90b43f9496ebdc05fc` (prueba).
- CI `53168987049` finalizada; Debug y Release completados con `success`.

## 2027-01-01 — Ronda 08: build unificado y robustez del pool de tráfico

- Añadido `core/CMakeLists.txt` para configurar, compilar y probar save, traffic y police desde un único árbol CMake.
- CI run `53169782147`: Debug y Release del build unificado aprobados.
- SYS-02: reutilización de slots inactivos para impedir crecimiento indefinido del vector de datos al reciclar tráfico; rechazo de entradas no finitas.
- Pruebas locales integradas: 3/3 en Debug y 3/3 en Release.
- Commit de build unificado `b9c3615`; commit de robustez SYS-02 `f6b0c95`.
- El primer CI de hardening SYS-02 (run `53169902379`) falló en Debug y Release porque faltaba el guard de coordenadas no finitas en el archivo remoto. Corregido en `1ca426c2db989befb0bd0e02f81b5afe6b04fc36`; CI run `53170009629` finalizó con Debug y Release en `success`.

## 2027-01-01 — Ronda 09: dirección Unity 6.7 LTS + URP para Android

- Registrada la decisión explícita del responsable: Unity 6.7 LTS + URP pasa a ser el motor principal; Unreal Engine 5 queda pausado como alternativa futura.
- Añadido `docs/ARQUITECTURA_UNITY_ANDROID.md` con criterios de renderizado realista escalable, mundo abierto por sectores, vehículos, iluminación, lluvia, perfiles y validación.
- Actualizado README, arquitectura del núcleo, continuidad, estado actual e instrucciones de reanudación.
- La Biblia no se modificó; las 16 decisiones de §21 siguen pendientes.
- No se creó un proyecto Unity, no se ejecutó el Editor, no se compilaron APKs y no se realizó una prueba Android.


## 2027-01-01 — Ronda 10: logger automático Unity
- Añadido `Unity/Assets/Scripts/Diagnostics/NightlineLogBootstrap.cs`.
- Arranque automático antes de la primera escena; archivo local por sesión en `persistentDataPath/NIGHTLINE_Logs`.
- Captura de niveles Unity, excepciones/stack trace, inicio/cierre y ciclo de pausa/reanudación.
- Segmentación prevista de 5 MiB por archivo y política inicial de retención.
- Añadida documentación de privacidad, límites de crash nativo y pruebas de integración pendientes.
- No se ha compilado ni ejecutado Unity: el proyecto todavía no existe. No se generó APK.


## 2027-01-01 — Ronda 11: retención de logs, catálogo de diagnóstico y auditoría de tuning/garaje

- Corregida la retención: el logger conserva 10 sesiones completas, agrupando las partes rotadas por su identificador de sesión; ya no trata cada archivo como una sesión independiente.
- Añadido `Unity/Assets/Scripts/Diagnostics/NightlineLogCatalog.cs`: listado acotado de logs recientes y lectura de un archivo con validación de directorio/nombre.
- Documentada la futura pantalla de Diagnóstico y la necesidad de compartir mediante mecanismo Android seguro, no rutas file://.
- Añadido `docs/AUDITORIA_SYS04_SYS05.md` con lectura literal de los nombres y funciones canónicas.
- Hallazgo: SYS-04 tiene cuatro ajustes (Calle/Drift/Agarre/Recta) y SYS-05 hasta tres configuraciones (Carrera/Drift/Persecución). Se registra como ambigüedad no resuelta; no se unifican.
- Sin proyecto Unity, compilación, pruebas Android ni APK. La Biblia permanece intacta.


## 2027-01-01 — Ronda 12: lectura acotada de logs, contrato C++/Unity y trazabilidad SYS-01/SYS-07

- Endurecido NightlineLogCatalog.ReadLogFile: lectura limitada por defecto a 512 KiB y máximo explícito de 5 MiB, evitando cargar archivos arbitrariamente grandes en memoria.
- Añadido docs/CONTRATO_INTEROP_UNITY_CPP.md con propuesta de ABI C estable, DTOs, ownership, errores y división de responsabilidades.
- Añadido docs/SYS-07_AUTOSAVE_CONTRACT.md con los disparadores obligatorios de guardado automático y restricciones manuales de la Biblia.
- Añadido docs/SYS-01_TRAZABILIDAD_CONDUCCION.md con requisitos y coeficientes de superficies, drift, nitro, calor y recuperación.
- Actualizadas arquitecturas Core/Unity, estado, continuidad e inicio de nuevo chat.
- Fuentes documentales y C# añadidas; no hay proyecto Unity ni pruebas Unity/Android. Sin APK. Biblia no modificada.

## 2027-01-01 — Ronda 13: hardening de diagnóstico, SYS-03 y preparación Unity

- NightlineLogBootstrap limita cada registro a 64 Ki caracteres para impedir que un stack trace aislado genere una parte mayor que el límite nominal de 5 MiB.
- NightlineLogCatalog ahora limita también la lectura real a maximumBytes + 1 y detecta crecimiento concurrente del archivo activo.
- SYS-03 rechaza distancias no finitas y muestras NaN/infinitas de tiempo/velocidad sin avanzar timers ni provocar arrestos.
- Añadidas pruebas de entradas no finitas para SYS-03; resultado CI pendiente.
- Añadidos docs/REVISION_TECNICA_RONDA13.md y docs/ESCENA_VERTICAL_UNITY.md.
- Confirmado en el árbol que el módulo Android existente es un prototipo heredado basado en WebView; no es el juego Unity ni la aplicación nativa final.
- No se ejecutó Unity, no se generó APK y no se modificó la Biblia.

### Verificación CI de Ronda 13

- GitHub Actions run 53174861323: Debug SUCCESS y Release SUCCESS para SYS-02, SYS-03 y SYS-07 en el núcleo C++ portable.

## 2027-01-01 — Ronda 14: SYS-07, SYS-08 e interoperabilidad

- SYS-07: validación de identificadores de ranura, límites de payload y estado migrado; pruebas para ranuras inválidas, payload excesivo, migración bloqueada sin alterar datos antiguos y recuperación por CRC.
- GitHub Actions run 53175708554: Debug SUCCESS y Release SUCCESS. La ejecución anterior 53175592566 falló por helper no usado; se corrigió reutilizando validSlot y la ejecución de seguimiento pasó.
- SYS-08: creada matriz HUD/controles táctiles/accesibilidad basada en la Biblia; sin prefabs ni scripts Unity.
- Contrato Unity/C++ ampliado con las estructuras actuales y los requisitos de transferencia para SYS-02/SYS-07; no hay ABI ni P/Invoke implementado.
- Auditoría del árbol: no se localizaron fuentes históricas SYS-01 VehicleCore ni SYS-08/09; no se reconstruyen a partir de resúmenes.
- Sin proyecto Unity ejecutable, sin prueba Android física, sin APK y sin cambios a la Biblia.

### Verificación final SYS-07 — Ronda 14

- GitHub Actions run 53175862030: Debug SUCCESS y Release SUCCESS.
- Incluye prueba de migrador adverso fuera de límites, preservación del archivo antiguo y recuperación CRC desde .bak.

### SYS-01 — Plan de aceptación

- Añadido docs/SYS-01_PLAN_PRUEBAS_CONDUCCION.md para preparar las pruebas del futuro VehicleCore Unity/C++ sin inventar física ni reemplazar la fuente histórica ausente.

## 2027-01-01 — Ronda 15: primera frontera C ABI experimental para SYS-03

- Añadido módulo `core/interop` y conectado a `core/CMakeLists.txt`.
- Implementada fachada C experimental para SYS-03 (policía) y extendida a SYS-02 (tráfico), con handles opacos, DTOs `struct_size`, códigos de estado, validación UTF-8 y contención de excepciones.
- Añadidas pruebas de versión ABI, Heat/capacidad, ciclo de vida, tamaños de DTO, flags, spawn/add/duplicados/desactivación/conteo, cues de tráfico, arresto, créditos, UTF-8 y argumentos inválidos.
- CI inicial SYS-03 run `53176284133`: Debug/Release SUCCESS. Primera extensión SYS-02 run `53176699520`: falló en Debug/Release por dependencia de include ausente; corregido enlazando `nightline_traffic`.
- CI de seguimiento run `53176762180`: Debug SUCCESS y Release SUCCESS; configuración, compilación y CTest completados.
- Actualizado `docs/CONTRATO_INTEROP_UNITY_CPP.md` para separar esta prueba experimental de la ABI de producción.
- Limitaciones: SYS-02/SYS-03 parciales; SYS-07 sin fachada, sin P/Invoke, Unity, Android NDK/arm64, threading concurrente ni validación física. Sin APK. Biblia intacta.


### Verificación de compatibilidad C11 — Ronda 15

- Habilitado compilador C junto a C++ en el build del núcleo.
- Añadido `core/interop/tests/CAbiHeaderSmoke.c` para compilar el encabezado público como C11.
- CI run `53176928250`: Debug SUCCESS y Release SUCCESS; build y CTest completos.


## Ronda 16 — auditoría de ramas, CI y prueba Godot

- Se verificó el HEAD y árbol completo de `main`, y se comparó con `godot-proof` y `ci-diag`.
- Se documentaron las pruebas C++ aprobadas y el resultado real de Godot 4.8: exportación APK Debug Android firmada en GitHub Actions (runs #10–#12; run #12 `53190116279`).
- Se separó explícitamente exportación exitosa de instalación, runtime y jugabilidad, todavía no probados en dispositivo.
- Se mantiene Unity 6.7 LTS + URP como motor aprobado; no se fusiona Godot ni se modifica la Biblia.
- Informe: `docs/REVISION_TECNICA_RONDA16.md`.


## 2027-01-01 — Ronda 17: Godot aprobado y conducción inicial

- Aprobado explícitamente Godot 4.8 como motor principal; Unity 6.7 + URP queda como dirección histórica y UE5 sigue pausado.
- Incorporado a `main` el proyecto Godot 4.8 con renderer Mobile/Vulkan, escena principal, icono y preset Android.
- Reemplazado el avance automático por conducción arcade provisional con aceleración, freno, reversa, dirección, freno de mano/drift y cámara chase.
- Añadidos controles táctiles, HUD de velocidad, faros y marcas viales.
- Añadido workflow headless de validación; no exporta APK automáticamente.
- Física aún provisional; no es SYS-01 ni está integrada con C++.
- Sin prueba Android física ni mediciones de rendimiento. Biblia intacta.


## 2027-01-01 — Ronda 18: transición Godot y diagnóstico local
- Se alineó la documentación principal con Godot 4.8 como motor de producción.
- Añadido logger local por sesión en Godot y conectado al arranque de la escena de conducción.
- Añadido informe `docs/REVISION_TECNICA_RONDA18.md`.
- Validación headless de la nueva instrumentación pendiente; no se afirma prueba Android física. Biblia intacta.


## 2027-01-01 — Ronda 19: conducción, tráfico ambiental y ciudad modular

- Mejoras provisionales al manejo, deriva lateral, respuesta visual de carrocería/ruedas y contactos con tráfico/bordes.
- Cuatro vehículos ambientales de prueba; no son la IA canónica SYS-02.
- Logger con telemetría periódica local de velocidad, lateral, dirección, drift y FPS.
- Añadidos sectores de ciudad modulares con MultiMesh y streaming acotado de seis sectores alrededor del jugador.
- Añadido smoke test headless de streaming y movimiento del vehículo.
- CI Godot runs #14, #15 y #16: SUCCESS en importación, arranque y pruebas de streaming.
- CI run #7 detectó errores de script que se corrigieron y se volvieron a validar; los fallos permanecen documentados.
- Sin APK de distribución ni pruebas Android físicas. Biblia intacta.
- Informe: docs/REVISION_TECNICA_RONDA19.md.

### Ronda 19 — validación ampliada
- Añadidos cuatro perfiles gráficos de escala 3D persistentes sin recortar contenido.
- Smoke test ampliado para verificar movimiento del vehículo y cambio de perfil.
- GitHub Actions run `53207988460` (#24): SUCCESS. Fallos intermedios de autoload/ownership corregidos y conservados en historial.


### Ronda 19 — cierre técnico y siguiente integración
- Smoke test ampliado: streaming de seis sectores, cuatro vehículos ambientales, movimiento del jugador y perfiles gráficos persistentes.
- CI Godot run `53208079833` (#26): SUCCESS. Run #25 falló por un marcador de salida desactualizado, corregido en el workflow.
- Añadido `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md`; la GDExtension todavía no está implementada. No APK de distribución ni prueba Android física.

## 2027-01-01 — Ronda 20: streaming bidireccional y preintegración C++

- Añadidos contadores de sectores creados/liberados/pico activo y API `get_stream_stats()` al streamer Godot.
- Ampliado el smoke test para avance, retroceso a sectores negativos y recuperación hacia delante; se comprueban seis sectores activos y contadores de ciclo de vida.
- Godot CI run `53208469197` (#28): SUCCESS con la prueba ampliada.
- Preparado el núcleo C++ para enlace compartido mediante `POSITION_INDEPENDENT_CODE` y añadido target `NightlineExtensionLinkSmoke`. La validación C++ de este nuevo target aún debe confirmarse.
- No es una GDExtension ni una compilación Android; no hay binding godot-cpp, descriptor ni biblioteca arm64.
- Informe: `docs/REVISION_TECNICA_RONDA20.md`. Biblia intacta; sin APK de distribución ni prueba física Android.

## 2027-01-01 — Ronda 21: determinismo procedural y evaluación godot-cpp

- Smoke test amplía QA para comparar las 18 transformaciones de edificios en dos sectores con mismo seed/índice; se comprueban origen y base con tolerancia aproximada.
- Runs #29–#32 detectaron fallos reales en el test nuevo; se corrigieron la localización del MultiMesh y la aserción de transformaciones. Los fallos permanecen en historial.
- Godot CI run `53209895735` (#33), commit `d645c310ba52e73044c2882daaba1c854fdc0138`: SUCCESS en importación, arranque y pruebas de streaming/determinismo.
- Evaluado el binding oficial godot-cpp: licencia MIT y API objetivo 4.8 mediante `api_version=4.8`; aún no se fija SHA ni se añade dependencia hasta probar una revisión inmutable en CI.
- Informe: `docs/REVISION_TECNICA_RONDA21.md`. Biblia intacta; no Android físico ni APK de distribución.


## 2027-01-01 — Ronda 22: QA de streaming, scaffold GDExtension y auditoría de firma

- Smoke test cubre salto largo, reemplazo de ventana, retorno y frontera exacta negativa -64 m; run #34 detectó contadores esperados incorrectos y run #37 `53212987004` SUCCESS tras corregirlos.
- Fijado godot-cpp `10.0.1-stable` SHA `7d69bf214ce5f4bd2a75ce9047f606bdd536e679`, MIT, API Godot 4.8.
- Creado scaffold Linux GDExtension: SConstruct, `NightlineNativeBridge`, descriptor y smoke test de ABI.
- Añadido workflow CI de GDExtension; build CMake del núcleo C ABI aprobado, compilación SCons y carga Godot pendientes al corte.
- Auditada la firma Android: Gradle antiguo produce `assembleDebug`; el proyecto Godot no tiene export preset Android. Añadida política de firma estable y bloqueo hasta verificar el certificado instalado.
- No APK de distribución ni prueba física Android. Biblia intacta.
- Informe: `docs/REVISION_TECNICA_RONDA22.md`.


## 2027-01-01 — Ronda 23: corrección de enlace GDExtension y QA streaming

- Corregido enlace de bibliotecas estáticas interop/police/traffic y añadido `--no-undefined` para detectar fallos de enlace.
- Añadida comprobación `ldd -r` al workflow GDExtension.
- Ampliada prueba streaming para asegurar que moverse dentro del mismo sector no reconstruye la ventana; Godot run #39 `53213639203`: SUCCESS.
- Workflow GDExtension actualizado para compilar todo el núcleo CMake y ejecutar CTest antes de construir el plugin.
- `.gitignore` actualizado para excluir cachés y binarios generados de Godot/SCons.
- Run GDExtension #8 `53213639231` pendiente al corte; runs previos fallaron por símbolo indefinido y no se presentan como éxito.
- Informe: `docs/REVISION_TECNICA_RONDA23.md`.


## 2027-01-01 — Ronda 24: auditoría de carga GDExtension

- C++ CI run #41 `53213817066`: SUCCESS en Debug/Release y CTest.
- GDExtension run #8 compiló y superó `ldd -r`, pero Godot abortó con código 134 durante la importación headless; causa aún no determinada.
- GDExtension run #11 `53213817121` seguía en compilación SCons al último chequeo.
- Corregido el plan de integración para reflejar el pin real de godot-cpp y separar build correcto de carga no validada.
- Sin Android arm64, integración gameplay ni APK de distribución. Biblia intacta.
- Informe: `docs/REVISION_TECNICA_RONDA24.md`.



## 2027-01-01 — Ronda 25: captura visual auténtica y trabajo paralelo

- Añadido `.github/workflows/godot-visual-capture.yml`: intenta ejecutar el proyecto Godot 4.8 real en CI con Xvfb y Vulkan Mesa/Lavapipe, grabar OGV y extraer PNG, publicando también el log.
- Primera ejecución `53214569719` falló al asumir una ruta fija de ICD Lavapipe; corregido para detectar el manifiesto instalado. Segunda ejecución `53214646877` renderizó 90 frames a 30 FPS con Vulkan/Lavapipe, pero FFmpeg falló por ruta relativa incorrecta del OGV. Corregido en commit `8c10f20dad8a061f73cb5ae06aa09fcd0d325686`; tercera ejecución `53214780589` en curso.
- Auditoría de escena: carretera de 8 m, sectores de 64 m, aceras, edificios MultiMesh, ventanas cian emisivas, farolas cálidas, niebla, coche provisional, cámara chase, HUD táctil y cuatro vehículos ambientales.
- Core C++ run `53213817066` (#41): SUCCESS. GDExtension run `53213817121` (#11): compilación SUCCESS, pero el editor Godot abortó con código 134 durante importación headless. El workflow se separó en importación sin descriptor y carga en runtime; seguimiento #12 `53214677443` en curso.
- Informe: `docs/REVISION_TECNICA_RONDA25.md`; commit de workflow `550877d18e43cd2342531215d5b1a5cfdd0df3dc`.
- Sin cambios a la Biblia, sin APK de distribución y sin prueba física Android.



## 2027-01-01 — Ronda 26: primera captura auténtica verificada

- Visual Capture #3 `53214780589` SUCCESS; artefacto `nightline-current-visual-capture` ID `18431627801` contiene PNG 1920×1080, vídeo OGV y log.
- PNG extraído e inspeccionado: captura real del prototipo Godot 4.8 desde CI, con coche provisional, tráfico ambiental, calle nocturna y HUD táctil.
- Render ejecutado con Vulkan Forward Mobile sobre llvmpipe software; 90 frames a 30 FPS. Los tiempos no son benchmark Android.
- GDExtension #12 `53214677443` seguía en compilación; carga runtime pendiente.
- Informe: `docs/REVISION_TECNICA_RONDA26.md`.

- GDExtension smoke test ampliado a 64 instancias, ABI=1 y liberación de referencias; CI exige el marcador de lifecycle. Validación pendiente.

- Godot validation #40 `53215046408`: SUCCESS (importación, arranque, escena y streaming). Visual Capture #4 `53215046428` en curso; GDExtension #13 `53215046555` y #14 `53215054209` en curso; #14 incluye la aserción de lifecycle 64 instancias. Ningún resultado GDExtension runtime aprobado aún.

- Workflow GDExtension actualizado para ejecutar SCons con `-j2` y evitar compilación serial innecesariamente lenta; commit `c6c690395b80242b38441424e34481a61c7978ea`. Nueva validación pendiente.


## 2027-01-01 — Ronda 27: mejora de bloque urbano
- Sustituida la composición de edificios genéricos por un bloque procedural con variación arquitectónica y fachada detallada.
- Añadidos ventanas, rótulos, azoteas, aceras, bordillos, mobiliario urbano, árboles y farolas.
- Añadida telemetría de inventario visual y aserciones de QA.
- No representa todavía las seis ciudades completas; no se altera el canon.


## 2027-01-01 — Ronda 27 (continuación)
- Mejoras paralelas en escena, vehículo, tráfico ambiental, diagnóstico de streaming y API de perfiles gráficos.
- Pruebas ampliadas para luces, detalles de vehículos e inventario agregado de seis sectores.


## 2027-01-01 — Ronda 27 (segunda ampliación)
- Luces traseras dinámicas, inventario visual agregado en logs y QA de perfiles gráficos.


## Ronda 28 — producción de mundo, flota e historia
- Añadidos perfiles de identidad visual para las seis ciudades y conectados al generador de sectores; Metrópolis continúa como perfil predeterminado.
- Añadido catálogo de los nueve coches canónicos y sus conductores, sin inventar estadísticas o clases pendientes del Entregable D.
- Añadido registro de los 40 eventos, distinguiendo EV-01..EV-10 detallados de EV-11..EV-40 definidos a nivel de esquema.
- Informe: docs/REVISION_TECNICA_RONDA28.md. Biblia intacta; escala y ubicación mundial de §21 no fijadas.
- CI posterior a la integración pendiente.


## Ronda 28 — ampliación de arquitectura regional
- La geometría procedural ahora consume parámetros de altura y anchura por ciudad, además de materiales de carretera y aceras diferenciados.
- Metrópolis prioriza torres; Costa Azul y Ciudad Antigua mantienen escalas menores; Distrito Industrial usa volúmenes más anchos; Sierra Norte conserva alturas intermedias/variables; Valle del Desierto utiliza construcciones bajas.
- QA ampliado para generar los seis perfiles y comprobar sus inventarios y bandas de altura. El test de CI debe confirmar el resultado.
- No se fijan coordenadas, distancias ni fronteras del mapa: §21 permanece abierto. El grafo vial definitivo requiere respetar las conexiones explícitas de cada capítulo y no improvisar una geografía global.
- La flota aún no se sustituye por modelos finales: las fichas del Entregable D son la referencia pendiente para evitar siluetas no canónicas.


## Corrección QA Ronda 28 — selección de malla arquitectónica
- La primera validación de los seis perfiles falló porque el helper de test seleccionaba el primer MultiMesh del sector (marcas viales) en lugar del nodo `Building_Massings`; el resultado de escala 1.0 era una lectura del objeto equivocado, no un fallo de los perfiles de altura.
- Corregido el helper para localizar por nombre el MultiMesh arquitectónico antes de comparar alturas.
- Nueva ejecución Godot CI pendiente.


## Ronda 28 — primeros modelos de coches canónicos
- Consultado el Vol. 7 / Entregable D de la Biblia (sin modificarlo): CAR-01 es un compacto hatchback usado de 3 puertas; CAR-02 coupé de precisión; CAR-03 coupé tuner de drift; CAR-04 muscle coupé industrial.
- Añadido `game/scripts/content/vehicle_visual_factory.gd`: blockouts 3D procedurales diferenciados para CAR-01..CAR-04, con proporciones, color de fábrica y rasgos identificativos de frontal, capó, laterales, zaga y escape descritos en la Biblia.
- El coche jugable del prototipo pasa a usar CAR-01 en blanco hueso gastado. No se modifican estadísticas de conducción ni se afirma que los blockouts sean modelos finales.
- QA incorpora una prueba de construcción de los cuatro blockouts. Pendiente de CI.
- CAR-05..CAR-09 no se inventan en esta fase: deben implementarse con sus fichas exactas del mismo Entregable D.


## Corrección QA adicional — medición de altura
- El test no debe inferir la altura de los edificios a partir de la escala devuelta por MultiMesh (la representación transform puede normalizar la base). El sector ahora expone la altura máxima calculada durante la generación procedural y el test verifica ese dato de generación directamente.
- Esta métrica comprueba que los perfiles regionales se aplican; no sustituye una inspección visual de las siluetas.


## Ronda 28 — narrativa jugable del Capítulo 3
- Añadido `game/scripts/content/chapter_03_story.gd` con los eventos EV-11..EV-15 transcritos/estructurados desde el Vol. 2A de la Biblia: cronología, localizaciones, personajes, coches, objetivos, requisitos, escenas, recompensas, consecuencias y diálogos principales.
- Preservados los indicios #3 y #4 de Damián, la participación activa de Valeria, la investigación paralela de Elena y la retirada pragmática de Bruno del negocio de Voss.
- QA verifica los cinco eventos, la secuencia de desbloqueo y presencia de diálogos. Este registro de contenido todavía no equivale a cinemáticas ni misiones runtime terminadas.


## Integración de contenido de campaña
- `NightlineCampaignRegistry.get_full_event()` combina la ficha de campaña con el contenido narrativo detallado de CH-03 cuando existe, sin alterar el esquema de los eventos aún no desarrollados.
- QA comprueba que EV-11 se resuelve desde el registro general y expone sus diálogos de capítulo.


## Fichas técnicas iniciales verificadas
- CAR-01..CAR-04 incorporan clase, índice, tracción, transmisión, motor ficticio, potencia/par/peso y estadísticas base transcritos del Vol. 7 / Entregable D.
- CAR-01 figura como propuesta de nombre (no se convierte en canon); CAR-02..CAR-04 conservan sus nombres canónicos.
- EV-12 deja sus recompensas como no especificadas en el registro, en vez de asumir cero.

 
## Continuación de producción paralela — Ronda 28
### Vehículos
- Se añadieron conjuntos de cuatro ruedas a los blockouts CAR-01..CAR-04, con neumáticos, llantas y bujes separados. Las dimensiones longitudinales se anclan al wheelbase registrado en cada ficha.
- QA verifica 12 componentes por coche (4 neumáticos, 4 llantas y 4 bujes) y la presencia del grupo WheelSet.
- Se mantiene la regla artística: inspiración de diseño alemana/americana, sin marcas ni nombres reales dentro del juego. No se han inventado fichas CAR-05..CAR-09 porque el Entregable D aún no ofrece descripciones técnicas completas para ellos.
### Mapa
- La geometría regional ya diferencia alturas, anchuras, pavimento y aceras en los seis perfiles. La escala global y conexiones siguen sin fijarse hasta resolver §21 y el atlas de mundo.
### Historia
- EV-11..EV-15 están estructurados en chapter_03_story.gd con secuencia, condiciones, escenas, objetivos, pruebas, consecuencias y diálogos principales. Se preservan indicios #3/#4, prueba #3 y transición narrativa hacia Sierra Norte.
- Todavía falta integrar escenas/cinemáticas y mecánicas runtime; el registro de contenido no se presenta como misiones terminadas.

## 2027-01-01 — Ronda 29: corrección Godot 4.8
- Tipos explícitos `float` para las coordenadas longitudinales/laterales de las ruedas en `vehicle_visual_factory.gd`, evitando el error de inferencia detectado por Godot 4.8.
- Registrado el fallo previo de validación y captura; el nuevo commit debe pasar CI antes de considerar resuelto el problema.

## 2027-01-01 — Ronda 29 (ajuste de CI)
- Sincronizada la aserción de salida del workflow Godot con el mensaje ampliado del smoke test de mundo; la prueba ya informaba éxito, pero el `grep` buscaba una cadena antigua.
- Commit `dc179e1645e7fa5e6e4fa4bf3785eb5d31da05b1`; CI de seguimiento pendiente.


## Ronda 30 — producción visual del mundo y vehículos (1 de enero de 2027)

### Mundo abierto / seis ciudades
- game/scripts/world/city_sector.gd incorpora conjuntos de hitos visuales regionales por perfil: pórtico/señal luminosa (Metrópolis), faro/contenedor (Costa Azul), depósito/tuberías (Distrito Industrial), afloramientos de roca y guardarraíl (Sierra Norte), dunas/cubierta de sombra (Valle del Desierto) y arco/fuente de piedra (Ciudad Antigua).
- Cada sector registra landmark_elements junto a edificios, ventanas, árboles, farolas y mobiliario. city_streamer.gd agrega el inventario regional y permite set_city_profile() para reconstruir la ventana activa de seis sectores al cambiar de ciudad. El cambio de perfil no establece coordenadas, distancias, fronteras ni rutas globales; §21 sigue abierto.
- El streamer expone get_active_city_id() para QA y sistemas de dirección de mundo.

### Vehículos
- vehicle_visual_factory.gd amplía CAR-01..CAR-04 con parachoques delantero/trasero, paneles de capó y zaga, techo, cristales laterales, parabrisas y luneta separados, manteniendo los rasgos canónicos ya existentes y el conjunto de 12 componentes de rueda.
- Son blockouts 3D de producción temprana, no modelos finales ni materiales/animaciones terminados. No se añadieron marcas ni nombres comerciales reales.
- CAR-05..CAR-09 siguen sin ampliarse hasta completar la revisión de sus fichas canónicas del Entregable D.

### QA y evidencia
- world_stream_smoke.gd comprueba la construcción de detalles/cristales de los cuatro coches, al menos tres elementos de hito por perfil regional, el inventario de hitos y el ciclo de cambio por las seis identidades, rechazando IDs desconocidos y restaurando Metrópolis al final.
- Godot validation run 53219319780 (#64), sobre commit 6aa273a1ba326b33227b9bc8c48be166969ee818: SUCCESS. Incluye importación, arranque y smoke test que recorre los seis perfiles y reconstruye la ventana activa.
- El run 53219237320 (#61) falló por un error real de integración: faltaba precargar CityIdentity en city_streamer.gd. Se corrigió en 6aa273a1ba326b33227b9bc8c48be166969ee818; run #64 pasó. El fallo queda documentado.
- Run 53219356750 (#65) valida la agregación de landmark_elements y la aserción adicional de inventario; estaba en curso al redactar este registro. Capturas visuales #27/#28 y validación GDExtension siguen pendientes de inspección final; no declarar captura aprobada hasta abrir el artefacto.

### Límites explícitos
- El prototipo todavía no es un mundo abierto de seis ciudades físicamente conectadas. Hay sectores repetibles, perfiles regionales y cambio programático de identidad, pero faltan atlas, red vial regional, intersecciones, hitos a escala de ciudad, barrios, interiores y transiciones de viaje reales.
- El cambio de perfil es una herramienta técnica para el futuro director del mundo, no una solución definitiva de geografía o streaming interurbano.
- No hay validación de rendimiento en el Xiaomi Mi 10T Pro ni prueba Android física. No generar APK de distribución.
- La Biblia permanece intacta; SHA 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368. Mantener main, Godot 4.8 Mobile/Vulkan y la regla de coches inspirados en diseños alemanes/americanos con identidad ficticia dentro del juego.


### Cierre de QA adicional — Ronda 30
- Godot validation #65, run 53219356750, terminó SUCCESS. El smoke test comprobó el inventario agregado de hitos y el ciclo de transición por las seis ciudades.
- Se ajustó la posición de los hitos regionales al antepatio peatonal junto a la calzada y se alterna el lado por índice de sector para mejorar su visibilidad desde la cámara y evitar repetirlos siempre en el mismo lado. Commit: ff2fcbb5b12d36f37d856c431fb4ea2fe7c2d587.
- Godot validation #67, run 53219583939, terminó SUCCESS sobre ese cambio: importación, arranque, rechazo de errores de script y smoke test de mundo/vehículos.
- Captura visual #28, run 53219356867, terminó SUCCESS y produjo artefacto 18432564141 (PNG/OGV/log). PNG inspeccionado: evidencia real del prototipo, pero sigue mostrando arquitectura y coches low-poly/proxy; no es arte final ni prueba de calidad Android. La nueva captura #30 del cambio de ubicación de hitos estaba en curso al actualizar este documento.
- GDExtension Linux continúa como validación separada; no bloquea el avance de mundo/vehículos y no se afirma integración Android.


### Ampliación de carrocería y verificación final — Ronda 30
- Se sustituyó la malla rectangular de la base de CAR-01..CAR-04 por una carcasa procedural de ocho vértices y caras trianguladas, con anchura superior y extremos afinados; conserva materiales y piezas específicas. Commit 1ad37dd3f92b91ff1dd2a7e94478dce175eaad51.
- QA ahora exige que cada vehículo use una ArrayMesh generada (una superficie), además de cristales, detalles y sus 12 piezas de rueda. Commit ed8aca39841819d1e9853b5b0541e66bd10aac24.
- Godot validation #69, run 53219725791: SUCCESS. Importación, arranque, revisión de errores y smoke test completo de mundo/vehículos aprobados.
- Captura #30 (run 53219583978, artefacto 18432129277) SUCCESS e inspeccionada: el pórtico/señal regional de Metrópolis ya se distingue junto a la calzada; la escena continúa siendo un blockout low-poly y el coche todavía muestra el estado anterior a la nueva carcasa.
- Captura #32 (run 53219725825), que incluye la nueva carcasa de vehículo, estaba en proceso al actualizar el registro; no declarar su resultado hasta inspeccionar el PNG.


### Captura posterior a la nueva carcasa — Ronda 30
- Visual Capture #32, run 53219725825, terminó SUCCESS sobre commit ed8aca39841819d1e9853b5b0541e66bd10aac24. Artefacto 18433765870 descargado e inspeccionado; PNG 1920×1080.
- La captura muestra la nueva carcasa de carrocería CAR-01 y los detalles traseros, además del pórtico luminoso regional de Metrópolis. Sigue siendo un blockout low-poly; el tráfico ambiental aún utiliza coches genéricos y la ciudad mantiene edificios de masa simple. No presentar como arte final.
- Copia de revisión visual de esta captura: NIGHTLINE_R30_captura.png. El artefacto completo de CI conserva PNG, vídeo OGV y capture.log.


## Ronda 31 — Atlas regional
- Añadidos atlas maestro Markdown y SVG esquemático de las seis ciudades.
- Añadido grafo JSON con ocho corredores bidireccionales del Volumen 6, rutas alternativas y transiciones de streaming.
- Sin coordenadas, escala global ni distancias nuevas; §21 sigue abierto. Biblia intacta.


## Ronda 31 — Atlas regional
- Atlas maestro y SVG esquemático de seis ciudades; grafo JSON de ocho corredores bidireccionales.
- Módulo Godot de lectura/validación/búsqueda BFS y QA de conectividad regional añadidos.
- Sin coordenadas, escala global ni distancias nuevas. Biblia intacta; §21 abierto.


## Ronda 32
- Director regional y navegación topológica; generador de carreteras con colisiones; controlador climático regional y ciclo horario.
- Grip meteorológico integrado en conducción y QA ampliado. Geometría de los ocho corredores aún pendiente de trazado local.
- §21 abierto; Biblia intacta.


## Seguimiento R32 — QA y continuidad (§21)

- Corregida la aserción de GitHub Actions para que busque el mensaje real del smoke test actualizado.
- Añadida cobertura de prueba para la transición coordinada de perfiles de ciudad por `WorldDirector` (Metrópolis→Sierra Norte→Metrópolis).
- Documentada la lectura exacta de §21: seis cuestiones pendientes; ninguna opción recomendada queda aprobada automáticamente.
- Commits: `9cdf7da8ed602dc537128b0495cf26d3ef35e237`, `5781e307f1ba31b3c3004fdf3359b821e1969298`. CI posterior pendiente.


## Ronda 33 — decisiones de mundo abierto

- Registrada la aprobación de §21.3: territorio ficticio inspirado en lugares reales, con libertad creativa y realismo visual.
- Registrada la aprobación de §21.4: objetivo de escala regional **120–180 km²**, condicionado a validación técnica en Godot 4.8/Android.
- Actualizado el registro complementario de decisiones y la continuidad. No se modificó la Biblia canónica ni se declaró construido el mapa completo.


## Ronda 34 — rutas por corredor y metadatos regionales

- Añadida búsqueda BFS a nivel de corredor, devolviendo ID, orientación, extremos y nombres de rutas/transiciones.
- Expuesto el plan de corredores mediante NightlineWorldDirector.
- Ampliado el smoke test para validar ruta MET→VAL, reversibilidad y rango de escala aprobado.
- Sin geometría regional 3D nueva: las carreteras completas continúan pendientes de trazado local.
- Sin coordenadas ni distancias globales inventadas; Biblia intacta. QA CI pendiente.


### Ronda 34 — verificación CI

- Godot validation run 53235602729 SUCCESS sobre commit d204cdaaf2ba10dfa7aa07a99917d309158a1184.
- Corregida una aserción de QA que confundía bidireccionalidad con obligación de elegir el mismo camino mínimo en ambos sentidos.
- Captura visual y validación GDExtension pendientes al cierre de esta actualización.


### Ronda 34 — robustez de carga del director regional

- Añadido preload explícito de world_route_graph.gd en WorldDirector para que el script cargue también en el proyecto aislado de captura, sin depender del caché global de clases.
- Motivo: capture.log de run 53235602732 reveló parse errors pese a que el artefacto visual se había generado. Nueva captura y validación pendientes.


## Ronda 35 — carreteras curvas y semilla regional

- Reemplazado el constructor de carreteras por malla ribbon curva con arcenes, líneas laterales y colisión trimesh.
- Añadidas métricas de construcción para longitud local, segmentos, mallas y colisión.
- Las ciudades ahora usan semillas procedurales diferenciadas y reproducibles por identidad regional.
- Ampliadas las pruebas para carretera recta/curva y semillas por ciudad.
- Corregido el workflow Godot para comprobar el nuevo resultado y omitir la GDExtension durante validación general; la validación nativa tiene workflow independiente.
- Godot validation R35 SUCCESS; visual capture SUCCESS, sin afirmar mejoras de arte final. GDExtension aún en curso.

## Ronda 36 — corrección del workflow GDExtension

- Diagnosticado el fallo real del run `53236317323`: la compilación nativa pasó, pero el smoke test no reconoció `NightlineNativeBridge` porque el descriptor de GDExtension no se había registrado de nuevo en Godot tras restaurarlo.
- Añadido paso explícito de importación del editor con la extensión restaurada y comprobación de errores antes del test de ciclo de vida nativo.
- Commit: `d7a4c06706283d45b3b8de74c331e8d92eab65b9`. Resultado de la nueva ejecución pendiente.

## Ronda 37 — componentes de seguridad vial procedural

- Añadida línea central discontinua con longitud de trazo y separación configurables al generador de carreteras curvas.
- Añadidos guardarraíles laterales con postes espaciados mediante MultiMesh y altura/separación configurables.
- QA ampliado para verificar marcas, barandas, postes, colisión y desactivación de componentes opcionales.
- El smoke test llegó a SUCCESS funcional, pero el workflow falló por buscar el mensaje anterior; aserción actualizada en commit `5d544b1f6867a93eea8c7bda2ea129705ca9fc54`. Nueva ejecución pendiente.

## Ronda 38 — 2027-01-01

- Integración del generador vial físico en los sectores urbanos streameados (una vía local por sector, con colisión trimesh); agregado `get_sector_road_stats()` en el streamer.
- Siluetas vehiculares CAR-01..CAR-04: espejos, manillas, pasos de rueda, fender flares y radio de rueda por modelo; raíles de techo en CAR-01 y aleta de antena en CAR-02.
- Cierre documental de runs R37: validation 53237674093 SUCCESS, visual 53237644821 SUCCESS, GDExtension 53237644896 FAILURE (registro).
- QA de mundo ampliada para vía integrada y detalles vehiculares. CI de la ronda pendiente de verificación.

## Cierre verificado R38 (1 de enero de 2027)

- Godot validation run 53239430817 (commit dc2dc4f5): SUCCESS tras corregir la inferencia de tipo de arch_z (fallo inicial 53239355941).
- Godot validation run 53239599153 (commit 6828dae9): SUCCESS.
- Visual capture run 53239430879 (dc2dc4f5): SUCCESS pero la captura evidencio la calzada ribbon invisible por winding/culling desde la camara chase.
- Visual capture run 53239599241 (6828dae9): SUCCESS; PNG inspeccionado (artefacto 18442315651): la calzada integrada ya se renderiza entre aceras en todos los sectores visibles. Sigue siendo blockout low-poly; sin arte final.
- HEAD de cierre R38: 6828dae910e61d0ab8a66437a2cd627ff72f6dee. Pendiente: GDExtension, corredores regionales continuos y prueba fisica en Xiaomi.

## Ronda 39 — 2027-01-01

- Peralte vial configurable por curvatura y chevrones de curva en el generador fisico; perfiles por ciudad en sectores.
- Vehiculos CAR-01..CAR-04: spokes de rueda, escapes dobles, placa ficticia, marcadores laterales; correa de remolque en CAR-03.
- Diagnostico GDExtension: marcadores GDEXTENSION-DIAG y exit status explicito (el editor aborta con 134 al registrar la extension restaurada).
- QA de mundo ampliada (QA-BANKED / QA-FLAT). CI de la ronda pendiente de verificacion.

## Cierre verificado R39 (1 de enero de 2027)

- Godot validation inicial 53240739692 y 53240828469: FAILURE por asercion de WheelSet en el smoke test (12 hijos exactos, luego nombre de spokes derivado de str(float)); corregido con Spokes_R_F estable y conteo >=12 en commits 47a2d9af, 66aec114, 7606b845 y bc7967f2.
- Godot validation run 53241198573 (commit bc7967f2): SUCCESS.
- Visual capture run 53241198503 (bc7967f2): SUCCESS; PNG inspeccionado (artefacto 18443135977): la calzada integrada se sigue renderizando entre aceras. El peralte y los chevrones aplican a corredores curvos QA y sectores con curva; en la recta urbana de Metropolis de la captura no se espera cambio visual apreciable. Sigue siendo blockout low-poly.
- GDExtension run 53241198576 (bc7967f2): FAILURE en el paso 9; el marcador GDEXTENSION-DIAG de inicio si llego al log y el editor aborto con exit 134 (core dumped) al registrar la extension restaurada. El marcador de status no se imprimio porque el runner ejecuta el paso con -e y la terminacion anomala corta el script; el exit 134 del ##[error] confirma el aborto. No esta validada: compilan C ABI y Linux, nunca llega al smoke test de runtime.
- HEAD de cierre funcional R39: bc7967f25f429b5f75f640b8f784b51ba838e65d (este cierre documental va encima). Pendiente: causa raiz del aborto al registrar (hipotesis: binario template_debug en editor headless), corredores regionales continuos y prueba fisica en Xiaomi.

## Ronda 40 — diagnóstico GDExtension (2 de enero de 2027)

- Auditoría del run 53237644896: compilación C ABI, compilación GDExtension Linux, comprobación de símbolos e importación sin extensión pasaron. Godot abortó (código 134) después de cargar el layout del editor con la extensión restaurada; no llegó al smoke test.
- No se atribuye causa raíz sin backtrace.
- Commit f6a8f3120706496727b74c68319812689287bdef modifica el workflow para ejecutar el registro bajo GDB, capturar backtrace de todos los hilos y conservar el diagnóstico.
- Revisión técnica: docs/REVISION_TECNICA_RONDA40.md.
- Estado: cambio diagnóstico publicado; resultado de nueva ejecución pendiente. GDExtension sigue NO VALIDADA.
- Biblia intacta; rama main; sin APK; sin prueba física Android.

## Cierre verificado R40 — GDExtension Linux (2 de enero de 2027)

- El commit f6a8f3120706496727b74c68319812689287bdef activó el registro de la extensión bajo GDB.
- Workflow run 53244347032: SUCCESS; job linux-gdextension 164886720829: SUCCESS.
- Pasos 5–6: C ABI y GDExtension Linux compiladas correctamente.
- Paso 8: importación inicial y carga de extensión completadas.
- Paso 9: registro del descriptor restaurado completado bajo GDB; gdb exit status=0, sin marcador SIGABRT.
- Paso 10: smoke test de runtime SUCCESS: se crearon y liberaron 64 instancias de NightlineNativeBridge; C ABI version=1.
- Artefacto de logs: nightline-gdextension-validation-logs, ID 18443024975.
- Resultado: GDExtension Linux queda VALIDADA para compilación, registro y ciclo de vida básico en Godot 4.8. No demuestra todavía exportación Android ARM64 ni integración de sistemas de juego más allá del puente nativo y ABI.
- No se ha identificado la causa raíz histórica del aborto anterior; el nuevo run completó bajo GDB. No afirmar que GDB por sí mismo sea la causa de la corrección.
- Biblia intacta; sin APK; sin prueba física Android.

## Ronda 41 — continuidad de juntas viales (2 de enero de 2027)

- city_sector.gd expone ancho y límites longitudinales locales de la calzada.
- city_streamer.gd incorpora get_road_continuity_stats(): mide pares consecutivos, separación entre extremos y discrepancias de ancho.
- world_stream_smoke.gd exige 6 sectores con vía, 5 juntas, separación máxima <= 0.01 m y cero diferencias de ancho.
- Commits: fde807e2 (metadatos), c40b9b76 (métrica), 628e7cd4 (QA).
- Revisión: docs/REVISION_TECNICA_RONDA41.md.
- CI de R41 aún en curso al cierre documental; no declarar validación hasta revisar los runs.
- Alcance limitado a continuidad entre sectores consecutivos del streamer local; no son los ocho corredores interurbanos.
- Biblia intacta; main; sin APK ni validación física Android.

### Corrección de CI R41

- Run 53298887820: el smoke test ejecutó todos los chequeos y emitió el nuevo mensaje de éxito, incluida la continuidad de juntas. El job terminó FAILURE únicamente porque godot-validation.yml aún buscaba el mensaje anterior.
- Workflow corregido en commit a0f5bf8121e45a1aa3935ccb10ca0aafa3c93db8 para exigir el nuevo mensaje.
- La validación corregida debe confirmarse en un run posterior; no marcar R41 aprobada todavía.


## Cierre verificado R41 — 2027-01-02

- Godot validation run 53298949301 SUCCESS: importación, arranque de escena y smoke test de streaming/juntas viales.
- Corregida la aserción obsoleta del workflow en commit a0f5bf8121e45a1aa3935ccb10ca0aafa3c93db8; el run posterior confirmó el mensaje actualizado.
- Visual capture runs 53298878685 y 53298887843 SUCCESS; artefacto 18465389058 inspeccionado. La escena sigue siendo blockout low-poly, sin acabado final.
- GDExtension runs 53298878696 y 53298887858 aún IN_PROGRESS al último chequeo.
- Auditoría de SConstruct/workflow confirma que el target automatizado actual es Linux x86_64; Android ARM64 requiere un target y validación independientes.
- La prueba cubre juntas locales de sectores, no los ocho corredores regionales.


## Ronda 42 — 2027-01-02

- Añadido job de compilación GDExtension Android ARM64 con NDK 28.1.13356709, API 24 y variantes debug/release.
- El job compila el core C++ con CMake para arm64-v8a, enlaza con SCons y verifica arquitectura ELF AArch64.
- Registradas las dos bibliotecas Android ARM64 en game/nightline.gdextension.
- CI run 53299363359 pendiente de resultado; la compilación y el runtime Android no se declaran validados.


### Corrección CI Android R42

- Evitada la instalación automática del paquete SDK obsoleto `tools` configurando `packages: ''` en setup-android (commit fca444229b8b81b369adf88a0d5f0d366aef18a1). La instalación explícita del NDK queda separada.


### Corrección adicional CI Android R42

- Eliminada la acción setup-android que intentaba instalar el paquete `tools`; ahora el job localiza el SDK preinstalado y usa sdkmanager directamente. Commit 901b9e420324fa588429eb68d2e2d64fe2e99379.


### Cierre de GDExtension Linux R41

- Runs 53298878696 y 53298887858 SUCCESS: compilación, registro con Godot 4.8 y ciclo de vida básico del puente nativo.
- La validación se limita a Linux x86_64; Android ARM64 sigue pendiente.


### R42 — corrección de licencias NDK

- Corregida la tubería `yes | sdkmanager --licenses` para evitar fallo falso por SIGPIPE bajo pipefail; commit ad9aed17fb8684be285fd3cabca049fa0263b13a.


### R42 — CI actual

- Run 53299623752 iniciado con la corrección de licencias; jobs Linux y Android ARM64 en curso al último chequeo. Sin resultado de compilación confirmado.


### Corrección C++ para Android ARM64 — R42

- Movidos helpers C++ de conversión/validación de tráfico fuera de `extern "C"` tras detectar Clang `-Wreturn-type-c-linkage` en compilación Android NDK. La API C pública permanece igual. Commit 4992ec711a93b81f75a536a8011de29bf7b737ad.


### CI R42

- Las pruebas de todos los módulos C++ pasaron en Debug y Release (run 53299753831). El pipeline GDExtension Linux/Android (run 53299753909) seguía ejecutándose al último chequeo.


## Ronda 43 — 2027-01-02

- Añadidas bandas de fachada, balcones/barandillas para perfiles costero e histórico y tuberías de fachada para perfil industrial mediante MultiMesh.
- Añadidos tests que verifican la presencia de detalles arquitectónicos por ciudad.
- CI R43 pendiente de ejecución/resultado; no se afirma todavía una mejora visual comprobada.


### Corrección CI R43

- Actualizada la aserción del workflow Godot para reconocer el nuevo mensaje de éxito del test de detalles de fachada (commit 0407ad69bd374455adf7f2ce49c2af1417f69ec1).


### Validación R43

- Godot validation run 53300209360 SUCCESS; test de streaming y detalles arquitectónicos por ciudad aprobado.
- Captura visual y GDExtension Android siguen pendientes de resultados/inspección.


## Ronda 44 — inventario verificable de fachadas (2 de enero de 2027)

- `city_sector.gd` expone en `get_visual_stats()` los contadores `facade_band_instances`, `balcony_instances` e `industrial_pipe_instances`.
- `world_stream_smoke.gd` amplía la auditoría a las seis identidades urbanas: bandas en Metrópolis, Sierra Norte y Valle del Desierto; balcones en Costa Azul y Ciudad Antigua; tuberías en Distrito Industrial. Se comprueba que el contador coincide con las instancias reales del MultiMesh.
- Workflow Godot actualizado para exigir el nuevo mensaje de seis ciudades. CI posterior a estos commits pendiente de resultado.
- Captura R43 inspeccionada (artefacto 18465574868): sigue siendo un blockout low-poly con niebla; no se considera arte final ni se declara una mejora visual suficiente.
- La GDExtension Android ARM64 aún no tiene confirmación final de SCons/ELF; no confundir compilación del core C++ con extensión Android lista.


### R44 — corrección de contadores

- La primera validación `53300543529` detectó referencias fuera de alcance a arrays locales; corregido en `6c9c85a2fd09096cd03b6fb6bdfc6980d1d83510` con contadores persistentes del sector. CI posterior pendiente.


## Ronda 45 — perfiles y landmarks

- Se añadió el contador de barandillas y QA para comprobar su correspondencia exacta con las losas de balcón.
- Se añadió comprobación de altura máxima de edificios dentro de los rangos del perfil de cada ciudad.
- Se añadieron pruebas de los landmarks urbanos canónicos de las seis ciudades.
- R44 Godot CI `53300591126`: SUCCESS. R45 CI posterior al último commit: pendiente.
- Captura `53300591130` inspeccionada: prototipo low-poly; no representa el acabado final.


## Ronda 46 — terreno procedural y ajuste de carretera

- Nuevo `game/scripts/world/terrain_sector.gd` con malla de relieve y colisión trimesh, perfilada por ciudad y continua a través de los límites longitudinales de sector.
- Integración en `city_sector.gd`: nueve muestras de elevación para la carretera ribbon, aceras/cordones y bases de edificios ajustadas a la topografía.
- Smoke test ampliado a terreno/colisión en las seis identidades y relieve de Sierra Norte; CI Godot actualizado.
- Validación R46 pendiente. No se declara mapa regional ni red de ocho carreteras finalizada.

- Constructor reutilizable `regional_corridor.gd` para carreteras interurbanas curvas con colisión y elementos de seguridad; QA sintético incorporado.
- Normales del terreno derivadas de la pendiente y props/landmarks ajustados a elevación.

- Incorporados objetivos provisionales de tiempo/longitud para los ocho corredores, derivados de la Biblia maestra y comprobados contra el grafo topológico.

- Ajustados los normales de la malla ribbon de carretera a la pendiente local para evitar iluminación plana en subidas, bajadas y peraltes.

- Afinados los perfiles topográficos: Sierra Norte incorpora crestas y valles más marcados; Valle del Desierto añade ondulación de dunas; Costa Azul incorpora una caída costera gradual en el flanco exterior. Las seis ciudades conservan continuidad determinista entre sectores.

- Corregida la elevación de tuberías y carteles del Distrito Industrial para que partan de la cota real de cada edificio.
- Nueva validación Godot R46 en cola: run `53301736968` sobre commit `4cf25cf7`; comprobar también los cambios posteriores de tipado/relieve antes de cerrar la ronda.


## R46 — robustez de geometría regional
- Se añadió validación de puntos finitos y separación mínima de 1 cm entre puntos consecutivos del constructor de corredores regionales.
- Se añadió prueba negativa para puntos duplicados en `world_stream_smoke.gd`.
- Commits: `406e62897aa796c2169852e36a055e4a90fdb386`, `8e7eefc0d523e9e5275f094e995f045d9f588326`.


## 2027-01-02 — Ronda 47: continuidad de relieve a ancho completo

- Ampliado `NightlineCityStreamer.get_road_continuity_stats()`: además de comprobar la cota del eje de carretera, compara nueve muestras transversales de terreno en cada junta entre sectores consecutivos.
- Nuevas métricas: `terrain_edge_samples`, `terrain_edge_mismatches` y `max_terrain_edge_gap_m`.
- El smoke test exige 45 muestras (9 × 5 juntas), cero desajustes y tolerancia máxima de 0,01 m. Esto verifica continuidad matemática del perfil procedural en los bordes de sector; no acredita todavía continuidad entre regiones/ciudades distintas.
- Cambios de código: `1e72332f8c1f23e3f9db9d42db0fd029d140a033` y `969c0067e8e0c2778dbdf4373278190f5ecaad76`.
- CI de esta ampliación pendiente de resultado. No se declara mapa completo ni se asignan coordenadas globales a las seis ciudades.

- Refuerzo adicional de trazabilidad en `world_stream_smoke.gd`: para los ocho corredores, compara también los nombres de ruta principal/alternativa con el grafo y recalcula los rangos de longitud con la fórmula declarada (tiempo × velocidad arcade asumida / 3600). Tolerancia numérica: 0,02 km. No transforma estos rangos provisionales en distancias reales.
- Commit de QA adicional: `ce656128b0f7c637122abe2906b90de98b97d247`.


## Ronda 48 — perfiles regionales, biomas y estructuras de corredor

- `terrain_sector.gd`: se separó el cálculo de altura por perfil de ciudad y se añadió mezcla suave `smoothstep` entre dos perfiles, con transición de color por vértice y colisión generada desde la misma malla. Las fracciones de transición de los ocho corredores son guías provisionales, no posiciones globales.
- Nuevo `corridor_structure.gd`: geometría reutilizable de puente (tablero, parapetos y apoyos) y túnel (paredes, cubierta y portales alineados con la tangente). La superficie de carretera y su colisión continúan en `physical_corridor.gd`.
- `regional_corridor.gd`: integración opcional de una estructura por trazado espacial autorizado; al reconstruir elimina el elemento anterior. Un corredor no se construye sin puntos espaciales válidos.
- `corridor_design_targets.json` versión 2: los ocho corredores tienen perfiles de bioma de origen/destino, mezcla smoothstep, ventana fraccional provisional y tipo de estructura principal. RTE-04 conserva un segundo túnel de roca como requisito pendiente de subtrazado espacial; no se ha fingido que el puente y túnel estén ubicados.
- `world_stream_smoke.gd`: QA para endpoints y punto medio de mezcla, carretera regional con puente, carretera regional con túnel y consistencia de metadatos de los ocho corredores.
- CI de R48 está pendiente; los commits recientes han generado runs queued. No declarar aprobado hasta que Godot 4.8 complete.
- No se han asignado coordenadas globales ni se ha afirmado que los ocho corredores físicos estén terminados. No modificar Biblia ni generar APK.

- Ajuste final R48: la función de altura usa exactamente la misma dirección de mezcla que la interpolación de color; se retiró una variable de perfil que quedó sin uso. Commit: `23c99d219ccbc0beaa41287b65c82db38c4abc2e`.
- Últimos runs visibles de R48: Godot `53302561593`, GDExtension `53302561610`, captura `53302561700`; los tres seguían `queued` en la última consulta. No hay validación CI final disponible todavía.


## Ronda 49 — subtrazados espaciales locales y QA vial (2 de enero de 2027)

- Nuevo `game/scripts/world/corridor_spatial_profiles.gd`: ocho trazados 3D explícitos con puntos de control en marcos locales independientes, longitudes aproximadas de 3.3–5.8 km y perfiles de ascenso/descenso/curva por corredor. Son geometría de diseño local provisional; no son coordenadas mundiales ni colocación final de ciudades.
- `regional_corridor.gd` carga los perfiles por ID, construye la carretera con colisión y limita el tramo de estructura a fracciones del recorrido, en lugar de cubrir el corredor entero. Registra longitud, pendiente máxima y métricas de estructura.
- RTE-01, RTE-02, RTE-03, RTE-04, RTE-05 y RTE-08 tienen subtramos locales de túnel/puente; RTE-06 y RTE-07 mantienen pasos naturales sin estructura artificial. RTE-04 conserva el túnel secundario de roca pendiente de autoría espacial.
- `corridor_structure.gd`: túnel con jambas y dintel abiertos, paredes/cubierta con colisión; apoyos de puente con colisión. La carretera aporta la colisión principal.
- `physical_corridor.gd` expone ángulo máximo de peralte medido por la geometría generada. QA revisa los ocho trazados: carretera y colisión, pendiente máxima de 12%, peralte máximo de 20°, subtramo estructural y envolvente de gálibo de 4.5 m frente a altura configurada de túnel de 6 m.
- El chequeo de gálibo es una envolvente geométrica automatizada, no una validación con modelos físicos finales de los 80–120 vehículos. No se ha demostrado todavía que cada vehículo del juego pase sin contacto.
- `corridor_design_targets.json` versión 3 referencia los subtrazados locales y advierte que no son coordenadas globales, distancias finales ni posiciones definitivas.
- CI R48 estaba queued en la última consulta; R49 requiere nueva ejecución y logs. No marcar como validado hasta comprobar el resultado.
- Biblia intacta, rama `main`, sin APK de distribución. La ubicación mundial definitiva depende de aprobar la distribución global de las seis ciudades.


### Addendum R49 — mediciones sobre carretera horneada y ventanas de bioma

- La pendiente máxima se mide ahora sobre las muestras horneadas de la carretera (no solo entre puntos de control). La prueba compara la longitud geométrica local con la banda provisional de cada corredor.
- Los ocho perfiles incorporan fracciones de transición de bioma; `regional_corridor.gd` las expone también como distancias acumuladas locales para enlazarlas con el streaming de terreno. La aplicación final a sectores del mundo sigue pendiente de la transformación al marco global.
- El generador expone el ángulo máximo de peralte calculado por curvatura; el QA exige <=20°. La pendiente máxima permitida por el smoke test es 12%.
- Últimos runs R49 sobre commit `2afc2df321e8d7445e0227d197e257f7206555f5`: Godot `53303066262`, GDExtension `53303066280`, captura visual `53303066261`. En la consulta, los tres estaban `queued`; no declarar validación hasta revisar los resultados.


## Ronda 50 — atlas geográfico global y mapas urbanos (2 de enero de 2027)

- Añadido `docs/ATLAS_GEOGRAFICO_R50.svg`: mapa de diseño regional de 13,5 × 11,5 km (155,25 km²), que conserva la distribución relativa del Atlas Maestro original y muestra las seis ciudades, ocho corredores principales y sus alternativas.
- Añadido `docs/ATLAS_CIUDADES_R50.svg`: seis mapas urbanos esquemáticos con los puntos de interés que ya estaban documentados; no se inventan nuevos nombres de barrios.
- Añadidos `game/data/world/world_geography_layout.json` y `city_district_layouts.json`: marco global, anclas de ciudad, alineaciones principales/alternativas, biomas y puntos urbanos relativos.
- RTE-04 incorpora un segundo subtramo espacial de túnel de roca (0,72–0,88), además del viaducto principal (0,48–0,61); `regional_corridor.gd` admite una estructura secundaria secuencial y expone sus métricas.
- Corregido el tipado de vectores en `corridor_structure.gd` tras inspeccionar el fallo de Godot R49 run 53303066262. Commit de corrección: `9779db3bfc804b115832f29fa219d437852f011d`.
- `world_stream_smoke.gd` amplía QA de estructura secundaria y del mapa global: área dentro de 120–180 km², seis anclas, ocho rutas, endpoints y alternativas.
- Estado: atlas y datos de diseño publicados; la transformación de perfiles locales al marco global, la geometría urbana completa, la validación de vehículos y Android físico siguen pendientes. No declarar el mundo jugable terminado.
- Biblia intacta, trabajo en `main`, sin APK de distribución.

### Addendum R50 — relieve y redes urbanas

- El marco global se corrigió a orientación norte-arriba para respetar el atlas: Sierra Norte norte, Costa Azul oeste, Distrito Industrial suroeste, Metrópolis central, Valle del Desierto este y Ciudad Antigua sureste.
- Se añadieron seis envolventes de relieve (cuenca urbana, costa/acantilados, llanura industrial, cordón montañoso, meseta/cañones y valle histórico) con bandas de elevación de diseño.
- Los seis planos urbanos ahora contienen redes esquemáticas de calles con superficie/tipo y POI documentados; no se consideran mallas 3D ni calles jugables hasta implementarlas y probarlas.
- Los perfiles regionales principales se registran en el marco global y comparten cotas de ciudad. Las alineaciones alternativas siguen solo como trazas documentadas.


## R50 — consolidación cartográfica y auditoría de continuidad (2 de enero de 2027)
- Se añadió un corte consolidado de continuidad con enlaces e inserciones visuales a los mapas global y urbano R50 y al Atlas Maestro original.
- Se documentaron los seis nodos, ocho corredores con sus extremos, 6 envolventes de relieve, 35 POI y 31 trazas urbanas.
- Se aclaró la diferencia entre layout geográfico, perfil registrado, constructor físico y mundo realmente recorrible.
- Se registró el HEAD auditado `e02c04e40b559aacda61535ae6514af19163ede6` y se corrigió la interpretación del estado de CI: Pages SUCCESS no valida Godot; workflows Godot/GDExtension/captura estaban queued en el HEAD anterior.
- Se incorporó una lista explícita de pendientes y un protocolo de arranque para evitar pérdida de mapas, decisiones y trabajo entre chats.
- La Biblia permanece intacta.


## 2027-01-02 — Ronda 51

- Corregida la indentación de la validación de puntos de calles urbanas en world_stream_smoke.gd (commit ed6fccc6e54955b97e962dc2f41d756b88f6e031).
- Actualizada la aserción de QA del grafo para comprobar la referencia geográfica aprobada game/data/world/world_geography_layout.json, en lugar de exigir que no exista, coherente con el layout R50 (commit 0d666a55b0718485476223a922d782e5d4cdfc31).
- docs/DECISIONES.md refleja las aprobaciones expresas de §21.4, §21.5 y §21.6; la Biblia maestra permanece intacta (commit dedef351a5f03b7e88e837a71d29a59442b172f1).
- Godot #207 y GDExtension #176 están pendientes; no se marca la ronda como validada.

- Godot #209 `53311775191` SUCCESS tras corregir la pendiente del probe sintético y sincronizar el grep del workflow (commits `57f3c941d16ef4b2804214d1f4a1ed3c91fc04c6`, `76ac27950f6658ed09cf590efab72d4e09da5f47`).
- Captura #160 `53311707200` SUCCESS; artefacto `18471521723` inspeccionado: blockout visual, no arte final. GDExtension #177 pendiente.
