# NIGHTLINE: STREET PURSUIT — Estado actual

**Corte:** 1 de enero de 2027  
**Rama:** main  
**Fuente canónica:** Biblia del juego.txt  
**SHA de la Biblia:** 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368

## Dirección aprobada

- Mundo abierto grande con seis ciudades completas conectadas.
- Android prioritario.
- **Motor principal:** Godot 4.8 estable.
- **Renderizador principal:** Mobile (Vulkan), sujeto a validación física y perfiles escalables.
- **Unity 6.7 LTS + URP:** dirección anterior sustituida por aprobación explícita; conservar fuentes y documentos como histórico.
- **Unreal Engine 5:** pausado como alternativa futura; no se elimina el trabajo previo.
- Campaña y mundo abierto offline.
- Núcleo C++20 portable, sin dependencia de Unity ni UE5.
- La Biblia es la autoridad; las 16 decisiones de §21 siguen pendientes.

## Estado de transición de motor

- **Motor activo:** Godot 4.8, proyecto en `game/`.
- **Renderer:** Mobile/Vulkan configurado; compatibilidad, rendimiento y temperatura aún requieren prueba en Android físico.
- **Unity 6.7 LTS + URP:** histórico; no continuar producción Unity.
- **Unreal Engine 5:** pausado como alternativa futura.
- **WebView/Canvas:** prototipo heredado, no arquitectura final.
- **Conducción:** existe una primera implementación arcade provisional en `game/scripts/main.gd`, con aceleración, freno, reversa, dirección, drift, cámara chase y HUD táctil. No equivale al SYS-01 canónico ni reemplaza fuentes originales ausentes.
- **Validación Godot:** CI run `53207988460` (#24, commit `77f1e5d878aa201f60953a24d9f905c50d970ee4`) SUCCESS; importación, arranque headless, streaming, avance con acelerador y perfiles gráficos comprobados. Las runs #7 y #20–#22 detectaron errores que fueron corregidos; consultar `docs/REVISION_TECNICA_RONDA19.md`.
- **Diagnóstico Godot:** Autoload `NightlineLog` en `game/scripts/diagnostics/nightline_session_log.gd`; crea logs locales por sesión y registra inicio, plataforma, dispositivo, pausa/reanudación, telemetría y cierre. CI de importación/arranque aprobada; falta verificar escritura/ciclo de vida en Android real. No captura crashes nativos ni todos los errores internos del motor.
- **Streaming:** `NightlineCityStreamer` mantiene seis sectores activos alrededor del jugador, generados con MultiMesh y liberados fuera de ventana. Smoke test headless aprobado; no son todavía las seis ciudades canónicas completas.
- **Perfiles gráficos:** Autoload `NightlineGraphics` ofrece Ultra/Alto/Equilibrado/Rendimiento (escala 3D 1.00/0.92/0.82/0.72); no recorta contenido. Persistencia local y cambio de perfiles verificados en CI.
- **Núcleo C++20:** se conserva independiente; todavía no hay GDExtension Android integrada.

## Estado técnico del núcleo portable

### SYS-02 — Tráfico civil
- Implementado en C++20: reglas iniciales de capacidad, spawn frontal, señalización de carril, cues de cruce y protección en curva ciega.
- Probado en CI: Debug y Release, CTest aprobado; existe fachada C experimental parcial.
- En Godot: cuatro vehículos ambientales de demostración, sin IA, no conectados a SYS-02.
- Pendiente: GDExtension Android, pooling real, IA de circulación, carriles, semáforos, pilotos espontáneos y perfilado Android.

### SYS-03 — Policía / Heat
- Implementado en C++20: tabla Heat 1–5, fases, enfriamiento, escondites, regla de taller, anti-spawn, bloqueo señalizado y condición de arresto.
- Probado en CI: Debug y Release; fachada C ABI experimental aprobada.
- Pendiente: GDExtension Android, IA espacial, patrullas reales, cámaras, bloqueos, HUD y eventos narrativos.

### SYS-07 — Guardado
- Implementado: núcleo C++20 portable, tres ranuras, CRC32, temporales, .bak, espejos y migración delegada.
- Probado: round-trip, independencia de slots, ajustes separados, restauración fallida, persistencia de migración y recuperación de respaldos.
- Pendiente: fachada C ABI completa, GDExtension/Android, sincronización durable, autosave conectado y QA Android real.

## Build integrado

- core/CMakeLists.txt añade save, traffic, police e interop experimental SYS-03.
- Build CI conjunto Debug y Release: 4/4 pruebas aprobadas en cada configuración (run 53176284133).
- CI run 53169782147 del build unificado: Debug y Release success.
- Corrección SYS-02 de reutilización de slots: CI run 53169902379 detectó que faltaba publicar el guard de coordenadas NaN. Corregido en commit 1ca426c; CI run 53170009629 finalizado: Debug y Release success.

## Fuentes históricos

Los paquetes de rondas anteriores se comunicaron, pero sus fuentes originales SYS-01/08 no se encontraron en el árbol auditado. No reconstruirlos de memoria ni declarar integración; recuperar los ZIP/fuentes originales antes de importarlos.

## Automatización y entregas

- Workflow Core C++ tests configura, compila y prueba el núcleo completo.
- El workflow APK permanece manual (workflow_dispatch); no iniciar builds APK sin autorización.
- No se modificó la Biblia ni se cerró ninguna decisión §21.
- No se creó proyecto Unity, no se ejecutó Unity Editor ni se generó APK en esta ronda.

## Próximos trabajos Godot

1. Mejorar la conducción y crear pruebas de aceptación trazadas a SYS-01, sin fijar coeficientes ausentes ni sustituir las fuentes originales.
2. Sustituir los coches ambientales por una integración real del núcleo SYS-02 cuando GDExtension Android esté lista.
3. Ampliar el streaming a sectores con datos de distrito/ciudad definidos desde la Biblia, persistencia de IDs y métricas de memoria; el prototipo actual mantiene seis sectores activos.
4. Crear perfiles gráficos Android (alto, medio y bajo) sin recortar contenido; medir Mobile/Vulkan en dispositivo físico.
5. Diseñar y compilar GDExtension Android arm64 para SYS-02/SYS-03/SYS-07, con pruebas de ABI, ciclo de vida y errores.
6. Recuperar los fuentes originales SYS-01/08/09 antes de declarar esos sistemas integrados.
7. Construir las seis ciudades completas y conectadas, campaña y eventos conforme a la Biblia; el sector procedural actual es solo infraestructura de prueba.
8. Verificar logger, controles y rendimiento en Android físico; no generar APK de distribución sin autorización.


## Ronda 11 — trabajo paralelo de diagnóstico y auditoría de sistemas

- Logger: corregida la política de retención para conservar 10 sesiones completas, agrupando todas las partes rotadas por sesión; deja de borrar por un número arbitrario de archivos.
- Diagnóstico: añadido `NightlineLogCatalog`, API de solo lectura para enumerar logs recientes y abrir un archivo con validación de ruta dentro del directorio privado.
- Exportación/compartir: sigue pendiente; requiere integración Android segura y UI dentro del juego.
- SYS-04/SYS-05: auditoría literal de la Biblia. Se detectó diferencia entre cuatro ajustes SYS-04 (Calle/Drift/Agarre/Recta) y tres configuraciones SYS-05 (Carrera/Drift/Persecución). No se fusionan ni se resuelve por suposición.
- Unity: fuentes añadidas, todavía sin proyecto Unity compilable; no se han ejecutado pruebas de Editor ni Android.
- Biblia intacta; 16 decisiones §21 siguen pendientes. No se generó APK.


## Ronda 12 — trabajo paralelo de contratos y trazabilidad

- Diagnóstico: NightlineLogCatalog.ReadLogFile limita la lectura por defecto a 512 KiB y permite solicitar hasta 5 MiB, el máximo de una parte del logger. Rechaza archivos mayores en vez de cargarlos sin límite.
- Interoperabilidad: añadido contrato preliminar C ABI/P/Invoke para Unity ↔ C++ con reglas de tipos, memoria, errores, handles y responsabilidades por sistema. No existe bridge implementado.
- SYS-07: añadido mapa de disparadores de autosave (evento, compra/venta, cambio de configuración, coleccionable y salida de taller) y condiciones de guardado manual.
- SYS-01: añadida matriz de trazabilidad de conducción, superficies, drift, nitro, calor y reset basada en la Biblia; no sustituye el fuente original ausente.
- Sin proyecto Unity, compilación Unity ni pruebas Android. No se generó APK. Biblia intacta.

## Ronda 13 — endurecimiento y preparación de producción

- Logger: cada registro se limita a 64 Ki caracteres antes de escribir; evita que una sola excepción enorme exceda el tamaño nominal de parte.
- Catálogo: lectura de archivo estrictamente limitada a 512 KiB por defecto / 5 MiB máximo, detectando crecimiento concurrente del log activo.
- SYS-03: se validan entradas finitas para distancia de aparición y muestras temporales/velocidad; pruebas añadidas para NaN e infinito.
- Auditoría: SYS-02 y SYS-03 son módulos parciales sin IA espacial completa. SYS-07 no garantiza durabilidad Android hasta implementar sincronización nativa y QA de interrupción.
- Escena vertical: especificación técnica en docs/ESCENA_VERTICAL_UNITY.md; todavía no existe escena ni proyecto Unity ejecutable.
- Android heredado: MainActivity.kt usa WebView y carga assets/index.html; se clasifica como prototipo antiguo, no como arquitectura final.
- Resultado de CI de los cambios C++: pendiente de consultar. No Unity build, no pruebas Android físicas, no APK. Biblia intacta.

### Verificación CI Ronda 13

- GitHub Actions Core C++ tests, run 53174861323: Debug SUCCESS y Release SUCCESS para los módulos C++ portables del árbol core (SYS-02, SYS-03 y SYS-07).
- La ejecución no representa compilación Unity, plugin C ABI, integración Android ni prueba física.

## Ronda 14 — guardado, HUD e interoperabilidad

- SYS-07: validación de Slot 1–3, tamaños y cantidades antes de serializar, validación post-migración y límite de ajustes. Nuevas pruebas para ranuras inválidas, payload excesivo, migración bloqueada sin alterar datos anteriores y recuperación desde CRC inválido.
- CI run 53175708554: Debug SUCCESS y Release SUCCESS. Run 53175592566 falló inicialmente por helper no usado; corregido y validado en seguimiento.
- SYS-08: matriz documental en docs/SYS-08_HUD_INPUT_TRAZABILIDAD.md. No hay UI Unity implementada.
- Interop: docs/CONTRATO_INTEROP_UNITY_CPP.md ampliado; sin C ABI, plugin ni P/Invoke.
- Fuentes históricas SYS-01 VehicleCore y SYS-08/09 no localizadas en el árbol actual.
- No Unity build, no Android físico, no APK. Biblia sin cambios.

### Verificación adicional Ronda 14

- GitHub Actions run 53175862030, commit 357d3f253afd61054f8c32e9e6b1d90cf2055a9a: Debug SUCCESS y Release SUCCESS.
- Incluye rechazo de migrador que genera payload fuera de límites, preservación del guardado anterior y recuperación por CRC inválido desde .bak.
- Este resultado cubre el núcleo C++ portable, no Unity ni Android físico.

### Trabajo paralelo SYS-01 — Ronda 14

- Añadido docs/SYS-01_PLAN_PRUEBAS_CONDUCCION.md con casos de aceptación para clases/tracciones, superficies, transmisión, frenada, drift, nitro, calor, colisiones, reset y asistencias.
- El plan no es implementación de física ni reemplaza el fuente histórico SYS-01 ausente.

## Ronda 15 — fachada experimental C ABI para SYS-03

- Añadido `core/interop/` con interfaz C experimental versión 1 y handles opacos para tráfico (SYS-02) y policía (SYS-03).
- La fachada expone operaciones iniciales de tráfico (spawn/add/deactivate/evaluate/count) y policía (update/arrest); usa DTOs con `struct_size`, tipos de ancho fijo, UTF-8 + longitud y códigos de estado.
- Se rechazan Heat/capacidad inválidos, estructuras cortas, flags fuera de 0/1, UTF-8 inválido y punteros requeridos nulos. Las excepciones quedan contenidas en la frontera. La cabecera pública también se comprueba con compilador C11.
- Añadido `NightlineInteropTests` al CMake integrado.
- CI run `53176762180`: Debug SUCCESS y Release SUCCESS para SYS-02/SYS-03/SYS-07 y las fachadas experimentales.
- El proyecto CMake ahora habilita C y C++; `CAbiHeaderSmoke.c` compila el encabezado público como C11. CI run `53176928250`: Debug SUCCESS y Release SUCCESS, con CTest completo.
- Estado: fachada C++ nativa implementada y probada en CI; no es plugin Android ni integración Unity. No P/Invoke, no NDK arm64, no prueba física.
- SYS-02 y SYS-07 siguen sin fachada C ABI. No se fijó ABI de producción ni threading concurrente.
- La Biblia no se modificó. Sin proyecto Unity, sin APK y sin build Android.


## Auditoría Ronda 16 — verificación de todo el repositorio y experimento Godot

- HEAD de `main`: `c71b390923dae92943cf9cba010ce3ce5777f9c1`; árbol recursivo 105 entradas, sin truncamiento.
- Biblia intacta: SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`.
- CI C++ #31, run `53176928250`, commit de código `1ae72483bbe9799cd57f44d31c025c1aa74bcd62`: Debug/Release SUCCESS; no equivale a Unity/Android físico.
- Hallazgo nuevo: rama aislada `godot-proof`, HEAD `f7300323b9a1fc8aef6e4d11536b54e2e8c0d3c6`; Godot 4.8 exportó APK Debug firmado en GitHub Actions. Runs #10–#12 SUCCESS; run #12 `53190116279`; APK ~53 MiB; artefacto ZIP 55,036,280 bytes, vence 2027-04-01.
- El prototipo Godot no ha sido instalado/ejecutado en Android físico; el log ADB indica que no hay daemon/dispositivo. La escena aún es demostración automática, no conducción controlable.
- Esta prueba no cambia la decisión aprobada Unity 6.7 LTS + URP. No fusionar ramas ni sustituir motor sin aprobación expresa.
- Confirmadas ausencias: proyecto Unity ejecutable, adaptador C#/P/Invoke, plugin Android, fuentes históricos SYS-01/08/09. Logger Unity no compilado ni probado.
- Se confirma pendiente la contradicción SYS-04/SYS-05 y las 16 decisiones §21.
- Informe completo: `docs/REVISION_TECNICA_RONDA16.md`.


## Ronda 17 — cambio aprobado a Godot y primera base jugable

- El responsable aprobó explícitamente Godot 4.8 como motor principal de NIGHTLINE. Unity deja de ser la ruta de producción; UE5 permanece pausado.
- Se incorporó el proyecto Godot al árbol de `main`: `game/project.godot`, escena principal, icono y preset Android. La Biblia permanece intacta (SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`).
- El proyecto usa renderer Mobile/Vulkan como objetivo gráfico principal para Android moderno; compatibilidad real, estabilidad térmica y rendimiento aún requieren pruebas en dispositivo.
- Se sustituyó el avance automático por un controlador arcade provisional: aceleración, frenado, reversa, dirección, freno de mano/drift, cámara chase y HUD de velocidad.
- Se añadieron controles táctiles en pantalla y entradas de teclado para pruebas de escritorio; marcas viales y faros delanteros.
- La física es un prototipo independiente, no el SYS-01 histórico. No se inventa ni se declara recuperada la fuente original VehicleCore.
- Añadido workflow `.github/workflows/godot-validation.yml`: importa el proyecto y ejecuta la escena headless; guarda logs como artefacto. No exporta APK automáticamente.
- Estado de validación: workflow creado; resultado remoto pendiente de consultar. No se afirma aún que GDScript compile o que el juego arranque correctamente.
- Aún no probado: instalación/arranque en Android físico, controles táctiles en teléfono, FPS sostenidos, GPU, memoria, temperatura, input real, audio, colisiones ni física completa.
- Siguiente: corregir errores de CI, estabilizar conducción/cámara, implementar colisiones y superficie, añadir perfiles gráficos, instrumentación de logs y preparar primera prueba Android solo cuando se autorice.


