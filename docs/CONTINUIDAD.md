# NIGHTLINE: STREET PURSUIT — Registro de continuidad

Documento acumulativo y punto de reanudación. La Biblia maestra conserva la autoridad y no se reemplaza por este resumen.

## Reglas permanentes

- Fuente canónica: docs/Biblia del juego.txt. No modificarla al registrar avances.
- Trabajar en main; no crear ramas.
- Mantener IDs CHAR, CAR, LOC, CH, EV, SC, DIA, SYS y ART estables.
- No inventar datos o decisiones que la Biblia deje pendientes.
- Distinguir documentado, implementado, probado, parcial e integrado.
- No generar APK/builds de distribución sin autorización.
- Motor principal aprobado: Godot 4.8 para Android; renderer Mobile/Vulkan en evaluación.
- Unreal Engine 5 queda en pausa como alternativa futura; conservar sus avances y documentación.
- El núcleo C++20 debe permanecer portable y separado del motor.
- No afirmar integración Godot/C++ hasta que exista y se pruebe GDExtension/frontera Android.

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
- Añadido núcleo C++20 core/save: tres ranuras, CRC32, escritura temporal, espejos, recuperación, migrador delegado y ajustes separados.
- Pruebas locales Debug/Release aprobadas.
- Workflow APK cambiado a manual para evitar builds automáticos por push.
- Pendiente: durabilidad de plataforma, integración de motor y QA Android.

### Ronda 05 — recuperación de respaldo
- Corregido load() para no reportar recuperación si falla restaurar el respaldo.
- Añadida prueba de fallo inducido del temporal de restauración.
- CI run 53168904647: Debug y Release success.

### Ronda 06 — persistencia de migración
- Corregido load() para no declarar migración completada si no se persiste el esquema nuevo.
- Añadida prueba de recarga con instancia sin migrador.
- CI run 53168987049: Debug y Release success.

### Ronda 07 — SYS-02, SYS-03 y ampliación de SYS-07
- Añadidos módulos C++20 core/traffic y core/police, cada uno con biblioteca, API y pruebas independientes.
- SYS-02 cubre capacidad 12–22, umbrales de aparición 90/160 m, protección conservadora del semiplano frontal, señalización previa, cues de cruce y bloqueo de frenazo brusco en curva ciega durante carrera.
- SYS-03 cubre tabla Heat 1–5, fases persecución/búsqueda/enfriamiento, enfriamiento ×1,8 en escondites, acceso al taller, anti-spawn 220 m, bloqueo con hueco señalizado y condición de arresto.
- SYS-07 añade caso de archivo truncado y corrupción simultánea de .bak, espejo por ranura y espejo global.
- Pruebas locales: SYS-02 Debug/Release 1/1; SYS-03 Debug/Release 1/1. Prueba ampliada SYS-07 aprobada en CI remoto.
- Workflow ampliado a tres módulos × Debug/Release; run 53169563484 completado con los seis jobs en success.
- Ningún módulo está integrado todavía en motor ni probado en Android físico.

### Ronda 08 — build unificado y robustez de tráfico
- Añadido core/CMakeLists.txt, que compone save, traffic y police en un único build CMake.
- CI run 53169782147: build unificado Debug y Release aprobados.
- SYS-02 ahora reutiliza slots desactivados y rechaza posiciones/vectores no finitos; se añade test de que el contenedor no crece al reciclar.
- Pruebas locales integradas: Debug 3/3 y Release 3/3.
- CI run 53169902379 falló en ambos modos por un guard NaN ausente en el archivo remoto; corregido en 1ca426c.
- CI run 53170009629 finalizó con Debug y Release success. El fallo queda registrado, no ocultado.

### Ronda 09 — cambio de dirección tecnológica a Unity
- Decisión explícita del responsable: enfocar el desarrollo Android en Unity 6.7 LTS + URP; dejar Unreal Engine 5 pausado como última alternativa, sin borrar sus avances.
- La documentación de producción se actualiza para que Unity sea el motor principal y el núcleo C++20 siga siendo independiente del motor.
- Añadida la arquitectura inicial Unity/Android: renderizado escalable, construcción de mundo abierto por sectores, materiales PBR, iluminación nocturna, reflejos por niveles de compatibilidad, lluvia/efectos y plan de validación.
- No se ha creado todavía un proyecto Unity, no hay adaptadores C#/C++ implementados y no se ha ejecutado el Editor, una compilación Unity ni una prueba Android.
- No se modificó la Biblia ni se resolvió ninguna de las 16 decisiones de §21.
- No se generó APK ni se inició el workflow manual de APK.

### Ronda 10 — registro automático de diagnóstico
- Añadido `Unity/Assets/Scripts/Diagnostics/NightlineLogBootstrap.cs`, inicializado antes de la primera escena.
- El componente crea un archivo local por sesión bajo `Application.persistentDataPath/NIGHTLINE_Logs/`.
- Captura Log/Warning/Error/Assert/Exception, stack traces, inicio/cierre normal y pausa/reanudación; incluye contexto técnico de dispositivo.
- Logs segmentados en partes de hasta 5 MiB; no se transmiten por red.
- Documentados límites: no garantiza captura de crashes nativos/forzados y aún no existe pantalla de exportación.
- No existe proyecto Unity compilable todavía; el código no ha sido probado en Editor ni Android. No se afirma que el logger esté validado.
- Biblia intacta; sin APK ni build de distribución.

## Próximos pasos

1. Revisar el plan de arquitectura Unity/Android y sus riesgos antes de crear el proyecto.
2. Preparar un prototipo técnico pequeño de una escena nocturna representativa: calle, coche, faros, materiales, reflejos y lluvia; no crear aún las seis ciudades completas.
3. Definir y medir perfiles gráficos en Android real antes de fijar especificaciones mínimas o presupuestos definitivos.
4. Diseñar la interoperabilidad C#/C++ para SYS-02, SYS-03 y SYS-07 sin acoplar el núcleo al motor.
5. Recuperar fuentes originales SYS-01/08; no reemplazarlos con implementaciones especulativas.
6. Continuar el desarrollo paralelo de sistemas respetando la Biblia.


### Ronda 11 — diagnóstico y auditoría SYS-04/SYS-05 (1 de enero de 2027)
- Corregida la retención de logs: ahora agrupa por sesión y conserva las 10 sesiones más recientes completas, incluidas todas sus partes.
- Añadido `NightlineLogCatalog` como API local de solo lectura para listar archivos recientes y leer un log seleccionado con validación de ruta.
- La pantalla de Diagnóstico, exportación y compartir mediante mecanismo Android seguro siguen pendientes.
- Auditoría de Biblia: SYS-04 define cuatro ajustes guardados (Calle/Drift/Agarre/Recta), mientras SYS-05 define hasta tres configuraciones (Carrera/Drift/Persecución). La diferencia queda registrada; no se decide ni se implementa una equivalencia.
- No hay proyecto Unity compilable, pruebas de Editor/Android ni APK. Biblia intacta; §21 sigue abierto.


### Ronda 12 — contratos y trazabilidad paralela (1 de enero de 2027)
- Limitada la lectura de logs a 512 KiB por defecto y 5 MiB máximo explícito para evitar lecturas sin cota.
- Añadido docs/CONTRATO_INTEROP_UNITY_CPP.md: propuesta de frontera C ABI/P/Invoke, ownership de memoria, códigos de error y responsabilidades SYS-02/03/07.
- Añadido docs/SYS-07_AUTOSAVE_CONTRACT.md: mapa de los cinco grupos de disparadores canónicos y restricciones de guardado manual.
- Añadido docs/SYS-01_TRAZABILIDAD_CONDUCCION.md: matriz de requisitos de conducción con coeficientes y umbrales de la Biblia.
- Ningún bridge, autosave Unity o modelo físico se declara implementado. Biblia intacta; sin APK ni pruebas Android.

### Ronda 13 — endurecimiento y trabajo paralelo (1 de enero de 2027)

- Diagnóstico: límite de 64 Ki caracteres por registro para que un mensaje anormal no exceda 5 MiB por parte; catálogo de logs con lectura estrictamente acotada incluso si el archivo activo crece durante la apertura.
- SYS-03: rechazo de NaN/infinito en distancia de spawn y muestras temporales/de velocidad; añadidas pruebas correspondientes.
- Auditoría: SYS-02 sigue siendo un conjunto de reglas de spawn/cues, no IA de tráfico; SYS-03 sigue sin IA espacial; SYS-07 sigue sin sincronización durable Android y sin autosave conectado.
- Añadidos docs/REVISION_TECNICA_RONDA13.md y docs/ESCENA_VERTICAL_UNITY.md.
- El módulo Android del árbol es un prototipo heredado WebView/HTML; no sustituye Unity ni el producto nativo final.
- CI C++ pendiente de resultado; no se ejecutó Unity Editor ni Android físico. Sin APK. Biblia intacta.

### Verificación final de Ronda 13

- GitHub Actions run 53174861323: jobs Debug y Release SUCCESS; workflow compila y ejecuta pruebas CTest de SYS-02, SYS-03 y SYS-07.
- Esta aprobación solo cubre el núcleo C++ portable. Unity, Android físico, plugin nativo y APK siguen sin compilarse ni probarse.

### Ronda 14 — SYS-07, SYS-08 e interoperabilidad (1 de enero de 2027)

- SYS-07: rechazo de ranuras fuera de 1–3, validación de límites de strings/colecciones/mapas, validación del estado producido por migración y límite de ajustes globales. Pruebas añadidas para ranuras inválidas, payload excesivo, migración no disponible sin modificar el esquema antiguo y recuperación por CRC.
- CI run 53175708554: Debug SUCCESS y Release SUCCESS. La primera ejecución 53175592566 falló por helper validSlot sin uso; se corrigió y el seguimiento pasó.
- SYS-08: docs/SYS-08_HUD_INPUT_TRAZABILIDAD.md recoge HUD, tres modos táctiles, editor de layout, accesibilidad y mando Bluetooth pendiente §21.
- Interop: contrato ampliado con estructuras reales y límites de marshalling; no existe ABI, plugin ni P/Invoke.
- El árbol no contiene fuentes históricos identificables de SYS-01 VehicleCore ni SYS-08/09; se mantienen requisitos y matrices sin inventar código perdido.
- Sin Unity build, sin Android físico, sin APK. Biblia intacta.

### Verificación final SYS-07 — Ronda 14