## Ronda 18 — motor Godot y logger

- Godot 4.8 es el motor principal; Unity queda histórico y Unreal Engine 5 pausado.
- Añadido Autoload NightlineLog con registro local de sesión, ciclo de vida y telemetría explícita.
- CI run 53206275095: SUCCESS en importación y arranque headless. No es prueba Android física.

## Ronda 19 — conducción, streaming y perfiles

- Conducción arcade provisional: deriva lateral, inclinación/cabeceo visual, rotación de ruedas, contacto con tráfico y límites de calzada. No es SYS-01 final.
- Cuatro vehículos ambientales de prueba; no son IA SYS-02.
- Streaming modular: seis sectores cargados alrededor del jugador, edificios MultiMesh, calzada, aceras, ventanas emisivas, farolas y marcas viales.
- Perfiles de escala 3D persistentes: Ultra 1.00, Alto 0.92, Equilibrado 0.82 y Rendimiento 0.72. No reducen contenido.
- Smoke test headless comprueba seis sectores, presencia de cuatro vehículos, movimiento con acelerador y cambios de perfil.
- CI Godot run 53207988460 (#24) SUCCESS y run 53208079833 (#26) SUCCESS. El run #25 falló por aserción CI desactualizada y fue corregido.
- Plan de integración C++: docs/PLAN_GDEXTENSION_GODOT_ANDROID.md. Aún no existe GDExtension, binding godot-cpp ni biblioteca Android arm64; SYS-07 carece de fachada C ABI.
- No se ha probado en Android físico, no hay mediciones térmicas/FPS sostenidos y no se ha generado APK de distribución.
- Biblia intacta: SHA 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368. Las 16 decisiones §21 siguen pendientes.

## Actualización Ronda 20 — 1 de enero de 2027

- Streaming bidireccional instrumentado con contadores de creación/liberación/pico; smoke test headless ampliado para ida, vuelta y coordenadas negativas.
- Godot CI run `53208469197` (#28): SUCCESS.
- Núcleo C++ preparado para enlace en biblioteca compartida con PIC y target `NightlineExtensionLinkSmoke`; falta confirmar CI C++ de este target.
- No hay todavía GDExtension Android ni prueba en dispositivo. La Biblia permanece intacta (SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`).
- Informe: `docs/REVISION_TECNICA_RONDA20.md`.

## Actualización Ronda 21 — 1 de enero de 2027

- Prueba de determinismo procedural añadida: los sectores con mismo seed/índice deben reproducir los transforms de sus edificios.
- Godot Actions #33 `53209895735`: SUCCESS tras corregir los fallos de la prueba inicial.
- Núcleo C++ y enlace compartido: Actions #32–#34 Debug/Release SUCCESS.
- godot-cpp oficial evaluado; API objetivo 4.8, pendiente fijar revisión inmutable y probarla antes de añadir dependencia.
- No hay todavía GDExtension Android ni validación física. Biblia SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`, intacta.
- Informe: `docs/REVISION_TECNICA_RONDA21.md`.


## Actualización Ronda 22 — 1 de enero de 2027

- QA streaming ampliado a saltos largos y frontera negativa exacta -64 m; Godot run #37 `53212987004`: SUCCESS. Run #34 falló por expectativa de contadores y se corrigió.
- Fijado `godot-cpp` 10.0.1-stable SHA `7d69bf214ce5f4bd2a75ce9047f606bdd536e679`, MIT, API 4.8.
- Scaffold GDExtension Linux x86_64 creado: clase `NightlineNativeBridge`, descriptor Linux y prueba de ABI. CI CMake del núcleo pasó; compilación SCons/carga pendientes al corte.
- No hay todavía integración SYS-02/SYS-03 en gameplay, GDExtension Android arm64, ni fachada C ABI SYS-07.
- Firma: el módulo Gradle heredado `com.yomboti.nightline` está en `versionCode=1` y compila `assembleDebug`; no es release Godot estable. El proyecto Godot aún no tiene export preset Android. No crear clave ni APK oficial hasta inspeccionar el certificado instalado.
- Informe `docs/REVISION_TECNICA_RONDA22.md`; política de firma `docs/ANDROID_RELEASE_SIGNING.md`.
- Biblia SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`, intacta; §21 sigue abierto.


## Actualización Ronda 23 — 1 de enero de 2027

- Godot run #39 `53213639203`: SUCCESS; incluye prueba de que moverse dentro del mismo sector no genera churn de streaming.
- Diagnóstico de GDExtension: carga fallaba por símbolo indefinido `TrafficSystem::canSpawn`. Corregido enlace estático en SConstruct, orden interop→police→traffic, `--no-undefined` y chequeo `ldd -r`.
- GDExtension run #8 `53213639231` estaba en SCons al corte. La carga todavía no se declara aprobada; runs anteriores fallaron y están documentados.
- Workflow ampliado para compilar el núcleo CMake completo y ejecutar CTest; resultado de esa ampliación pendiente.
- `.gitignore` actualizado para artefactos/cache de Godot y GDExtension.
- No Android arm64, no preset Android, no firma de producción, no APK de distribución. Certificado del APK instalado pendiente.
- Informe `docs/REVISION_TECNICA_RONDA23.md`; Biblia SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`, intacta; §21 abierto.



## Ronda 24 — 1 de enero de 2027

- C++ CI run #41 `53213817066`: SUCCESS en Debug/Release, compilación de módulos portables y CTest.
- GDExtension run #8 `53213639231`: SCons compiló; `ldd -r` no reportó símbolos indefinidos ni bibliotecas faltantes. Godot abortó con código 134 durante la importación headless antes del smoke test; causa no determinada.
- GDExtension run #11 `53213817121` seguía en SCons al último chequeo; no declarar resultado final.
- Godot run #39 `53213639203`: SUCCESS en QA streaming same-sector.
- Actualizado `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md` para reflejar el pin real y la incidencia de carga.
- Sin integración SYS-02/SYS-03 en gameplay, sin Android arm64 y sin prueba física. Biblia intacta; no APK de distribución.
- Informe: `docs/REVISION_TECNICA_RONDA24.md`.



## Ronda 25 — evidencia visual y estado de CI (1 de enero de 2027)

- Escena actual verificada por código: calle nocturna, niebla, carretera/aceras, edificios MultiMesh, ventanas cian emisivas, farolas cálidas, coche provisional, cámara de seguimiento, HUD táctil y cuatro vehículos ambientales. Es un prototipo técnico, no el arte final ni las seis ciudades completas.
- Añadido workflow `.github/workflows/godot-visual-capture.yml` para capturar el proyecto real en CI con Xvfb + Vulkan Mesa/Lavapipe y producir PNG/OGV/log. La primera ejecución falló por ruta fija del ICD. La segunda `53214646877` renderizó 90 frames en Vulkan/Lavapipe pero FFmpeg falló por buscar el vídeo en la carpeta equivocada; corregido en commit `8c10f20dad8a061f73cb5ae06aa09fcd0d325686`. Tercera ejecución `53214780589` en curso; PNG aún no verificado.
- Core C++ run `53213817066` (#41): SUCCESS. GDExtension run `53213817121` (#11): compilación SUCCESS, pero el editor Godot abortó durante importación headless con código 134. Workflow separado en importación sin descriptor y prueba de carga runtime; seguimiento #12 `53214677443` en curso.
- Informe: `docs/REVISION_TECNICA_RONDA25.md`. Biblia intacta; no APK de distribución ni prueba física Android.



## Ronda 26 — captura auténtica conseguida (1 de enero de 2027)

- Visual Capture #3 `53214780589`: SUCCESS. Artefacto `nightline-current-visual-capture` (ID `18431627801`) incluye PNG 1920×1080, OGV y log; PNG descargado y revisado.
- La imagen muestra el prototipo Godot real: coche provisional, otro vehículo ambiental, calle nocturna, edificios, ventanas azules, farolas y controles táctiles.
- Renderer de CI: Vulkan Forward Mobile sobre llvmpipe software. Grabación 90 frames a 30 FPS. El tiempo GPU de llvmpipe no representa el rendimiento del teléfono.
- GDExtension seguimiento #12 `53214677443` aún estaba compilando al último chequeo; no se declara carga aprobada.
- Informe `docs/REVISION_TECNICA_RONDA26.md`. Biblia intacta; no APK release ni prueba física Android.

- QA GDExtension ampliado a 64 instancias RefCounted con comprobación ABI=1; workflow actualizado para exigir el marcador. Commits `34da45c5c22802a0efe66a891fdb9359575e3765` y `a3bbfc358b4a313b41a6e7d7672d5da5a6a798de`; CI pendiente.

- Godot validation #40 `53215046408`: SUCCESS (importación, arranque, escena y streaming). Visual Capture #4 `53215046428` en curso; GDExtension #13 `53215046555` y #14 `53215054209` en curso; #14 incluye la aserción de lifecycle 64 instancias. Ningún resultado GDExtension runtime aprobado aún.

- Workflow GDExtension actualizado para ejecutar SCons con `-j2` y evitar compilación serial innecesariamente lenta; commit `c6c690395b80242b38441424e34481a61c7978ea`. Nueva validación pendiente.


## Ronda 27 — prioridad de calidad visual y mundo urbano (1 de enero de 2027)

- Se reconoce que el prototipo visual anterior no representa un mundo abierto terminado ni calidad de producción.
- `game/scripts/world/city_sector.gd` amplía la composición: edificios con variación determinista, ventanas ancladas a fachadas, pilastras, rótulos, equipos de azotea, aceras, bordillos, señalización, bolardos, bancos, papeleras, farolas y árboles.
- Elementos repetidos agrupados mediante MultiMesh; se añade `get_visual_stats()` y QA de inventario visual mínimo.
- Es una primera mejora de bloque urbano, no seis ciudades completas. Topología, distritos, perfiles visuales específicos, carreteras regionales, intersecciones, puentes, túneles, hitos y assets artísticos siguen pendientes.
- Biblia intacta (SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`). Sin APK de distribución.


### Ronda 27 — ampliación paralela de vehículo y render
- Escena: glow moderado, ACES, ajustes de contraste/saturación, niebla suavizada, faros y pilotos emisivos, underglow revisado y cámara con clipping más amplio.
- Conducción: centros metálicos de rueda, ruedas y faros en tráfico ambiental provisional.
- Streaming: agregado de inventario visual de sectores activos; perfiles gráficos exponen lista y escala activa.
- QA amplía comprobaciones de luces, detalle de tráfico y agregado de 108 edificios / 48 farolas / 48 árboles para seis sectores.
- Estos cambios mejoran lectura visual pero no convierten placeholders en assets finales ni completan las seis ciudades.


### Ronda 27 — segunda ampliación
- Pilotos traseros dinámicos al frenar, usar freno de mano o circular marcha atrás.
- Registro agregado `CITY_VISUAL` para inventario de sectores activos.
- QA de perfiles gráficos ampliado con disponibilidad y escala activa.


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

## Ronda 29 — estado de corrección
- Corregida la inferencia de tipos de `x`/`z` en `game/scripts/content/vehicle_visual_factory.gd` mediante tipos explícitos `float`.
- Commit publicado en `main`: `0089aad4af3afa890c05b98e1617d06b8d3e1000`.
- El commit anterior tuvo fallo Godot y captura visual por el parse error del factory. El nuevo estado está pendiente de validación CI.
- CAR-01..CAR-04 siguen siendo blockouts procedurales; no modelos finales. Seis perfiles urbanos regionales no equivalen todavía al mapa completo. EV-11..EV-15 están estructurados, pero no son misiones runtime completas.
- GDExtension/Android físico y firma permanente de APK siguen pendientes. Biblia sin cambios.

### Ronda 29 — segunda corrección QA
- El log del commit `0089aad4af3afa890c05b98e1617d06b8d3e1000` confirmó que el parseo y arranque principal ya pasan; el fallo restante era una aserción `grep` desactualizada en el workflow de streaming, no un fallo del smoke test.
- Actualizado `.github/workflows/godot-validation.yml` con el texto real emitido por la prueba. Commit: `dc179e1645e7fa5e6e4fa4bf3785eb5d31da05b1`. Pendiente nuevo CI.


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
- Atlas maestro Markdown/SVG y grafo JSON creados desde el Volumen 6.
- Añadido módulo NightlineWorldRouteGraph: carga JSON, valida IDs/extremos/bidireccionalidad/conectividad y busca rutas topológicas BFS.
- QA world_stream_smoke incorpora validación de las seis ciudades y ocho corredores. CI pendiente de resultado.
- Esto no implementa aún carreteras 3D, navegación local, streaming interurbano ni un mundo físicamente recorrible.
- §21 sigue abierto; no se inventan escala, coordenadas ni distancias. Biblia intacta.


## Ronda 32 — conexiones, carreteras físicas y clima
- Se añadieron los módulos `world_director.gd`, `physical_corridor.gd` y `climate_controller.gd`.
- El director regional carga el grafo de seis ciudades/ocho corredores, valida rutas topológicas y coordina el cambio de perfil de ciudad y clima.
- El constructor de corredores crea tramos de carretera orientados por puntos locales y añade StaticBody3D/CollisionShape3D para colisión física.
- El clima incluye ciclo horario dinámico de 36 minutos, hora cinematográfica bloqueable, lluvia, polvo, niebla, visibilidad y grip regional interpolado.
- La escena principal incorpora director y clima; el controlador de conducción consulta la adherencia meteorológica.
- QA ampliado para comprobar ruta MET→VAL, niebla/grip de Sierra Norte y generación de malla/colisión de carretera. Verificar resultado de CI antes de declarar aprobado.
- Límite: todavía no están trazados los ocho corredores en geometría 3D ni existen seis ciudades completas recorribles. El constructor espera puntos locales de diseño; §21 sigue abierto y no se inventan coordenadas ni kilómetros. Biblia intacta; no APK.


## Seguimiento de R32 — QA

- Aclaración canónica: §21 de la Biblia es la tabla de seis cuestiones pendientes (protagonista, edades, país/ubicación ficticia, escala km, número de vehículos y clasificación por edades). No es una decisión de coordenadas/conexiones. Las opciones recomendadas son `[PROPUESTA]`, no aprobadas.
- Run Godot `53232427160` falló por una cadena `grep` obsoleta en el workflow, no por la prueba de clima/corredor: el log confirma grafo de seis ciudades/ocho corredores, perfil Sierra Norte, grip `0.88` y colisión de carretera. La prueba final completó, pero el workflow no pasó porque esperaba el mensaje antiguo.
- Corregida la cadena de aceptación y añadido test de `WorldDirector.travel_to_city()` ida/vuelta MET↔SIE. Commits `9cdf7da8ed602dc537128b0495cf26d3ef35e237` y `5781e307f1ba31b3c3004fdf3359b821e1969298`. Nueva ejecución pendiente de verificación.
- GDExtension run `53232427165` estaba en compilación al último chequeo. No está validada aún.
- Límite: cambio de perfil/streaming local no representa todavía carreteras 3D continuas ni mundo global transitable.


## Ronda 33 — estado de decisiones §21

- Aprobado: protagonista seleccionable hombre/mujer; edad 30 años; territorio ficticio inspirado en lugares reales con realismo visual; escala objetivo del mundo abierto **120–180 km²**.
- La escala es un objetivo de planificación, no una medición del prototipo ni un mapa terminado. Depende de validación de streaming, densidad, tiempos de viaje y rendimiento en Godot 4.8/Android.
- Pendiente: número final de vehículos y clasificación por edades.
- La Biblia del juego permanece intacta. El registro externo está en `docs/DECISIONES_APROBADAS_SECCION_21.md`.


## Ronda 34 — estado vigente del mundo (2 de enero de 2027)

- Navegación lógica: el grafo de seis ciudades/ocho corredores se carga y valida en Godot. Ahora resuelve secuencias de corredores con orientación y metadatos de carretera principal, alternativa y transición.
- Director regional: NightlineWorldDirector.get_corridor_route() expone el plan de corredores al runtime. El cambio de ciudad sigue siendo cambio de perfil/streaming, no un viaje físico continuo.
- Streaming: conserva sectores procedurales locales; la red de sectores todavía no representa un territorio global de 120–180 km².
- Carreteras: existe un generador local de segmentos y colisión a partir de puntos; no están trazadas las ocho rutas físicas regionales.
- Clima: existen perfiles regionales, ciclo horario, lluvia/polvo/niebla y grip conectado al controlador de conducción; requiere QA adicional y prueba Android física.
- Arte: el mundo continúa siendo prototipo/blockout en partes; no declarar seis ciudades completas ni calidad final.
- Decisiones §21 aprobadas: protagonista hombre/mujer seleccionable; 30 años; territorio ficticio realista; objetivo 120–180 km²; 80–120 vehículos ampliables; objetivo PEGI 12 / ESRB Teen.
- QA R34: smoke test actualizado para rutas por corredor, reversibilidad y metadatos del mundo. Ejecución CI pendiente de confirmación.
- Biblia intacta (SHA 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368); solo main; sin APK de distribución.


### QA confirmado — Ronda 34

- Godot validation run 53235602729, commit d204cdaaf2ba10dfa7aa07a99917d309158a1184: SUCCESS. Importación, escena principal, ausencia de errores de script y smoke test de streaming/rutas/clima/corredor aprobados.
- La ejecución previa 53235428538 falló por una expectativa incorrecta de simetría exacta de rutas mínimas; el test fue corregido para validar cada dirección contra el grafo bidireccional y la nueva ejecución pasó.
- Visual capture run 53235602732 y GDExtension run 53235602749 aún estaban en proceso al actualizar este registro.


### Hallazgo R34 de captura aislada

- La captura 53235602732 se generó, pero su capture.log contenía errores de parseo por dependencia del caché global de clases. No se considera una captura limpia de validación.
- WorldDirector ahora precarga explícitamente world_route_graph.gd (commit 912234cba46a4b774571162dda2b3e6fbfcce658). La revalidación Godot/visual está pendiente; no afirmar todavía que el error quedó resuelto en ejecución.


## Ronda 35 — estado vigente del mundo (2 de enero de 2027)

- **Carreteras físicas — generador:** ahora admite puntos locales y Curve3D, malla continua ribbon, arcenes, líneas laterales y StaticBody3D con colisión trimesh. Está probado en rutas QA, no en los ocho corredores regionales completos.
- **Longitud y geometría:** se calculan segmentos y longitud local. No se han definido coordenadas, distancias ni perfiles globales entre ciudades.
- **Ciudades:** el generador de sectores usa una semilla reproducible que incorpora identidad de ciudad, sector y semilla del mundo. La prueba confirma repetibilidad dentro de una ciudad y semilla distinta para otra ciudad.
- **Grafo:** seis ciudades/ocho corredores bidireccionales, búsqueda por corredor y director regional disponibles; siguen siendo topología lógica.
- **Clima/física:** perfiles climáticos y grip siguen conectados al controlador; smoke test pasa.
- **Godot validation:** SUCCESS run 53236419950, commit eddf622365e613dedbf3d8f4930b56448c0bbde2.
- **Captura visual:** SUCCESS run 53236317347; log limpio. La imagen todavía corresponde al blockout y no muestra las nuevas carreteras regionales porque el generador aún no se instancia desde la escena principal.
- **GDExtension:** run 53236317323 en progreso; C ABI ya compiló, build Linux GDExtension pendiente.
- **Rendimiento:** captura Linux llvmpipe ≠ Android; GPU 187.52 ms/frame en esa máquina de CI. No usarlo como benchmark del Xiaomi.
- **Decisiones §21:** seis puntos aprobados y documentados en docs/DECISIONES_APROBADAS_SECCION_21.md.
- **Biblia intacta**, SHA 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368. Rama main; sin APK de distribución.

## Ronda 36 — seguimiento de GDExtension

- El run anterior `53236317323` terminó **FAILURE**, no quedó en progreso. La compilación C ABI, build Linux de la extensión y enlace sin símbolos sin resolver pasaron.
- Falló únicamente el paso de runtime: el script de prueba no pudo resolver el tipo `NightlineNativeBridge` después de que el workflow retirara temporalmente el descriptor `nightline.gdextension` para la importación aislada.
- Se corrigió el workflow para volver a importar el proyecto con el descriptor restaurado antes de ejecutar `gdextension_smoke.gd`.
- Commit correctivo: `d7a4c06706283d45b3b8de74c331e8d92eab65b9`. CI nuevo pendiente; no declarar la extensión nativa validada hasta que pase el smoke test.
- La validación general de Godot R35 sigue SUCCESS (`53236419950`). No hay todavía medición Android física ni APK de distribución.

## Ronda 37 — estado de geometría vial

- El generador local `NightlinePhysicalCorridor` ahora puede construir línea central discontinua, guardarraíles a ambos lados y postes espaciados mediante MultiMesh; los parámetros se pueden desactivar o ajustar desde el Inspector.
- La prueba de mundo verificó carretera curva, siete mallas geométricas (calzada, arcenes, líneas laterales, línea central y dos guardarraíles), postes y colisión trimesh. También verificó el modo sin línea central/guardarraíles/colisión.
- El proceso de test llegó al mensaje final de éxito, pero run `53237644863` falló por una aserción de workflow desactualizada. Actualizada en commit `5d544b1f6867a93eea8c7bda2ea129705ca9fc54`; run `53237674093` pendiente.
- La geometría sigue siendo una herramienta local QA: aún no se integra a la escena principal ni a los ocho corredores regionales. Sin evidencia de captura visual nueva hasta que finalice run `53237644821`.

## Ronda 38 — vía física en sectores y vehículos (1 de enero de 2027)

- Implementado: corredor físico (`PhysicalCorridor`) instanciado por cada `NightlineCitySector` streameado; línea central, arcenes, líneas de borde y colisión trimesh por sector. Guardarraíles fuera en contexto urbano.
- Implementado: espejos, manillas, pasos de rueda oscuros, fender flares y `wheel_radius` por modelo en CAR-01..CAR-04; raíles en CAR-01 y aleta en CAR-02.
- Compilado/probado: pendiente de Godot validation y visual capture de esta ronda. No afirmar SUCCESS hasta inspeccionar Actions.
- Pendiente: conectar los ocho corredores regionales como geometría continua, identidad 3D completa de las seis ciudades, GDExtension (fallo de registro en 53237644896) y prueba física en Xiaomi Mi 10T Pro.
- Biblia intacta; solo main; sin APK de distribución.

## Cierre verificado R38 (1 de enero de 2027)

- Godot validation run 53239430817 (commit dc2dc4f5): SUCCESS tras corregir la inferencia de tipo de arch_z (fallo inicial 53239355941).
- Godot validation run 53239599153 (commit 6828dae9): SUCCESS.
- Visual capture run 53239430879 (dc2dc4f5): SUCCESS pero la captura evidencio la calzada ribbon invisible por winding/culling desde la camara chase.
- Visual capture run 53239599241 (6828dae9): SUCCESS; PNG inspeccionado (artefacto 18442315651): la calzada integrada ya se renderiza entre aceras en todos los sectores visibles. Sigue siendo blockout low-poly; sin arte final.
- HEAD de cierre R38: 6828dae910e61d0ab8a66437a2cd627ff72f6dee. Pendiente: GDExtension, corredores regionales continuos y prueba fisica en Xiaomi.

## Ronda 39 — banqueo, chevrones, vehiculos y diagnostico GDExtension (1 de enero de 2027)

- Implementado: peralte por curvatura en physical_corridor.gd + chevrones opcionales; aplicado por ciudad en city_sector.gd (SIE/VAL peralte+chevrones, IND solo chevrones).
- Implementado: spokes de rueda, escapes dobles, placa ficticia, marcadores laterales y correa en CAR-03 en vehicle_visual_factory.gd.
- Diagnostico: workflow GDExtension marca inicio/exit del paso 9; el fallo conocido es aborto del editor (134) al registrar, no error de script GDScript.
- Compilado/probado: pendiente de Godot validation, visual capture y GDExtension de esta ronda. No afirmar SUCCESS hasta inspeccionar Actions.
- Pendiente: corredores regionales continuos, GDExtension funcional, identidad 3D completa de las seis ciudades y prueba fisica en Xiaomi Mi 10T Pro.
- Biblia intacta; solo main; sin APK de distribucion.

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


## Estado verificado R41 (2 de enero de 2027)

- Godot 4.8 / mundo: validación SUCCESS, run 53298949301 (job 165060164536). Prueba de streaming y juntas viales aprobada.
- Captura visual: runs 53298878685 y 53298887843 SUCCESS; artefacto 18465389058 inspeccionado. Resultado visible: blockout low-poly nocturno, no arte final. Se necesitan fachadas más variadas, materiales, iluminación y detalle urbano.
- GDExtension: runs 53298878696 y 53298887858 todavía IN_PROGRESS al último chequeo. No atribuirles éxito.
- Android ARM64: no existe todavía una prueba de compilación en el workflow actual; este construye Linux x86_64. Compatibilidad Android no validada.
- Carreteras: juntas locales de seis sectores validadas; los ocho corredores regionales completos siguen pendientes.
- Biblia intacta; solo main; sin APK de distribución; sin prueba física en Xiaomi Mi 10T Pro.


## Ronda 42 — Android ARM64 en CI (2 de enero de 2027)

- Implementado: job de compilación cruzada Android ARM64 para GDExtension, variantes debug/release, usando NDK 28.1.13356709 y API 24.
- Implementado: descriptor con entradas android.debug.arm64 y android.release.arm64.
- CI run 53299363359 estaba IN_PROGRESS (job Android 165061461014; Linux 165061461189). El resultado no está confirmado todavía.
- Pendiente: comprobar ELF AArch64 y artefactos, cargar extensión desde Godot Android y ejecutar en Xiaomi Mi 10T Pro. No confundir compilación con prueba física.
- Sin APK de distribución; Biblia intacta; rama main.


### R42 — incidencia del entorno Android

- Primer job Android run 53299363359 falló en setup-android porque la acción intentó instalar el paquete SDK obsoleto `tools`; aún no comenzó la compilación.
- Corregido con `packages: ''` en commit fca444229b8b81b369adf88a0d5f0d366aef18a1. Pendiente confirmar nueva ejecución; Android ARM64 sigue sin validar.


### R42 — segunda corrección del runner

- La ejecución 53299365983 también falló antes de compilar por setup-android/paquete `tools`.
- Sustituida esa acción por detección del SDK preinstalado y sdkmanager en commit 901b9e420324fa588429eb68d2e2d64fe2e99379.
- No había una nueva ejecución de GDExtension visible al último chequeo; Android ARM64 sigue NO VALIDADO.


### GDExtension Linux — actualización R41

- Runs 53298878696 y 53298887858 terminaron SUCCESS en todos los pasos, incluido registro con Godot 4.8 y smoke test de 64 instancias del puente nativo.
- Validado Linux x86_64; Android ARM64 sigue sin validar.


### R42 — corrección de aceptación de licencias

- Run 53299523379 llegó a sdkmanager y aceptó licencias, pero el paso devolvió error por `pipefail`/SIGPIPE de `yes`.
- Corregido en ad9aed17fb8684be285fd3cabca049fa0263b13a; nueva CI pendiente. Android ARM64 continúa NO VALIDADO.


### R42 — ejecución CI actual

- Run 53299623752: jobs Android ARM64 y Linux IN_PROGRESS; el Android está instalando NDK/SCons. Aún no se ha confirmado compilación de la extensión.


### R42 — corrección de compilación C++ Android

- SDK/NDK 28.1.13356709 y godot-cpp se instalaron correctamente en run 53299623752.
- CMake Android falló por warning Clang `-Wreturn-type-c-linkage` elevado a error: helpers C++ estaban definidos dentro de `extern "C"`.
- Corregido en 4992ec711a93b81f75a536a8011de29bf7b737ad; helpers movidos fuera del bloque C sin cambiar la ABI pública. Falta confirmar CI posterior.


### CI R42 posterior a la corrección

- Núcleo C++: run 53299753831 SUCCESS, Debug y Release.
- GDExtension Android/Linux: run 53299753909 IN_PROGRESS al último chequeo; sin resultado final todavía.


## Ronda 43 — detalle urbano

- Implementados detalles de fachada específicos por identidad: bandas, balcones/barandillas y tuberías industriales, usando MultiMesh y sin luces dinámicas adicionales.
- Pruebas añadidas para perfiles Costa Azul, Ciudad Antigua, Distrito Industrial y Metrópolis.
- CI R43 pendiente: Godot 53300134943 queued; captura 53300134883 in_progress; GDExtension 53300134896 queued.
- Android ARM64 aún no validado en ejecución final; el run previo 53299753909 ya había compilado el core CMake ARM64 y estaba construyendo la extensión.


### R43 — CI del test de fachadas

- El test de streaming/fachadas ejecutó y pasó; el run 53300134943 falló solo por una búsqueda textual antigua en el workflow.
- Aserción corregida en 0407ad69bd374455adf7f2ce49c2af1417f69ec1. Validación general pendiente de nuevo run.


### Resultado R43 actualizado

- Godot 4.8 validation: SUCCESS, run 53300209360 / job 165064142601. Test de streaming y detalles por identidad de ciudad aprobado.
- Captura visual R43 53300134883 aún in_progress al último chequeo; no se afirma mejora visual hasta inspección.
- GDExtension Android ARM64 run 53299753909 seguía en SCons debug/release; resultado pendiente.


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


### R44 — estado tras corrección

- El primer run Godot R44 `53300543529` falló por error de alcance de tres arrays locales usados en `get_visual_stats()`; corregido en commit `6c9c85a2` mediante contadores miembro asignados al final de la construcción arquitectónica.
- La nueva ejecución de Godot tras ese fix aún no está visible; el inventario de fachadas para seis ciudades queda pendiente de aprobación CI.
- Captura R43 inspeccionada: sigue siendo blockout low-poly; calidad artística final pendiente.


## Ronda 45 — estado de calidad y cobertura

- R44: Godot validation `53300591126` SUCCESS; seis ciudades revisadas por presencia de detalles de fachada.
- R45: se añadió inventario de barandillas de balcón, igualdad losa/barandilla, límites de altura por perfil canónico y nodos de landmark por ciudad. La CI tras el último commit todavía debe terminar.
- Captura real `53300591130` inspeccionada (artefacto `18466871466`): el prototipo actual sigue siendo blockout low-poly; no es arte final. Próximo trabajo visual debe cambiar siluetas, fachadas, materiales y entorno de manera visible y medible, no solo añadir contadores.
- La GDExtension Android ARM64 aún no tiene confirmación de compilación SCons debug/release y ELF AArch64; la compilación del core C++ no basta.
- Ocho corredores siguen representados como topología lógica; no se han construido ocho carreteras regionales 3D completas. Mantener pendiente el diseño espacial global no resuelto.


## Ronda 46 — relieve y carreteras sectoriales (2 de enero de 2027)

- Implementado `terrain_sector.gd`: superficie procedural con relieve por identidad urbana, muestreo repetible entre sectores contiguos y colisión trimesh. Perfiles diferenciados: Sierra Norte más abrupta, Valle del Desierto ondulado y las cuatro ciudades restantes con relieve más suave.
- La carretera sectorial ahora sigue la cota central del terreno con nueve muestras por sector; aceras y cordones se ajustan a la cota local. Las bases de edificios y sus fachadas se elevan desde el terreno.
- QA ampliado para verificar malla/colisión de terreno en los seis perfiles y relieve mínimo de Sierra Norte. Resultado pendiente de la nueva ejecución Godot CI.
- Alcance real: terreno procedural por sector urbano y carretera sectorial adaptada. No equivale al mapa regional completo ni a ocho corredores interurbanos 3D terminados; faltan definición espacial aprobada, geometría completa, transiciones y pruebas de recorrido extremo a extremo.
- R45 run `53300823765` SUCCESS. GDExtension Android ARM64 y Linux run `53300742386` seguía en compilación al último chequeo.
- Mantener `docs/Biblia del juego.txt` intacta, trabajar solo en `main`, sin APK de distribución.

- Añadido `regional_corridor.gd`, constructor reutilizable para geometría curva regional con colisión, guardarraíles, hombros, marcas y peralte. Smoke test construye un trazado curvo sintético para verificar el pipeline; los ocho corredores canónicos todavía necesitan sus puntos espaciales aprobados.
- Normales de terreno calculadas desde el gradiente; mobiliario, árboles, farolas y landmarks adaptados a cotas locales.

- Ocho rangos de longitud de corredor calculados como objetivos provisionales desde los tiempos orientativos de la Biblia y velocidad arcade propuesta de 140–170 km/h; almacenados en `corridor_design_targets.json` y validados contra el grafo. No son trazados físicos ni medidas finales.

- Ajustados los normales de la malla ribbon de carretera a la pendiente local para evitar iluminación plana en subidas, bajadas y peraltes.

- Afinados los perfiles topográficos: Sierra Norte incorpora crestas y valles más marcados; Valle del Desierto añade ondulación de dunas; Costa Azul incorpora una caída costera gradual en el flanco exterior. Las seis ciudades conservan continuidad determinista entre sectores.

- Corregida la elevación de tuberías y carteles del Distrito Industrial para que partan de la cota real de cada edificio.
- Nueva validación Godot R46 en cola: run `53301736968` sobre commit `4cf25cf7`; comprobar también los cambios posteriores de tipado/relieve antes de cerrar la ronda.


### Actualización R46 — robustez de carreteras regionales
El generador regional rechaza coordenadas no finitas y puntos consecutivos repetidos/casi repetidos; QA incorpora el caso inválido. Cambios en `main`, commits `406e62897aa796c2169852e36a055e4a90fdb386` y `8e7eefc0d523e9e5275f094e995f045d9f588326`. Validación CI pendiente. No confundir constructor validado con ocho carreteras interurbanas terminadas: faltan trazados espaciales aprobados.


## Actualización Ronda 47 — 2 de enero de 2027

- Se amplió el QA de continuidad entre sectores: ahora se comparan nueve cotas a lo ancho del terreno en cada una de las cinco juntas de los seis sectores activos.
- Umbral exigido: 0,01 m; objetivo de QA: 45 muestras, cero diferencias y cero juntas de carretera desalineadas.
- Implementación en `game/scripts/world/city_streamer.gd`; aserción en `game/tests/world_stream_smoke.gd`.
- Estado: implementado y enviado a `main`; pendiente de CI. No etiquetar como probado hasta que el workflow finalice.
- Alcance: continuidad de sectores dentro de una misma identidad de ciudad. La disposición geográfica global, los ocho corredores 3D completos y las transiciones de relieve entre regiones siguen pendientes de anclajes espaciales aprobados.

- QA adicional R47: los ocho corredores se cotejan contra el grafo en IDs, extremos y nombres de ruta principal/alternativa; los rangos provisionales se recalculan con sus tiempos y velocidades declarados (tolerancia 0,02 km). Commit: `ce656128b0f7c637122abe2906b90de98b97d247`.


## Actualización Ronda 48 — 2 de enero de 2027

- Implementados perfiles de altura interpolables entre dos identidades de ciudad con curva smoothstep y mezcla de color por vértice; la malla de colisión sigue la misma superficie.
- Nuevo constructor genérico de estructuras de corredor: puente con tablero/parapetos/apoyos y túnel con paredes/cubierta/portales orientados. Integración opcional en `regional_corridor.gd`; requiere puntos espaciales de la estructura.
- Targets RTE-01..RTE-08 ampliados con transiciones de bioma y requisitos de estructura. Las fracciones de transición son provisionales. RTE-04 tiene viaducto como estructura principal y conserva el primer túnel de roca como segundo segmento pendiente de subtrazado.
- QA añadido para blending, puente, túnel y metadatos de los ocho corredores. Estado: implementado, pendiente de CI y captura; no validado aún en runtime Android.
- No hay coordenadas globales ni geometría 3D definitiva para los ocho corredores; el mapa regional no se declara terminado.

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


## Actualización Ronda 50 — atlas geográfico y planos urbanos (2 de enero de 2027)

- **Diseñado/documentado:** marco regional 13,5 × 11,5 km (155,25 km²); seis anclas de ciudad; ocho alineaciones principales y alternativas; seis mapas urbanos esquemáticos con POI documentados.
- **Archivos:** `docs/ATLAS_GEOGRAFICO_R50.svg`, `docs/ATLAS_CIUDADES_R50.svg`, `game/data/world/world_geography_layout.json`, `game/data/world/city_district_layouts.json`, `docs/ATLAS_GEOGRAFICO_R50.md`.
- La orientación del Atlas Maestro original se conserva. El marco está dentro del objetivo de escala aprobado de 120–180 km²; no significa que ya exista esa superficie jugable generada.
- RTE-04: se añadió subtrazado secundario para el primer túnel de roca después del viaducto. El constructor regional ahora admite dos estructuras secuenciales y registra QA de la segunda.
- Corregido parseo de `corridor_structure.gd` detectado en Godot run 53303066262 (R49). Commit: `9779db3bfc804b115832f29fa219d437852f011d`.
- Smoke test incorpora validación de las seis anclas, ocho alineaciones, endpoints, alternativas y envolvente de 155,25 km². El resultado de CI de esta nueva revisión queda pendiente hasta que se complete el workflow.
- **No afirmar:** carreteras globales continuas, seis ciudades terminadas, alternativas con colisión, gálibo real de todos los coches, rendimiento Android ni mapa jugable completo. Los perfiles 3D locales aún deben registrarse y conectarse a los extremos globales.
- Biblia sin cambios; rama `main`; no se generó APK.

### Addendum R50 — registro geográfico de perfiles

Los perfiles principales RTE-01..08 se remapean ahora al marco mundial desde `world_geography_layout.json`; se ajustan sus elevaciones a cotas compartidas de ciudad (120/8/25/500/180/70 m para MET/COS/IND/SIE/VAL/ANT). Pendiente máxima estimada tras registro: 10,37% (RTE-06), inferior al límite de diseño 12%. Las alternativas aún no tienen carretera/colisión runtime; falta la geometría interna de ciudad y la validación CI/Android.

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


## Ronda 51 — corte vigente (2 de enero de 2027)

- HEAD auditado de main: 0d666a55b0718485476223a922d782e5d4cdfc31; commit de corrección anterior: ed6fccc6e54955b97e962dc2f41d756b88f6e031.
- Godot 4.8 importación y arranque headless pasan en run #206; el smoke test geográfico avanzó y reveló una aserción obsoleta que prohibía global_coordinates, pese a que R50 ya registra la referencia aprobada a world_geography_layout.json.
- Corregida la aserción para exigir la ruta exacta game/data/world/world_geography_layout.json, y actualizado el mensaje del test. Commit: 0d666a55b0718485476223a922d782e5d4cdfc31.
- CI actual: Godot #207 53311585774 QUEUED; GDExtension #176 53311585763 QUEUED. La captura #158 53311508523 continúa pendiente/en ejecución según la última consulta. No declarar R51 validada hasta revisar resultados y logs.
- El fallo #206 no fue un error de parseo: el parseo quedó corregido; falló la regla antigua de coordenadas. Debe repetirse el smoke test completo y atender cualquier nueva aserción.
- §21: puntos 4, 5 y 6 aprobados como objetivos de diseño (120–180 km²; 80–120 vehículos; PEGI 12 / ESRB Teen). Quedan 13 puntos pendientes. No editar docs/Biblia del juego.txt.
- Estado geográfico honesto: layout R50, seis anclas, ocho alineaciones, seis planos urbanos, 35 POI y 31 trazas documentados. Calles internas, rutas alternativas físicas, recorrido completo, rendimiento y validación Android siguen pendientes.
- Sin APK de distribución ni prueba física Android en esta ronda.
- Informe completo: docs/REVISION_TECNICA_RONDA51.md.


### Addendum R51 — actualización de CI
- Commit `57f3c941d16ef4b2804214d1f4a1ed3c91fc04c6`: ajustado el perfil sintético QA-CURVED-REGIONAL para mantener la pendiente dentro del límite del constructor; la prueba no estaba diseñada para validar un ascenso del 19,7 %.
- Run Godot #208 `53311707145`: las comprobaciones internas del smoke test terminaron correctamente; el job falló porque el workflow buscaba una línea de salida antigua. El workflow se sincronizó con el mensaje actual en commit `76ac27950f6658ed09cf590efab72d4e09da5f47`.
- Run Godot #209 `53311775191`: SUCCESS completo, incluyendo importación, arranque, ausencia de errores de scripts, streaming y smoke test geográfico.
- Captura visual #160 `53311707200`: SUCCESS; artefacto `18471521723` (1920×1080 PNG + OGV + log). Inspección: escena sigue siendo blockout de edificios/carretera, con HUD; no es arte final y el coche no aparece en el frame inspeccionado. Render de CI sobre llvmpipe/software, no válido para medir rendimiento del Xiaomi.
- GDExtension #177 `53311707229`: Linux y Android ARM64 siguen en compilación; no declarar aprobado hasta runtime/load smoke y verificación de arquitectura.
- Estado de integración: `world_director.gd` valida el grafo y cambia perfiles de ciudad, pero la escena principal todavía no instancia el conjunto de ocho corredores regionales. `city_streamer.gd` mantiene carreteras locales rectas por sector. La integración física de la red regional y la conversión de las 31 trazas urbanas en calles 3D siguen pendientes.