- Run 53175862030, commit 357d3f253afd61054f8c32e9e6b1d90cf2055a9a: Debug SUCCESS y Release SUCCESS.
- Casos añadidos: migrador adverso que excede 16 MiB (el original sigue legible por esquema antiguo) y corrupción de un byte con recuperación CRC desde .bak.
- No confundir con durabilidad Android: todavía no hay fsync nativo ni prueba de corte de energía.

### SYS-01 — QA de conducción

- Añadido docs/SYS-01_PLAN_PRUEBAS_CONDUCCION.md: matriz de casos por superficie/tracción, drift, nitro, térmica, colisión y recuperación, todo trazado a Biblia.
- No reconstruye VehicleCore ni define parámetros internos ausentes.

### Ronda 15 — fachada C ABI experimental SYS-03 (1 de enero de 2027)

- Añadido `core/interop/` como módulo CMake portable que depende de `nightline_police` y `nightline_traffic`, sin incluir Unity/JNI.
- Añadida interfaz C `NightlineInterop.h`, implementación `NightlineInterop.cpp` y pruebas `NightlineInteropTests.cpp`.
- SYS-03 puede crearse/destruirse mediante handle opaco, recibir situación y devolver fase/cooldown/taller/arresto; la resolución de arresto devuelve importes y Heat resultante. SYS-02 expone creación, validación de spawn, alta/baja, directivas y conteo activo.
- DTOs versionados por tamaño, enteros de ancho fijo, booleanos uint8, textos UTF-8 con longitud y validación. Excepciones atrapadas en la frontera.
- Primer CI de SYS-03 run `53176284133`: Debug/Release SUCCESS. La extensión SYS-02 falló en `53176699520` por include path no heredado; se corrigió enlazando `nightline_traffic`. CI run `53176762180`: Debug y Release SUCCESS; configure, build y CTest completados.
- Es una fachada experimental parcial, no ABI final ni plugin integrado. No hay P/Invoke, Unity, NDK/arm64 ni prueba Android.
- Pendiente: revisar estabilidad de ABI, añadir SYS-02, diseñar transferencia completa SYS-07, resolver threading/error diagnostics, probar C# y Android.
- Biblia intacta; no se generó APK ni se ejecutó Unity.


### Verificación C11 de la ABI — Ronda 15

- Añadido `core/interop/tests/CAbiHeaderSmoke.c` y habilitado C + C++ en `core/CMakeLists.txt` para comprobar que el encabezado público es consumible como C11.
- CI run `53176928250`: Debug y Release SUCCESS; configure, build y CTest completados en ambas configuraciones, incluyendo el objeto de smoke C11.
- No representa carga dinámica, P/Invoke ni ABI Android validada.


### Ronda 16 — auditoría completa y evidencia de Godot (1 de enero de 2027)

- Verificado el árbol de `main` y las ramas reales. HEAD main `c71b390923dae92943cf9cba010ce3ce5777f9c1`; Biblia SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`, sin cambios.
- CI C++ run `53176928250` (#31): Debug y Release SUCCESS para el núcleo portable y fachada experimental; no cubre Unity ni Android físico.
- Detectada rama experimental `godot-proof` con 12 commits y Godot 4.8. Runs #1–#9 fallaron; #10–#12 SUCCESS. Run #12 `53190116279` produjo APK Debug firmado (~53 MiB) y artefacto `nightline-godot-proof` (55,036,280 bytes, vence 2027-04-01).
- La prueba demuestra exportación Android en GitHub Actions, no instalación/arranque en teléfono ni gameplay. No hubo dispositivo ADB; el prototipo solo desplaza escena/coche automáticamente, sin control de jugador ni sistemas conectados.
- Godot queda como prueba de viabilidad; Unity 6.7 LTS + URP sigue siendo la dirección aprobada. No se fusiona ni cambia el motor por inferencia.
- `ci-diag` recibe force-push de cada run y conserva solo el diagnóstico más reciente; los artefactos Actions deben usarse como evidencia por ejecución.
- Confirmado que aún no existe proyecto Unity ejecutable ni P/Invoke. Logger no compilado. SYS-07 C ABI/durabilidad y fuentes históricos SYS-01/08/09 siguen pendientes. SYS-04/SYS-05 continúa sin resolver.
- Detalle: `docs/REVISION_TECNICA_RONDA16.md`. Biblia intacta; §21 permanece abierto; sin APK de distribución generado en esta ronda.


### Ronda 17 — cambio explícito de motor y conducción inicial (1 de enero de 2027)

- El responsable decidió: “Entonces lo vamos a hacer con eso”. Godot 4.8 queda aprobado como motor principal de NIGHTLINE. Unity 6.7 + URP queda como dirección histórica; UE5 continúa pausado.
- Se trasladó la base del proyecto Godot desde el laboratorio `godot-proof` al árbol de producción `main`, sin fusionar la rama experimental ni reescribir el historial.
- `game/project.godot` usa Mobile/Vulkan. Se añadieron escena principal, icono y preset Android.
- `game/scripts/main.gd` ya no mueve el coche automáticamente: incluye conducción arcade provisional, reversa, freno, drift/freno de mano, dirección, cámara chase, HUD, controles táctiles, faros y marcas de carril.
- La física provisional no reemplaza SYS-01; los fuentes originales siguen pendientes de recuperación.
- Workflow de validación headless creado en `.github/workflows/godot-validation.yml`; no genera APK automáticamente. Debe confirmarse el resultado del run.
- No se modificó la Biblia. SHA verificado: `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`. Las 16 decisiones §21 siguen abiertas.
- No se ha probado todavía en un dispositivo Android físico. No declarar jugabilidad validada, calidad final ni rendimiento medido.


## Ronda 18 — logger Godot y transición de motor

- Godot 4.8 queda como motor principal de producción; Unity 6.7 + URP queda como histórico y UE5 sigue pausado.
- Actualizados README, INICIO_NUEVO_CHAT y ESTADO_ACTUAL para retirar instrucciones contradictorias de Unity.
- Añadido `game/scripts/diagnostics/nightline_session_log.gd` como Autoload `NightlineLog`: registro local por sesión, datos técnicos básicos, pausa/reanudación y cierre.
- La escena de conducción registra el arranque y la inicialización de entradas.
- Informe: `docs/REVISION_TECNICA_RONDA18.md`.
- CI de logger pendiente de confirmación; el run anterior `53205400692` validó el estado previo de la escena, no estos cambios de diagnóstico.
- Logger sin envío de datos; no captura crashes nativos ni errores internos que no se envíen a su API. Prueba Android física pendiente. Biblia intacta y §21 sigue abierto.

### Verificación CI Ronda 18

- Godot validation run `53206275095` (commit `5956135e789281ecf52454b7e2f84efc52c71e16`): SUCCESS; importación y arranque headless completados.
- Artefacto `nightline-godot-validation-logs` ID `18427937424`, vence 2027-01-31. No equivale a prueba física Android.


## Ronda 19 — trabajo paralelo de conducción, tráfico y streaming (1 de enero de 2027)

- Se mejoró el prototipo de vehículo con deriva lateral provisional, inclinación/cabeceo visual, rotación de ruedas y reacción de contacto con tráfico/bordes. Ninguno de esos parámetros se declara canon SYS-01.
- Se añadieron cuatro vehículos ambientales con movimiento y contacto provisional. No son IA SYS-02 ni tráfico completo.
- Se añadió telemetría local cada diez segundos (velocidad, lateral, dirección, drift y FPS) mediante NightlineLog.
- Se añadieron game/scripts/world/city_sector.gd y city_streamer.gd: sectores modulares con calzada, aceras, edificios MultiMesh, ventanas emisivas, farolas y marcas viales. La ventana mantiene seis sectores alrededor del jugador y libera sectores fuera de rango.
- Se integró el streamer en game/scenes/main.tscn.
- Se añadió game/tests/world_stream_smoke.gd y un paso CI dedicado que comprueba carga inicial, desplazamiento de ventana y avance del vehículo.
- CI run 53207848018 (#14): SUCCESS tras corregir indentación e inferencia de tipos en main.gd.
- CI run 53207849138 (#15): SUCCESS; smoke test de streaming.
- CI run 53207861968 (#16): SUCCESS; streaming integrado en escena principal.
- Run #7 53207742079 detectó parse errors reales; se corrigieron. Los fallos se conservaron en historial.
- La validación ampliada terminó en CI run `53207988460` (#24), SUCCESS. El run #25 falló solo por una aserción de texto desactualizada; se corrigió y el run #26 `53208079833` terminó SUCCESS, incluyendo cuatro vehículos ambientales, streaming, acelerador y perfiles gráficos.
- Se detectó y corrigió el ownership de los vehículos ambientales durante el `_ready`; el test también dejó de referenciar el Autoload como identificador estático.
- El streaming actual demuestra técnica de sectores, no las seis ciudades completas ni la campaña. La Biblia no se modificó; SHA 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368. No se generó APK de distribución ni se probó Android físico.
- Informe: docs/REVISION_TECNICA_RONDA19.md.

### Cierre de validación ampliada Ronda 19

- Añadido `game/scripts/settings/nightline_graphics_profile.gd` como Autoload `NightlineGraphics`: Ultra 1.00, Alto 0.92, Equilibrado 0.82 y Rendimiento 0.72; escala 3D, no elimina contenido, y persiste en `user://nightline_graphics.cfg`.
- `game/tests/world_stream_smoke.gd` comprueba ventana de seis sectores, avance con acelerador y cambio Alto → Equilibrado → Alto.
- CI run `53207988460` (#24), commit `77f1e5d878aa201f60953a24d9f905c50d970ee4`: SUCCESS; importación, arranque, aserciones, streaming y perfiles aprobados.
- Runs #20–#22 fallaron por problemas de autoload/consulta y ownership durante el test; se registraron y corrigieron. Run #24 pasó.

### Integración C++ Godot — siguiente fase

- Añadido `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md` con arquitectura GDExtension, C ABI existente SYS-02/SYS-03, requisitos de ABI/threading y build Android arm64.
- Es un plan, no una integración: no existe aún binding godot-cpp, descriptor `.gdextension` ni biblioteca Android `.so`. SYS-07 aún no tiene fachada C ABI.

### Ronda 20 — streaming y preparación nativa

- `city_streamer.gd` expone estadísticas de ciclo de vida: centro, sectores activos, creados, liberados y pico activo. El logger registra los contadores en cada cambio de ventana.
- El smoke test comprueba streaming hacia delante, retroceso a coordenadas negativas y regreso hacia delante, manteniendo seis sectores activos.
- Godot CI run `53208469197` (#28): SUCCESS en importación, arranque y test de streaming ampliado.
- CMake del núcleo activa `POSITION_INDEPENDENT_CODE` para las bibliotecas estáticas y se añade `NightlineExtensionLinkSmoke`, una prueba de enlace compartido que aún requiere CI C++ confirmado.
- No se declara GDExtension: falta godot-cpp fijado, descriptor, entry point y biblioteca Android arm64. SYS-07 sigue sin C ABI.
- No Android físico, no APK de distribución; Biblia intacta y §21 sin cambios.

## Ronda 21 — QA procedural y evaluación de GDExtension

- Añadida comprobación de reproducibilidad: dos sectores con igual seed/índice deben producir las mismas 18 transformaciones de edificios (origen/base).
- Runs #29–#32 fallaron durante la construcción de la prueba; se corrigieron localización del MultiMesh y comparación geométrica. No se ocultan los fallos.
- Godot CI #33, run `53209895735`: SUCCESS en importación, arranque y smoke test completo.
- Investigación oficial: godot-cpp es el binding recomendado; se puede elegir API objetivo con `api_version=4.8`. Candidato oficial MIT, todavía sin SHA fijado ni submódulo.
- C++ compartido: runs #32–#34 Debug/Release SUCCESS, incluyendo `NightlineExtensionLinkSmoke`.
- Aún no hay GDExtension Godot ni biblioteca Android arm64. Sin prueba Android física ni APK de distribución. Biblia intacta.
- Informe: `docs/REVISION_TECNICA_RONDA21.md`.


### Ronda 22 — GDExtension inicial, QA de streaming y firma Android

- Godot smoke test ampliado con salto largo, retorno desde sectores lejanos y frontera exacta -64 m. Run #34 `53212821508` detectó una expectativa incorrecta de contadores por solapamiento de sectores; corregida y visible en historial. Run #37 `53212987004`: SUCCESS.
- Fijado `godot-cpp` oficial `10.0.1-stable`, SHA `7d69bf214ce5f4bd2a75ce9047f606bdd536e679`, MIT, API 4.8.
- Añadido scaffold GDExtension Linux x86_64: `core/godot_extension/`, descriptor `game/nightline.gdextension`, clase `NightlineNativeBridge` y prueba `game/tests/gdextension_smoke.gd`.
- Añadido workflow `gdextension-validation.yml`; build CMake del núcleo C ABI pasó, compilación SCons y carga Godot pendientes al corte. No es integración de gameplay ni Android arm64.
- Auditoría de firma: el módulo Gradle heredado usa `com.yomboti.nightline`, `versionCode=1` y workflow `assembleDebug`; Godot aún no tiene export preset Android ni paquete fijado.
- Añadido `docs/ANDROID_RELEASE_SIGNING.md`: no crear clave ni distribuir hasta inspeccionar certificado instalado; misma identidad, certificado y versionCode creciente son requisitos.
- `docs/SYS-07_AUTOSAVE_CONTRACT.md` corregido para reflejar que no está conectado a Godot.
- Informe: `docs/REVISION_TECNICA_RONDA22.md`. Biblia intacta; sin APK de distribución ni prueba física Android.


### Ronda 23 — enlace nativo, streaming y CI del núcleo

- Logs de GDExtension mostraron símbolo indefinido `TrafficSystem::canSpawn` al cargar. Corregido `core/godot_extension/SConstruct` con rutas y orden de enlace explícitos para `nightline_interop`, `nightline_police`, `nightline_traffic` y `-Wl,--no-undefined`.
- Workflow GDExtension añade `ldd -r` y fallo ante símbolos indefinidos. Run #8 `53213639231` estaba compilando SCons al corte; no declarar carga validada todavía. Runs previos #6/#7 fallaron en carga y se mantienen documentados.
- `world_stream_smoke.gd` comprueba que moverse dentro del mismo sector no provoca reconstrucción. Godot run #39 `53213639203`: SUCCESS.
- Workflow GDExtension actualizado para compilar el núcleo CMake completo y ejecutar CTest (save/traffic/police/interop); ejecución de esta ampliación pendiente al corte.
- `.gitignore` excluye caché Godot, binarios y checkout temporal de godot-cpp.
- Informe: `docs/REVISION_TECNICA_RONDA23.md`. Biblia intacta; sin APK release ni prueba Android física.



## Ronda 24 — 1 de enero de 2027

- C++ CI run #41 `53213817066`: SUCCESS en Debug/Release, compilación de módulos portables y CTest.
- GDExtension run #8 `53213639231`: SCons compiló; `ldd -r` no reportó símbolos indefinidos ni bibliotecas faltantes. Godot abortó con código 134 durante la importación headless antes del smoke test; causa no determinada.
- GDExtension run #11 `53213817121` seguía en SCons al último chequeo; no declarar resultado final.
- Godot run #39 `53213639203`: SUCCESS en QA streaming same-sector.
- Actualizado `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md` para reflejar el pin real y la incidencia de carga.
- Sin integración SYS-02/SYS-03 en gameplay, sin Android arm64 y sin prueba física. Biblia intacta; no APK de distribución.
- Informe: `docs/REVISION_TECNICA_RONDA24.md`.



### Ronda 25 — captura visual auténtica y validación paralela (1 de enero de 2027)
- Inspeccionados `game/scenes/main.tscn`, `game/scripts/world/city_sector.gd`, `city_streamer.gd` y `main.gd` en `main`.
- Confirmado el aspecto implementado por código: calle nocturna, carretera/aceras, edificios MultiMesh, ventanas cian emisivas, farolas cálidas, niebla, coche provisional, cámara chase, HUD táctil y cuatro vehículos ambientales. No hay todavía captura real verificada.
- Añadido `.github/workflows/godot-visual-capture.yml` para iniciar el proyecto real Godot 4.8 en CI mediante Xvfb + Vulkan Mesa/Lavapipe y producir PNG/OGV/log como artefacto. Commit `550877d18e43cd2342531215d5b1a5cfdd0df3dc`; workflow pendiente de primera ejecución y revisión del artefacto.
- Core C++ run `53213817066` (#41): SUCCESS. GDExtension run `53213817121` (#11) compiló la extensión pero el editor Godot abortó con código 134 durante importación headless; no se declara carga aprobada. Se aisló el flujo en commit `9447e383a402efa186478efbfc94bb2d516ffbd2` para importar sin descriptor y probar luego la carga en runtime; seguimiento #12 `53214677443` en curso compilando la GDExtension.
- Informe: `docs/REVISION_TECNICA_RONDA25.md`.
- Biblia intacta; sin APK de distribución ni prueba Android física.



### Ronda 26 — primera captura auténtica verificada (1 de enero de 2027)
- Visual Capture #3 `53214780589`: SUCCESS. Artefacto `nightline-current-visual-capture` ID `18431627801` (613,294 bytes) contiene PNG 1920×1080, OGV y log; expiración 2027-01-31.
- PNG extraído y revisado. Captura real de Godot 4.8: coche rosa provisional, cámara trasera, vehículo ambiental, carretera, edificios oscuros/ventanas azules, farolas cálidas y HUD táctil.
- Log confirma Vulkan Forward Mobile en llvmpipe software, 90 frames a 30 FPS. Media GPU reportada 67.72 ms/frame corresponde al renderer software de CI, no es benchmark Android.
- GDExtension seguimiento #12 `53214677443` seguía en Build Linux GDExtension al último chequeo; importación/runtime aún pendientes.
- Informe: `docs/REVISION_TECNICA_RONDA26.md`. Biblia intacta, sin APK de distribución ni prueba Android física.

- QA GDExtension ampliado: `gdextension_smoke.gd` crea 64 `NightlineNativeBridge`, valida ABI=1 y libera referencias; workflow exige el marcador. Commits `34da45c5c22802a0efe66a891fdb9359575e3765` y `a3bbfc358b4a313b41a6e7d7672d5da5a6a798de`. Pendiente ejecución de validación de esos commits.

- Godot validation #40 `53215046408`: SUCCESS (importación, arranque, escena y streaming). Visual Capture #4 `53215046428` en curso; GDExtension #13 `53215046555` y #14 `53215054209` en curso; #14 incluye la aserción de lifecycle 64 instancias. Ningún resultado GDExtension runtime aprobado aún.

- Workflow GDExtension actualizado para ejecutar SCons con `-j2` y evitar compilación serial innecesariamente lenta; commit `c6c690395b80242b38441424e34481a61c7978ea`. Nueva validación pendiente.


### Ronda 27 — elevar la calidad visual y construir mundo urbano (1 de enero de 2027)
- Se acepta el diagnóstico: la captura anterior era un prototipo técnico de calidad insuficiente.
- Rehecha la capa procedural: edificios de siluetas variadas, ventanas ancladas, pilastras, rótulos emisivos, azoteas, aceras, bordillos, líneas viales, mobiliario, farolas y árboles.
- Los elementos repetidos se agrupan con MultiMesh; semilla/índice deterministas. QA de inventario visual añadido.
- Esta mejora cubre un bloque urbano base, no seis ciudades completas ni el atlas geográfico. La topología y perfiles de cada ciudad se desarrollarán conforme a la Biblia.
- Biblia intacta. Sin APK de distribución.


### Ronda 27 — trabajo paralelo
- Mejorada la iluminación y postprocesado de la escena principal con glow moderado, tonemapping ACES, contraste/saturación y niebla ajustados.
- Añadidos faros/pilotos emisivos y detalle de ruedas al coche y tráfico provisional.
- Añadido agregado de estadísticas visuales de sectores y API de consulta de perfiles gráficos.
- QA ampliado para el inventario de mundo activo y los detalles de iluminación/vehículos.


### Ronda 27 — segunda ampliación
- Añadido comportamiento de luces de freno y marcha atrás.
- Añadido registro agregado del inventario visual cargado.
- Ampliadas pruebas de consulta y escala de perfiles gráficos.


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

## Ronda 29 — corrección de compilación y recuperación de QA
- Verificado que la rama activa es `main`; no se creó ninguna rama.
- La validación Godot del commit anterior `fcb59336fa164d355737847731ecb973e2e2975f` falló al compilar `vehicle_visual_factory.gd`: Godot 4.8 no podía inferir el tipo de las variables locales `x` y `z` en el posicionamiento de ruedas.
- Corregido con declaraciones explícitas `float` en ambos cálculos. Commit de corrección: `0089aad4af3afa890c05b98e1617d06b8d3e1000`.
- La captura visual del mismo commit también falló: el error de compilación dejó el vehículo sin configurar y el proceso de extracción PNG no obtuvo fotogramas. No se considera evidencia visual válida.
- La validación GDExtension seguía en curso al revisar el estado. Hay que verificar todos los workflows del commit de corrección antes de cerrar QA.
- Los errores secundarios de `configure_vehicle` y `position` eran consecuencia de la carga fallida del script; deben reevaluarse tras corregir el parse error.
- Biblia intacta; no se generó APK de distribución ni se probó Android físico.

### Ronda 29 — ajuste de aserción CI
- Tras corregir el parseo de `vehicle_visual_factory.gd`, el arranque principal pasó y el smoke test de mundo también imprimió su mensaje de éxito. El workflow falló porque su `grep` aún esperaba el texto antiguo anterior a la ampliación de QA.
- Actualizada la aserción de `.github/workflows/godot-validation.yml` para coincidir exactamente con el mensaje actual: perfiles de seis ciudades, blockouts canónicos y ruedas, tráfico, movimiento y perfiles gráficos.
- Commit de workflow: `dc179e1645e7fa5e6e4fa4bf3785eb5d31da05b1`. Nueva validación CI pendiente.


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


## Ronda 31 — Atlas regional y grafo de conexiones (mapa maestro)

- Se contrastó el mapa directamente con el Volumen 6 de la Biblia maestra (secciones 1–5). La Biblia no se modificó.
- Nuevo atlas de producción: `docs/ATLAS_MAESTRO_NIGHTLINE.md`, con las seis ciudades, barrios/sectores, nodos geográficos, ocho corredores principales, rutas alternativas y referencias de eventos.
- Nuevo esquema visual: `docs/ATLAS_MAESTRO_NIGHTLINE.svg`. Es un mapa topológico de lectura, no una proyección geográfica ni un plano a escala.
- Nuevo grafo de datos: `game/data/world/world_route_graph.json`, con seis nodos y ocho enlaces bidireccionales; cada enlace identifica vía principal, alternativa, transición de streaming y estado editorial.
- Se preservan las propuestas de la Biblia como propuestas. La ubicación/país ficticio, escala global, distancias, coordenadas y límites exactos siguen pendientes de §21; no se asignan posiciones mundiales ni kilómetros nuevos.
- Se documenta la diferencia entre el atlas narrativo ya descrito en la Biblia y el estado del juego: el prototipo Godot aún no implementa las carreteras, conectores ni las seis ciudades físicamente recorribles. El JSON es contrato de datos inicial, no integración runtime.
- Motor activo: Godot 4.8 Mobile/Vulkan. No APK, no cambios a la Biblia y trabajo solo en `main`.


## Ronda 31 — Atlas y grafo regional
- Fuente verificada: Volumen 6 de la Biblia maestra, topología de seis ciudades y ocho corredores bidireccionales.
- Revisar docs/ATLAS_MAESTRO_NIGHTLINE.md, docs/ATLAS_MAESTRO_NIGHTLINE.svg y game/data/world/world_route_graph.json.
- Módulo game/scripts/world/world_route_graph.gd ofrece lectura, validación y búsqueda BFS. Smoke test añade QA de conectividad; consultar CI antes de declarar aprobado.
- Pendiente: POI estructurados, subredes locales, director de mundo, geometría física y prueba visual de un corredor.
- No confundir grafo lógico con mapa jugable. Biblia intacta; §21 abierto.


## Ronda 32 — conexiones, carreteras físicas y clima
- Se añadieron los módulos `world_director.gd`, `physical_corridor.gd` y `climate_controller.gd`.
- El director regional carga el grafo de seis ciudades/ocho corredores, valida rutas topológicas y coordina el cambio de perfil de ciudad y clima.
- El constructor de corredores crea tramos de carretera orientados por puntos locales y añade StaticBody3D/CollisionShape3D para colisión física.
- El clima incluye ciclo horario dinámico de 36 minutos, hora cinematográfica bloqueable, lluvia, polvo, niebla, visibilidad y grip regional interpolado.
- La escena principal incorpora director y clima; el controlador de conducción consulta la adherencia meteorológica.
- QA ampliado para comprobar ruta MET→VAL, niebla/grip de Sierra Norte y generación de malla/colisión de carretera. Verificar resultado de CI antes de declarar aprobado.
- Límite: todavía no están trazados los ocho corredores en geometría 3D ni existen seis ciudades completas recorribles. El constructor espera puntos locales de diseño; §21 sigue abierto y no se inventan coordenadas ni kilómetros. Biblia intacta; no APK.


### Seguimiento R32 — corrección de QA y aclaración §21 (1 de enero de 2027)

- Se consultó la Biblia original: §21 corresponde a la tabla «Cuestiones pendientes de decisión», no a una decisión geográfica. Contiene seis parámetros pendientes: nombre del protagonista, edades exactas, país/ubicación ficticia, escala en kilómetros, número final de vehículos y clasificación por edades. Las opciones listadas son propuestas, no canon. La Biblia permanece intacta (SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`).
- Godot validation run `53232427160` falló únicamente en la aserción final del workflow: el smoke test ya emitía el nuevo texto de aprobación para rutas/clima/corredor, pero el YAML seguía buscando el mensaje histórico de R19. El arranque y las pruebas de grafo, clima, adherencia y colisión de carretera sí llegaron a completarse; no declarar el workflow como aprobado.
- Corregida la aserción del workflow y ampliado `world_stream_smoke.gd` para comprobar que `WorldDirector.travel_to_city()` coordina el cambio de perfil del streamer y puede restaurar Metrópolis. Commits: `9cdf7da8ed602dc537128b0495cf26d3ef35e237` y `5781e307f1ba31b3c3004fdf3359b821e1969298`.
- Reejecutar y comprobar Godot CI. GDExtension run `53232427165` seguía compilando al cierre; no declarar integración nativa aprobada.
- `WorldDirector` usa `../CityStream`, ruta que coincide con el nodo real de `main.tscn`. El streamer cambia el perfil/sectores de una ciudad; esto todavía no equivale a viajar físicamente por carreteras 3D continuas entre ciudades.
- Siguiente: comprobar nueva CI; ampliar QA de transiciones; diseñar corredores físicos locales sin inventar escala global; mantener main, Godot 4.8, Biblia intacta y sin APK de distribución.


## Ronda 33 — decisiones §21: territorio y escala (1 de enero de 2027)

- El usuario aprobó §21.3: territorio ficticio inspirado en lugares reales, libertad creativa conservando realismo visual. No se atribuye el mundo a un país real.
- El usuario aprobó §21.4: **120–180 km²** como objetivo de diseño para el mundo regional grande. Es un rango provisional sujeto a validación de rendimiento, streaming, densidad de contenido y tiempos de viaje en Godot 4.8/Android; no significa que el mapa esté construido ni que las distancias internas estén fijadas.
- §21.1 y §21.2 ya aprobados: protagonista seleccionable hombre/mujer y edad de 30 años.
- §21.5 (número final de vehículos) y §21.6 (clasificación por edades) siguen pendientes.
- Se actualiza el registro complementario `docs/DECISIONES_APROBADAS_SECCION_21.md`. La Biblia canónica permanece intacta; no modificar `docs/Biblia del juego.txt` sin autorización expresa.
- Mantener seis ciudades canónicas, continuidad vial percibida y streaming por sectores. No convertir el rango de superficie en coordenadas o distancias inventadas.


## Ronda 34 — navegación por corredores y contrato del mundo (2 de enero de 2027)

- Se añadió NightlineWorldRouteGraph.find_corridor_path(): además de obtener la secuencia de ciudades, ahora resuelve los corredores concretos, su orientación, vía principal, alternativa y transición de streaming.
- NightlineWorldDirector.get_corridor_route() expone ese recorrido al runtime para preparar la futura construcción física de rutas.
- Se amplió world_stream_smoke.gd para comprobar rutas por corredor en ambos sentidos, continuidad de extremos y el rango aprobado de 120–180 km².
- world_route_graph.json ya refleja las decisiones aprobadas: territorio ficticio inspirado en lugares reales, escala objetivo, catálogo de 80–120 vehículos ampliable y orientación de clasificación PEGI 12 / ESRB Teen.
- Se corrigió el estado del grafo: está cargado/validado y se usa para navegación topológica; las geometrías 3D de los corredores regionales siguen sin estar trazadas.
- Commits de esta ronda: 7ea1b7f, 554854d, 2fb4ec0, d903597 y corrección de QA 5818acf.
- QA pendiente: el smoke test actualizado aún debe completar GitHub Actions. No declarar aprobada esta ronda hasta revisar el resultado.
- No se asignaron coordenadas globales ni distancias entre ciudades. No se modificó la Biblia ni se generó APK.

### Próximo trabajo paralelo
1. Diseñar perfiles geométricos locales por corredor y validar curvas, pendientes, anchura y colisiones antes de autorizar la red física completa.
2. Extender el streaming para que la identidad del sector incluya ciudad/región y no dependa únicamente del índice longitudinal actual.
3. Seguir construyendo módulos visuales específicos de las seis ciudades sin presentar blockouts como arte final.
4. Revisar clima, adherencia y transición de perfiles con pruebas de límites y perfiles gráficos.
5. Verificar CI y, posteriormente, compatibilidad real en Android; no confundir headless con prueba física.


### Verificación R34 — Godot validation

- GitHub Actions run 53235602729, commit d204cdaaf2ba10dfa7aa07a99917d309158a1184: SUCCESS.
- Godot 4.8 import/validate, arranque headless, revisión de errores y smoke test de mundo completados correctamente.
- La primera ejecución R34, run 53235428538, detectó que el test exigía indebidamente que la ruta de vuelta usara exactamente los mismos corredores que la ruta de ida. La red admite varios caminos mínimos; se corrigió el test para validar continuidad, extremos y orientación real de cada corredor. El run posterior pasó.
- Visual capture y GDExtension siguen en ejecución al momento de este registro; no declarar esos resultados todavía.


### Corrección adicional R34 — importación aislada

- La captura Linux run 53235602732 produjo PNG/OGV, pero capture.log mostró errores de parseo en WorldDirector porque el proyecto aislado no tenía resuelto el nombre global NightlineWorldRouteGraph. No usar esa captura como evidencia de scripts limpios.
- Añadido preload explícito de world_route_graph.gd en world_director.gd, commit 912234cba46a4b774571162dda2b3e6fbfcce658.
- Revalidaciones pendientes: Godot run 53235774360, visual capture 53235774367 y GDExtension 53235774343.


## Ronda 35 — geometría de carreteras y variación regional (2 de enero de 2027)

- physical_corridor.gd se reescribió como generador de superficie vial continua: acepta puntos locales o Curve3D, hornea muestras, construye malla ribbon, arcenes, líneas de borde y colisión trimesh estática.
- Se añadió get_build_stats() para inspeccionar longitud local, segmentos, mallas, anchura y estado de colisión.
- world_stream_smoke.gd comprueba una ruta por puntos y otra curva; ambas crean mallas y colisión. La curva QA se horneó en 196 muestras y midió 27.3 unidades locales.
- city_sector.gd incorpora semilla determinista por ciudad + sector + semilla mundial. Dos sectores de igual ciudad/índice repiten disposición; otra ciudad obtiene semilla diferente.
- El primer CI falló únicamente porque el workflow buscaba el mensaje antiguo de la prueba; el test en sí había pasado. Se actualizó la aserción y se desactiva temporalmente nightline.gdextension en la validación general, porque el binario nativo se valida en un workflow separado.
- Godot validation run 53236419950: SUCCESS, commit eddf622365e613dedbf3d8f4930b56448c0bbde2. Importación, escena, scripts y smoke test completados.
- Visual capture run 53236317347: SUCCESS, commit 0fb75d463dd7e5c3b38fce68665b6ae75809a1ad. capture.log limpio. La captura sigue mostrando el blockout actual; el generador regional de carreteras no está integrado en la escena principal, por lo que no implica mejora visual perceptible.
- La captura fue renderizada con llvmpipe en Linux: no es una medición de Android. El tiempo GPU reportado fue 187.52 ms/frame, así que no se debe inferir rendimiento móvil.
- GDExtension run 53236317323 seguía en curso; compilación C ABI completada, compilación Linux GDExtension pendiente de cierre. No declarar validación nativa aprobada todavía.
- No se fijaron coordenadas ni distancias globales; no se modificó la Biblia; no se generó APK.

### Próximo trabajo paralelo
1. Crear perfiles geométricos locales revisables para los ocho corredores, sin afirmar que ya conectan las seis ciudades físicamente.
2. Añadir líneas centrales discontinuas, peraltes y guardarraíles configurables al generador vial, con pruebas de malla/colisión.
3. Integrar sectores con identidad ciudad/índice estable y preparar transiciones de streaming por corredor.
4. Desarrollar piezas de fachada, topografía y siluetas específicas de cada ciudad; comparar capturas antes/después.
5. Esperar GDExtension CI y después validar rendimiento en el Xiaomi Mi 10T Pro físico.

## Ronda 36 — corrección de registro de GDExtension

- Revisado el run GDExtension `53236317323` (commit de la ronda anterior). La compilación C ABI, la compilación Linux GDExtension y la comprobación de símbolos terminaron correctamente.
- El fallo real ocurrió al ejecutar `res://tests/gdextension_smoke.gd`: Godot no reconocía el tipo global `NightlineNativeBridge` porque el workflow había importado el proyecto mientras `game/nightline.gdextension` estaba temporalmente retirado y no volvía a registrar la extensión después de restaurarlo.
- Corregido `.github/workflows/gdextension-validation.yml`: tras restaurar el descriptor, ahora ejecuta una segunda importación del editor con la extensión presente, comprueba errores de registro y solo después lanza el smoke test de 64 instancias.
- Commit de la corrección: `d7a4c06706283d45b3b8de74c331e8d92eab65b9`.
- La nueva ejecución CI queda pendiente. La corrección del workflow no equivale todavía a GDExtension aprobada; verificar el resultado nuevo antes de cerrar.
- No se modificó `docs/Biblia del juego.txt`; no se generó APK; rama única `main`.

## Ronda 37 — seguridad vial procedural y geometría de corredor

- `physical_corridor.gd` amplía la carretera ribbon: línea central discontinua configurable, guardarraíles laterales con postes instanciados por MultiMesh, altura y separación configurables. Se mantienen arcenes, líneas de borde y colisión trimesh.
- `world_stream_smoke.gd` comprueba presencia de línea central, ambas caras de guardarraíl, postes y colisión; además comprueba que las funciones opcionales se pueden desactivar.
- El smoke test completó y emitió el mensaje nuevo de éxito en run `53237644863`, pero el job terminó FAILURE porque el workflow todavía buscaba la cadena anterior. La aserción se actualizó en `.github/workflows/godot-validation.yml`, commit `5d544b1f6867a93eea8c7bda2ea129705ca9fc54`; nueva validación run `53237674093` pendiente.
- Captura visual run `53237644821` y GDExtension run `53237644896` siguen pendientes al cierre. No afirmar mejora visual ni extensión aprobada sin inspeccionar sus resultados.
- Límite: las nuevas piezas se prueban en corredores QA locales. No están instanciadas todavía en la escena principal ni representan los ocho corredores regionales terminados.
- No se modificó la Biblia, no se fijaron coordenadas/distancias globales y no se generó APK.

## Ronda 38 — integración vial por sector y siluetas de vehículos (1 de enero de 2027)

- Cierre de pendientes R37: Godot validation run 53237674093 SUCCESS; visual capture 53237644821 SUCCESS (blockout, sin mejora visual demostrada); GDExtension run 53237644896 FAILURE en el paso 9 de registro de la extensión restaurada (compiló C ABI y Linux; no llegó al smoke test). No se declara validada.
- Mapa (Frente A/D): `city_sector.gd` integra `NightlinePhysicalCorridor` en cada sector urbano streameado como `PhysicalRoad_SECTOR-<ciudad>-<índice>`, con perfil local recto de `sector_length`, color de asfalto derivado del perfil de ciudad, línea central discontinua, guardarraíles desactivados en ciudad (mandan acera/curb) y colisión trimesh activa. Es una integración por sector; no conecta aún los ocho corredores regionales ni fija coordenadas/distancias globales.
- `city_streamer.gd` añade `get_sector_road_stats()` (sectores con vía, mallas, longitud local y colisiones) y `city_sector` expone `road_meshes`, `road_length_local`, `road_collision` y `road_corridor_id` en sus visual stats.
- Vehículos (Frente C): `vehicle_visual_factory.gd` añade para CAR-01..CAR-04 espejos L/R, manillas, inserciones oscuras de paso de rueda y fender flares por eje; CAR-01 suma raíles de techo y CAR-02 aleta de antena. Cada modelo conserva su radio de rueda propio (`wheel_radius`) aplicado a neumático/llanta/buque. Nombres ficticios intactos; sin marcas ni logotipos reales.
- QA: `world_stream_smoke.gd` exige detalles >=24 y Mirror_L/R por vehículo, y verifica la vía física integrada en un sector de prueba y el agregado del streamer. Resultado CI pendiente de verificación; no declarar aprobado hasta ver el run.
- Límites: sin APK, sin tocar la Biblia (SHA 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368), solo `main`, sin validación física en Xiaomi todavía.

## Cierre verificado R38 (1 de enero de 2027)

- Godot validation run 53239430817 (commit dc2dc4f5): SUCCESS tras corregir la inferencia de tipo de arch_z (fallo inicial 53239355941).
- Godot validation run 53239599153 (commit 6828dae9): SUCCESS.
- Visual capture run 53239430879 (dc2dc4f5): SUCCESS pero la captura evidencio la calzada ribbon invisible por winding/culling desde la camara chase.
- Visual capture run 53239599241 (6828dae9): SUCCESS; PNG inspeccionado (artefacto 18442315651): la calzada integrada ya se renderiza entre aceras en todos los sectores visibles. Sigue siendo blockout low-poly; sin arte final.
- HEAD de cierre R38: 6828dae910e61d0ab8a66437a2cd627ff72f6dee. Pendiente: GDExtension, corredores regionales continuos y prueba fisica en Xiaomi.

## Ronda 39 — banqueo vial, chevrones y detalle vehicular (1 de enero de 2027)

- Mapa (Frentes A/D): el generador vial admite ahora peralte configurable (banking_per_meter, -0.12..0.12) derivado de la curvatura local de la trayectoria, con pendiente limitada a +/-0.35, y chevrones de curva (RoadChevrons_CurveWarning, color y espaciado configurables). get_build_stats() expone banking_per_meter, max_abs_curvature, banked_max_curvature y chevrons_enabled.
- Sectores: Sierra Norte y Valle del Desierto usan peralte 0.045 y chevrones; Distrito Industrial solo chevrones; resto peralte 0.02 sin chevrones (perfiles locales, sin coordenadas globales nuevas). La continuidad fisica de los ocho corredores regionales sigue pendiente.
- GDExtension: los runs 53239356011, 53239430833 y 53239599091 terminan en FAILURE en el paso 9 porque el editor Godot aborta (exit 134, core dumped) al registrar la extension restaurada, antes del smoke test. Compilan C ABI y Linux. Se anade diagnostico GDEXTENSION-DIAG con exit status explicito en el workflow; no se declara validada.
- Vehiculos (Frente C): radios con 5 spokes por rueda en los cuatro modelos (Spokes_*), escapes dobles (ExhaustTip_*), placa trasera ficticia sin marcas, marcadores laterales ambar y correa de remolque roja en CAR-03. Detalle minimo exigido en QA: >=32 piezas.
- QA: smoke test anade corredor banqueado QA-BANKED (chevrones + curvatura > 0.001) y corredor plano QA-FLAT (sin chevrones ni curvatura). Resultado CI pendiente de verificacion al publicar.
- Limites: sin APK, Biblia intacta (SHA 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368), solo main, sin prueba fisica en Xiaomi todavia. Linux no es Android.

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


## Cierre verificado R41 — continuidad local y captura visual (2 de enero de 2027)

- Godot validation run 53298949301: SUCCESS; job 165060164536: SUCCESS. Pasaron importación, inicio de escena, comprobación de errores y test de streaming con juntas viales.
- La prueba exige seis sectores con carretera, cinco pares adyacentes, gap máximo <= 0.01 m y cero discrepancias de ancho.
- La primera ejecución 53298887820 falló solo por la aserción textual antigua del workflow; el test ya había emitido su mensaje de éxito. Workflow corregido en a0f5bf8121e45a1aa3935ccb10ca0aafa3c93db8; run 53298949301 confirma el arreglo.
- Visual capture runs 53298878685 y 53298887843: SUCCESS. PNG del artefacto 18465389058 inspeccionado: calle urbana nocturna con edificios modulares, ventanas cian, farolas, niebla, tráfico y HUD. Continúa siendo blockout low-poly; no es arte final ni se considera mejora comercial suficiente.
- GDExtension runs 53298878696 y 53298887858 seguían IN_PROGRESS al último chequeo. R40 permanece como única validación Linux GDExtension confirmada (run 53244347032).
- Auditoría de core/godot_extension/SConstruct y .github/workflows/gdextension-validation.yml: la CI actual construye y prueba únicamente platform=linux, arch=x86_64; no contiene compilación Android ARM64. Por tanto Android ARM64 sigue sin validar.
- Alcance del test de juntas: continuidad local entre sectores activos consecutivos; no valida continuidad física de los ocho corredores interurbanos.
- Biblia intacta; rama main; sin APK de distribución; sin prueba física en Xiaomi.


## Ronda 42 — pipeline de compilación GDExtension Android ARM64 (2 de enero de 2027)

- Auditoría del godot-cpp fijado: commit 7d69bf214ce5f4bd2a75ce9047f606bdd536e679 incluye platform=android, arch=arm64, NDK por defecto 28.1.13356709 y API mínima 24.
- Añadido job android-arm64-gdextension al workflow: compila core CMake para arm64-v8a/android-24, construye GDExtension debug/release con SCons y comprueba ELF AArch64.
- Descriptor game/nightline.gdextension incorpora android.debug.arm64 y android.release.arm64.
- Commits: 7f6013f4 (workflow), 345b30a7 (descriptor). Revisión: docs/REVISION_TECNICA_RONDA42.md.
- Run 53299363359: jobs android-arm64-gdextension 165061461014 y linux-gdextension 165061461189 IN_PROGRESS al último chequeo. No declarar Android compilado hasta SUCCESS y revisión del artefacto.
- Un build ELF correcto no prueba carga ni rendimiento en Godot Android; falta exportación de prueba y validación física en Xiaomi. Sin APK de distribución; Biblia intacta.


### Corrección inicial del job Android R42

- Run 53299363359 falló antes de compilar: setup-android intentó instalar el paquete obsoleto `tools` y sdkmanager respondió `Failed to find package 'tools'`.
- Corrección en fca444229b8b81b369adf88a0d5f0d366aef18a1: setup-android usa `packages: ''`; el paso siguiente instala el NDK 28.1.13356709 de forma explícita.
- Pendiente verificar el siguiente run. No declarar compilación Android validada.


### Segunda corrección Android R42

- El run 53299365983 (commit 345b30a7) también falló en Set up Android SDK por el paquete `tools`, antes de compilar.
- El job ahora usa directamente el SDK preinstalado del runner y localiza sdkmanager, sin la acción setup-android. Commit 901b9e420324fa588429eb68d2e2d64fe2e99379.
- Al último chequeo aún no se veía una nueva ejecución de GDExtension para este commit. Android ARM64 sigue PENDIENTE.


### Cierre GDExtension Linux R41

- Runs 53298878696 (job 165059942146) y 53298887858 (job 165059972041): SUCCESS completo. Compilación C ABI/GDExtension, importación, registro bajo GDB y smoke test del puente nativo pasaron.
- GDExtension Linux x86_64 queda confirmada en esos commits para ciclo de vida básico. Android ARM64 sigue pendiente; no inferir compatibilidad móvil.


### Tercera corrección CI Android R42

- Run 53299523379 falló en el paso de NDK después de aceptar licencias. La causa fue `pipefail` junto a SIGPIPE del comando `yes`, no un fallo del NDK ni del código.
- Commit ad9aed17fb8684be285fd3cabca049fa0263b13a desactiva pipefail solo durante la tubería de aceptación de licencias y lo restaura después.
- Pendiente confirmar una nueva ejecución Android ARM64.


### CI Android R42 — ejecución actual

- Run 53299623752 (commit ad9aed17): jobs Linux 165062294593 y Android ARM64 165062294956 IN_PROGRESS.
- Android había superado localización del SDK y estaba instalando NDK/SCons; CMake/SCons y ELF todavía pendientes.


### Corrección C++ para Android ARM64

- Run 53299623752 pasó SDK/NDK y checkout de godot-cpp, pero falló compilando interop: Clang `-Wreturn-type-c-linkage` detectó helpers C++ internos dentro de `extern "C"`.
- Commit 4992ec711a93b81f75a536a8011de29bf7b737ad mueve helpers `toPlayerFrame`, `toSpawnCandidate` y validación de tráfico al namespace anónimo exterior al bloque C; ABI pública no cambia.
- Pendiente run CI posterior y verificación de enlace Android/ELF. No declarar Android validado.


### CI tras corrección C++ R42

- Core C++ tests run 53299753831: SUCCESS en Debug y Release; todos los módulos compilados y probados.
- GDExtension run 53299753909 seguía IN_PROGRESS al último chequeo; Android job 165062708718 instalando NDK/SCons, Linux job 165062708404 construyendo core.
- Mantener Android ARM64 como no validado hasta confirmar SCons, ELF AArch64 y artefacto.


## Ronda 43 — detalles arquitectónicos por identidad de ciudad (2 de enero de 2027)

- Añadidos detalles MultiMesh en `game/scripts/world/city_sector.gd`: bandas horizontales generales, balcones/barandillas para Costa Azul y Ciudad Antigua, tuberías para Distrito Industrial.
- Mantiene paletas y semillas deterministas; no añade luces dinámicas, no altera rutas, coordenadas ni escala regional.
- Test de streaming ampliado para exigir nodos de detalle en LOC-COS, LOC-ANT, LOC-IND y LOC-MET. Ajustadas aserciones con Dictionary.get.
- Commits: 14a9918a, c9e9b67d, 83cf98f4. Revisión `docs/REVISION_TECNICA_RONDA43.md`.
- CI de la última revisión: Godot 53300134943 queued; visual capture 53300134883 in_progress; GDExtension 53300134896 queued. No declarar validación todavía.
- Run GDExtension anterior 53299753909 había superado CMake core Android ARM64 y estaba compilando la extensión nativa; resultado final pendiente.


### R43 — corrección de aserción CI

- Run 53300134943: el script de streaming y los nuevos tests de fachadas pasaron y emitieron el mensaje esperado; job falló después por grep obsoleto en `godot-validation.yml`.
- Aserción actualizada en commit 0407ad69bd374455adf7f2ce49c2af1417f69ec1. Pendiente confirmar run posterior.


### Resultado CI R43

- Run 53300209360 SUCCESS; job 165064142601 pasó importación, inicio, chequeo de errores y test de streaming/fachadas. La aserción textual quedó corregida.
- Captura visual run 53300134883 seguía renderizando al último chequeo; inspeccionar PNG cuando esté disponible.
- Android GDExtension run 53299753909 seguía compilando SCons debug/release; aún sin resultado final ni verificación ELF.


## Ronda 44 — QA de identidad arquitectónica (2 de enero de 2027)

- Cambios en `game/scripts/world/city_sector.gd`: el inventario visual por sector ahora informa cantidades reales de bandas de fachada, balcones y tuberías industriales.
- `game/tests/world_stream_smoke.gd` revisa los seis perfiles canónicos y contrasta cada métrica con el `MultiMesh.instance_count` correspondiente.
- `.github/workflows/godot-validation.yml` actualizado para esperar el nuevo mensaje de QA; comprobar el run activado por el commit `2a1c9a4c` antes de declarar R44 aprobado.
- Captura R43 inspeccionada: artefacto 18465574868; la escena sigue siendo un blockout low-poly. La prueba de presencia de elementos no sustituye una evaluación artística ni mediciones Android.
- R43 Godot validation run `53300209360`: SUCCESS.
- R43 visual capture run `53300134883`: SUCCESS, captura inspeccionada.
- GDExtension R42 run `53299753909` y R43 run `53300134896`: al último chequeo, sus jobs Android/Linux seguían en curso; no declarar éxito.
- Mantener separados: topología de ocho corredores validada, generador físico local probado, ocho carreteras regionales 3D todavía no construidas ni integradas.
- Biblia canónica intacta; rama `main`; sin APK de distribución.


### R44 — corrección de alcance de contadores

- Run `53300543529` falló en runtime por leer arrays locales de `_build_architecture()` desde `_ready()` (`facade_bands`, `balcony_slabs`, `industrial_pipes`). La importación/arranque inicial pasó, pero el script del sector no pudo cargar y streaming quedó sin ejecutar.
- Fix en `6c9c85a2fd09096cd03b6fb6bdfc6980d1d83510`: variables miembro `_facade_band_total`, `_balcony_total`, `_industrial_pipe_total`, asignadas tras construir los MultiMesh. Esperar una nueva validación Godot; no marcar R44 aprobada todavía.


## Ronda 45 — QA de perfiles urbanos ampliado

- R44 quedó validada por Godot 4.8: run `53300591126` SUCCESS, incluyendo arranque, streaming, continuidad local de carreteras e inventario de detalles para las seis ciudades.
- R45 amplía el inventario con `balcony_rail_instances`, emparejamiento de los MultiMesh de losas/barandillas y límites de altura de edificios frente al perfil canónico de cada ciudad.
- R45 añade comprobación de un hito arquitectónico identificativo por ciudad: Metrópolis (neón), Costa Azul (faro), Distrito Industrial (tanque), Sierra Norte (afloramiento rocoso), Valle del Desierto (duna) y Ciudad Antigua (arco de piedra).
- Commits de código R45: `63e41c27`, `7653e95d`, `8d4d0004`; workflows alineados en `7f20f2e1` y `b1c0d753`. Validación posterior al último cambio pendiente.
- Captura de run `53300591130`, artefacto `18466871466`, inspeccionada: confirma blockout jugable con vehículos/escena de carretera, pero todavía low-poly y sin calidad visual final. No declarar acabado artístico.
- GDExtension Android ARM64: run `53300591173` y nuevo run `53300742386` todavía en curso al último chequeo; SCons/ELF/artefacto pendientes.


## Ronda 46 — relieve procedural y carreteras adaptadas al terreno (2 de enero de 2027)

- Añadido `game/scripts/world/terrain_sector.gd`: terreno procedural por sector con perfiles diferenciados para las seis ciudades, muestreo determinista por posición longitudinal global derivada del índice/longitud de sector, malla de superficie y colisión trimesh.
- `city_sector.gd` instancia el terreno antes de la carretera; la carretera física ahora recibe nueve muestras de altura del terreno, y aceras/cordones se ajustan a la cota local. Las bases de edificios y niveles de fachada se apoyan en la elevación del terreno.
- `world_stream_smoke.gd` comprueba terreno y colisión en los seis perfiles, y exige relieve significativo en Sierra Norte. Workflow Godot actualizado para la aserción exacta.
- Esto es una primera capa de relieve procedural sectorial, no un heightmap/terreno regional final. No están definidos todavía los emplazamientos globales ni longitudes de los ocho corredores, por lo que no se han inventado coordenadas ni distancias.
- R45 Godot validation run `53300823765` SUCCESS: QA de seis ciudades, barandillas, alturas y landmarks pasó.
- GDExtension run `53300742386` seguía compilando SCons Android ARM64 y Linux al último chequeo; no declarar terminado.
- R46 debe validarse en CI antes de considerar aprobado el terreno. Biblia intacta; rama `main`; no APK de distribución.

- `game/scripts/world/regional_corridor.gd`: añadido constructor reutilizable para carreteras regionales curvas, con extremos de ciudad, puntos espaciales explícitos, hombros, líneas, guardarraíles, peralte, señalización de curva y colisión. El test usa una curva sintética de QA; no representa trazado canónico de ningún RTE.
- `terrain_sector.gd` calcula normales a partir del gradiente de altura; árboles, farolas, mobiliario y landmarks se apoyan ahora en la elevación local. Se eliminó duplicación de métricas del sector.

- Añadido `game/data/world/corridor_design_targets.json`: ocho fichas de corredor con tiempos y rangos de longitud provisionales derivados de los tiempos orientativos mm:ss y velocidad arcade media propuesta (140–170 km/h) del Volumen 6 de la Biblia. No son distancias medidas ni coordenadas finales. El smoke test comprueba que las ocho fichas coinciden con los extremos del grafo.

- Ajustados los normales de la malla ribbon de carretera a la pendiente local para evitar iluminación plana en subidas, bajadas y peraltes.

- Afinados los perfiles topográficos: Sierra Norte incorpora crestas y valles más marcados; Valle del Desierto añade ondulación de dunas; Costa Azul incorpora una caída costera gradual en el flanco exterior. Las seis ciudades conservan continuidad determinista entre sectores.

- Corregida la elevación de tuberías y carteles del Distrito Industrial para que partan de la cota real de cada edificio.
- Nueva validación Godot R46 en cola: run `53301736968` sobre commit `4cf25cf7`; comprobar también los cambios posteriores de tipado/relieve antes de cerrar la ronda.


### R46 — validación adicional de geometría regional
El constructor `NightlineRegionalCorridor` valida ahora que todos los puntos espaciales sean finitos y que no existan puntos consecutivos duplicados o casi duplicados (<1 cm). El smoke test añade un caso negativo para verificar el rechazo, además del caso curvo válido con colisión. Commits: `406e62897aa796c2169852e36a055e4a90fdb386`, `8e7eefc0d523e9e5275f094e995f045d9f588326`. CI de estos cambios pendiente. Los ocho trazados 3D siguen sin geometría canónica hasta aprobar anclajes globales.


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

- Se desarrolló el Atlas Maestro aprobado, sin cambiar la distribución: Metrópolis central, Costa Azul oeste, Distrito Industrial suroeste, Sierra Norte norte, Valle del Desierto este y Ciudad Antigua sureste.
- Marco global de diseño 13,5 × 11,5 km = 155,25 km², dentro del objetivo aprobado de 120–180 km². Las anclas y trazas son layout de implementación, no topografía real ni canon narrativo irreversible.
- Nuevos mapas: `docs/ATLAS_GEOGRAFICO_R50.svg` (seis ciudades/ocho rutas) y `docs/ATLAS_CIUDADES_R50.svg` (seis mapas urbanos con POI ya documentados).
- Nuevos datos: `game/data/world/world_geography_layout.json` y `game/data/world/city_district_layouts.json`.
- RTE-04 ahora tiene viaducto principal y subtramo de túnel de roca secundario, con fracciones 0,48–0,61 y 0,72–0,88. Se amplió `regional_corridor.gd` para construir y medir ambas estructuras de forma secuencial.
- Inspección de CI R49 detectó fallo de parseo en `corridor_structure.gd` dentro de `_make_bridge_rails()`; los cinco vectores se tiparon explícitamente. Commit: `9779db3bfc804b115832f29fa219d437852f011d`.
- Smoke test ampliado para comprobar mapa global, coherencia con el grafo, endpoints de rutas y estructura secundaria. CI posterior a estas modificaciones todavía debe finalizar e inspeccionarse.
- No se ha registrado aún la geometría local 3D en el marco global; no se han completado calles de ciudad ni probado vehículos finales/Android físico. Biblia intacta y sin APK.

### Addendum R50 — perfiles registrados en el marco geográfico

- Se integró el layout geográfico con los perfiles 3D: `get_world_registered_points()` remapea los puntos de cada corredor sobre la alineación mundial primaria, respetando su progresión de distancia.
- Se añadieron cotas compartidas de ciudad (MET 120 m, COS 8 m, IND 25 m, SIE 500 m, VAL 180 m, ANT 70 m) y corrección vertical suave para que todos los corredores conecten con el mismo nivel en cada ciudad.
- Los ocho perfiles registrados presentan pendientes máximas estimadas de 0,87%–10,37%, dentro del límite provisional de 12%; longitudes 3,345–5,785 km. La validación definitiva depende del CI Godot 4.8.
- RTE-04 ya contiene viaducto y túnel secundario de roca; sus ventanas no se solapan y el túnel comienza después de la transición de bioma.
- La red principal se consume en el runtime; las alineaciones alternativas siguen siendo datos/mapa, todavía sin mallas de carretera y colisión. Las calles internas de las seis ciudades también siguen pendientes.

### Addendum R50 — relieve y redes urbanas

- El marco global se corrigió a orientación norte-arriba para respetar el atlas: Sierra Norte norte, Costa Azul oeste, Distrito Industrial suroeste, Metrópolis central, Valle del Desierto este y Ciudad Antigua sureste.
- Se añadieron seis envolventes de relieve (cuenca urbana, costa/acantilados, llanura industrial, cordón montañoso, meseta/cañones y valle histórico) con bandas de elevación de diseño.
- Los seis planos urbanos ahora contienen redes esquemáticas de calles con superficie/tipo y POI documentados; no se consideran mallas 3D ni calles jugables hasta implementarlas y probarlas.
- Los perfiles regionales principales se registran en el marco global y comparten cotas de ciudad. Las alineaciones alternativas siguen solo como trazas documentadas.


---

## CORTE CONSOLIDADO DE CONTINUIDAD — R50 / 2 DE ENERO DE 2027

**Este bloque prevalece sobre estados antiguos de rondas anteriores cuando exista contradicción.** Los apartados anteriores se conservan como historial, no como estado actual.

### Punto exacto de reanudación
- Repositorio: `Yomboti/nightline-street-pursuit`.
- Rama única de trabajo: `main`.
- HEAD auditado: `e02c04e40b559aacda61535ae6514af19163ede6`.
- Motor de producción: Godot 4.8; renderer objetivo Mobile/Vulkan, pendiente de validación física en Android.
- Biblia maestra: `docs/Biblia del juego.txt`; SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`. Verificada intacta. No editarla sin autorización explícita.
- No crear ramas. No generar APK ni iniciar el workflow manual de distribución sin autorización.
- Dispositivo objetivo de prueba física: Xiaomi Mi 10T Pro M2007J3SG, Android 12 / MIUI 14, Snapdragon 865, Adreno 650, 8 GB RAM.

### Mapas que deben abrirse antes de modificar geografía

**Mapa geográfico global R50 (seis ciudades y ocho corredores):**

![Mapa geográfico global NIGHTLINE R50](ATLAS_GEOGRAFICO_R50.svg)

Archivo: [docs/ATLAS_GEOGRAFICO_R50.svg](ATLAS_GEOGRAFICO_R50.svg)

**Atlas urbano R50 (seis planos, calles esquemáticas y POI):**

![Atlas urbano de las seis ciudades R50](ATLAS_CIUDADES_R50.svg)

Archivo: [docs/ATLAS_CIUDADES_R50.svg](ATLAS_CIUDADES_R50.svg)

**Atlas Maestro original que gobierna la distribución:**
- [docs/ATLAS_MAESTRO_NIGHTLINE.md](ATLAS_MAESTRO_NIGHTLINE.md)
- [docs/ATLAS_MAESTRO_NIGHTLINE.svg](ATLAS_MAESTRO_NIGHTLINE.svg)

Los mapas R50 detallan y amplían el Atlas Maestro; no lo reemplazan. Mantener exactamente esta distribución: Metrópolis central, Costa Azul al oeste, Distrito Industrial al suroeste, Sierra Norte al norte, Valle del Desierto al este y Ciudad Antigua al sureste. No girar, reflejar ni reorganizar el mundo.

### Geografía aprobada y alcance real
- Objetivo de superficie aprobado en §21: 120–180 km², provisional y sujeto a rendimiento/streaming/tiempos de viaje.
- Envolvente R50 de diseño: 13,5 × 11,5 km = 155,25 km². Es un marco de layout; no demuestra que esa superficie esté completamente construida ni sea recorrible.
- Anclas verticales de diseño, no topografía real: Metrópolis 120 m; Costa Azul 8 m; Distrito Industrial 25 m; Sierra Norte 500 m; Valle del Desierto 180 m; Ciudad Antigua 70 m.
- Seis envolventes regionales: cuenca urbana; costa/acantilados; llanura industrial; cordón montañoso/bosque; meseta y cañones desérticos; valle histórico.
- Ocho corredores bidireccionales: RTE-01 Metrópolis–Costa Azul; RTE-02 Metrópolis–Distrito Industrial; RTE-03 Metrópolis–Ciudad Antigua; RTE-04 Metrópolis–Sierra Norte; RTE-05 Costa Azul–Distrito Industrial; RTE-06 Distrito Industrial–Sierra Norte; RTE-07 Sierra Norte–Valle del Desierto; RTE-08 Valle del Desierto–Ciudad Antigua.
- Datos urbanos verificados en R50: seis planos, 35 POI y 31 trazas de calles esquemáticas.
- Las redes de calles urbanas todavía son datos/cartografía, no mallas 3D con colisión ni calles jugables.
- Los perfiles principales de los ocho corredores se registran mediante `get_world_registered_points()` sobre alineaciones globales y ajustan sus cotas a anclas compartidas. Esto no equivale a demostrar que los ocho corredores estén instanciados, conectados y recorribles de extremo a extremo en la escena jugable.
- Las rutas alternativas aparecen en el layout y datos, pero todavía no tienen geometría vial 3D y colisión.
- El terreno procedural por sectores y la continuidad entre sectores de una misma ciudad no equivalen a un heightmap regional final ni a continuidad completa entre las seis regiones.
- RTE-04: viaducto principal en 0,48–0,61 y túnel de roca secundario en 0,84–0,95; el túnel secundario ya está descrito en el perfil de código. Confirmar CI/colisiones antes de declarar validación.
- Medidas estimadas de perfiles registrados: longitudes 3,345–5,785 km y pendientes máximas 0,87%–10,37%. Son resultados de cálculo independiente, no aprobación de CI ni validación de conducción.

### Índice de archivos de mapa, datos y runtime
- `docs/ATLAS_MAESTRO_NIGHTLINE.md` / `.svg`: referencia original de topología y distribución.
- `docs/ATLAS_GEOGRAFICO_R50.svg`: mapa global R50.
- `docs/ATLAS_CIUDADES_R50.svg`: seis planos urbanos R50.
- `game/data/world/world_geography_layout.json`: envolvente global, anclas, alineaciones primarias/alternativas y regiones de relieve.
- `game/data/world/city_district_layouts.json`: POI y redes esquemáticas locales de calles.
- `game/data/world/world_route_graph.json`: seis nodos y ocho conexiones bidireccionales.
- `game/data/world/corridor_design_targets.json`: objetivos y transiciones de corredor; no convertir rangos provisionales en distancias canonizadas.
- `game/scripts/world/corridor_spatial_profiles.gd`: ocho perfiles espaciales locales y registro en el marco global.
- `game/scripts/world/regional_corridor.gd`: constructor de carretera regional, colisión y estructuras primaria/secundaria.
- `game/scripts/world/physical_corridor.gd`: malla vial ribbon, arcenes, líneas, peralte, guardarraíles y colisión.
- `game/scripts/world/corridor_structure.gd`: puentes/túneles y elementos estructurales.
- `game/scripts/world/terrain_sector.gd`: relieve procedural sectorial y transición entre perfiles.
- `game/scripts/world/city_sector.gd` / `city_streamer.gd`: sectores urbanos, carretera sectorial, streaming y estadísticas.
- `game/tests/world_stream_smoke.gd`: pruebas automatizadas de streaming, mapas, perfiles, corredores y geometría.

### Estado de CI al corte
- HEAD actual auditado: `e02c04e40b559aacda61535ae6514af19163ede6`.
- La ejecución Pages `53308813487` sobre ese HEAD terminó SUCCESS; solo acredita Pages, no Godot, GDExtension ni juego Android.
- Las ejecuciones Godot `53308729454`, GDExtension `53308729473` y captura visual `53308729443` están asociadas al HEAD anterior `fc0a43a617b3d22e8baf79fa81b615cc04d044f1` y seguían QUEUED en la última consulta.
- Por tanto, R50 no tiene todavía validación final de Godot, GDExtension ni captura visual. Consultar workflows nuevos y sus logs/artifacts; no afirmar éxito por el mero hecho de que estén en cola.
- Una compilación cruzada Android ARM64 tampoco acredita instalación, arranque, rendimiento ni estabilidad en el Xiaomi físico.

### Pendientes que no deben perderse
1. Consultar CI de Godot, GDExtension y captura visual correspondiente al HEAD más reciente; revisar logs y artefactos, corregir fallos y repetir.
2. Inspeccionar la captura visual real antes de afirmar mejoras de calidad artística.
3. Integrar y probar en escena el mundo regional completo: instanciar los ocho corredores primarios con sus transformaciones globales, extremos, colisiones y transiciones; demostrar recorrido extremo a extremo.
4. Construir las ocho rutas alternativas como geometría 3D con colisión, streaming y conexiones verificadas.
5. Convertir las 31 trazas urbanas esquemáticas en calles físicas: intersecciones, cruces, aceras/cordones, materiales, colisiones, señalización y conexión con los POI, respetando el atlas.
6. Integrar las seis envolventes de relieve con terreno regional continuo; validar uniones entre ciudades y corredores, no solo entre sectores de una misma ciudad.
7. Verificar espacialmente puentes y túneles, incluidos los dos subtramos RTE-04; comprobar gálibo con vehículos finales, no solo con una envolvente genérica.
8. Validar streaming, memoria, FPS, temperatura, controles y recorrido real en Android físico.
9. Continuar GDExtension Android ARM64 y la integración de SYS-02/SYS-03/SYS-07; la fachada C ABI experimental y la validación Linux no equivalen a integración Android.
10. Mantener los sistemas narrativos, vehículos, economía, IA, misiones, audio/UI y entregables de Biblia trazados a sus IDs y requisitos; no declarar completos los sistemas parciales.
11. Recuperar fuentes originales SYS-01/08 ausentes antes de reconstruirlos; no inventar su contenido a partir de resúmenes.
12. Mantener §21 pendiente solo donde corresponda: nombre del protagonista, edades exactas y país/ubicación ficticia siguen pendientes; escala objetivo 120–180 km² aprobada; catálogo 80–120 vehículos ampliable aprobado; objetivo PEGI 12 / ESRB Teen aprobado. No reabrir decisiones aprobadas ni convertir objetivos provisionales en validación final.

### Protocolo obligatorio para el siguiente chat
1. Leer primero `docs/Biblia del juego.txt` y respetar su autoridad.
2. Leer este documento, `docs/CONTINUIDAD.md`, `docs/ESTADO_ACTUAL.md`, `docs/CHANGELOG.md` y `docs/REVISION_TECNICA_RONDA50.md`.
3. Abrir los cuatro mapas enlazados arriba (Atlas Maestro global/MD y SVG, Atlas geográfico R50 y Atlas urbano R50) antes de tocar la geografía.
4. Verificar el HEAD real de `main`, los workflows recientes y los archivos existentes; no fiarse de estados históricos ni duplicar trabajos.
5. Continuar en varias líneas de trabajo compatibles, priorizando cerrar mapas, relieve, carreteras y sus pruebas; mantener el registro de cada cambio.
6. En cada ronda, actualizar los cinco documentos de continuidad/revisión con SHA, commit, pruebas, artefactos, mapas, decisiones y pendientes.
7. Separar siempre DOCUMENTADO / IMPLEMENTADO / INTEGRADO / PROBADO EN CI / VALIDADO EN ANDROID.


---

## Continuidad — Ronda 51 (2 de enero de 2027)

### Punto exacto de reanudación
- Repositorio Yomboti/nightline-street-pursuit, rama única main.
- HEAD de código tras corrección QA: 0d666a55b0718485476223a922d782e5d4cdfc31.
- Registro §21 actualizado en commit documental dedef351a5f03b7e88e837a71d29a59442b172f1.
- Biblia maestra intacta: docs/Biblia del juego.txt, SHA 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368.

### Hallazgos y correcciones
- Run Godot #205 53308729454 detectó parse error por indentación en game/tests/world_stream_smoke.gd:923; corregido en ed6fccc6e54955b97e962dc2f41d756b88f6e031.
- Run Godot #206 53311508573: importación y arranque headless SUCCESS; smoke test falló en la aserción antigua que exigía que world_route_graph.json no tuviera global_coordinates.
- El JSON sí referencia correctamente game/data/world/world_geography_layout.json, acorde con R50 y con §21.4 ya aprobado como objetivo de escala. El test ahora valida esa referencia exacta en 0d666a55b0718485476223a922d782e5d4cdfc31.
- Próxima comprobación: ejecutar y revisar Godot #207 53311585774; GDExtension #176 53311585763 está en cola. Captura visual #158 53311508523 pendiente de finalización e inspección. No declarar éxito antes de los resultados.

### Decisiones §21 vigentes
- §21.4: objetivo de mundo 120–180 km², aprobado; sujeto a validación de streaming, tiempos y Android.
- §21.5: catálogo objetivo 80–120 vehículos, aprobado; ampliable posteriormente.
- §21.6: objetivo PEGI 12 / ESRB Teen, aprobado; clasificación oficial depende del contenido final.
- Los otros 13 puntos permanecen pendientes. La Biblia no se edita ni se reescribe para reflejar estas aprobaciones posteriores.

### Mapas y geografía que permanecen obligatorios
- Abrir docs/ATLAS_MAESTRO_NIGHTLINE.md y .svg antes de cambios geográficos.
- Mantener docs/ATLAS_GEOGRAFICO_R50.svg (marco 13,5 × 11,5 km) y docs/ATLAS_CIUDADES_R50.svg (seis planos urbanos) como desarrollos del Atlas Maestro, no sustitutos.
- Mantener norte-arriba y distribución fija: Sierra Norte norte; Costa Azul oeste; Distrito Industrial suroeste; Metrópolis centro; Valle del Desierto este; Ciudad Antigua sureste.
- Mantener ocho conexiones RTE-01..RTE-08. No declarar rutas alternativas físicas ni red urbana 3D hasta implementar y probar mallas/colisiones.
- R50 documenta 35 POI y 31 trazas de calles; estas trazas aún no son calles jugables.

### Siguiente trabajo técnico
1. Revisar CI #207 y corregir el siguiente fallo real, si aparece.
2. Inspeccionar artefacto de captura #158; separar calidad visual de éxito técnico.
3. Confirmar GDExtension Linux/Android ARM64 #176 y sus logs; no equiparar compilación cruzada con prueba en teléfono.
4. Integrar físicamente los ocho corredores principales y construir rutas alternativas con geometría/colisión.
5. Convertir las 31 trazas urbanas en calles 3D y enlazarlas con POI y corredores.
6. Validar uniones regionales, gálibos de vehículos, streaming, memoria, FPS y temperatura.
7. Mantener main, Biblia intacta, sin APK de distribución sin autorización.

Informe: docs/REVISION_TECNICA_RONDA51.md.


### Addendum R51 — cierre de smoke test Godot
- Godot #209 `53311775191` terminó SUCCESS sobre el código de `76ac27950f6658ed09cf590efab72d4e09da5f47`. Importación, arranque, script checks y smoke test completo pasan.
- La secuencia de fallos fue: parseo/indentación en #205; aserción antigua de coordenadas en #206; pendiente del perfil sintético de QA y texto desactualizado del workflow en #208. Se corrigió cada problema con commits separados; #209 confirma el workflow actualizado.
- Captura visual #160 `53311707200` SUCCESS, artefacto `18471521723`. PNG inspeccionado: blockout urbano nocturno, carretera y HUD; no demuestra calidad artística final ni muestra el coche en el frame. Render llvmpipe de CI, no benchmark Android.
- GDExtension #177 `53311707229` seguía en progreso al último chequeo; Linux está compilando GDExtension y Android ARM64 está construyendo bibliotecas. No declarar integrada hasta carga/runtime y arquitectura.
- Inspección de arquitectura: `world_director.gd` mantiene grafo y transición de perfiles, no instancia los ocho corredores en la escena principal; `city_streamer.gd` crea carreteras locales rectas por sector. Próximo bloque de trabajo: diseñar integración regional con streaming y coordenadas globales, sin cargar toda la red indiscriminadamente en Android; luego convertir las trazas urbanas documentadas en geometría/colisión sin inventar escala interna.
