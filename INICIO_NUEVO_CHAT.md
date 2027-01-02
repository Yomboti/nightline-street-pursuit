# NIGHTLINE — Inicio de continuidad para un chat nuevo

Este archivo es la puerta de entrada para retomar NIGHTLINE: STREET PURSUIT sin depender de la memoria de una conversación anterior.

## Instrucción inicial

Antes de modificar nada:

1. Abrir el repositorio `Yomboti/nightline-street-pursuit`, rama `main`.
2. Leer este archivo y después `docs/ESTADO_ACTUAL.md`, `docs/CONTINUIDAD.md`, `docs/DECISIONES.md`, `docs/CHANGELOG.md` y `docs/REVISION_TECNICA_RONDA18.md`, `docs/REVISION_TECNICA_RONDA19.md`.
3. Leer la Biblia completa: `docs/Biblia del juego.txt`. Es la fuente canónica y prevalece sobre cualquier resumen.
4. Comprobar el árbol real de archivos y el último commit. No asumir que los archivos descritos en rondas antiguas siguen presentes.
5. Continuar desde el siguiente trabajo pendiente documentado. No repetir ni borrar trabajo válido.

## Reglas no negociables

- Respetar íntegramente historia, diálogos, escenas, personajes, reacciones, vehículos, ciudades, eventos, sistemas e IDs de la Biblia.
- No editar ni sustituir la Biblia al actualizar el historial. Si se propone una corrección, señalar primero la contradicción y solicitar autorización.
- Mantener el trabajo en `main`; no crear ramas.
- Marcar claramente `[CANON]`, `[PROPUESTA]` y `[PENDIENTE]`.
- Mantener pendientes solo las decisiones §21 no aprobadas. Los puntos 4 (escala objetivo 120–180 km²), 5 (catálogo objetivo 80–120 vehículos) y 6 (PEGI 12 / ESRB Teen) ya fueron aprobados expresamente; no reabrirlos ni confundir objetivos con validación técnica.
- Distinguir documentado, implementado, probado e integrado.
- Motor principal aprobado para Android: Godot 4.8, renderer Mobile/Vulkan sujeto a validación física.
- Unreal Engine 5 queda pausado como alternativa futura; conservar sus avances y documentos.
- Mantener el núcleo C++20 independiente del motor e integrarlo con Godot mediante GDExtension o una frontera nativa estable.
- Las fuentes Unity y el logger quedan como histórico; no ampliar esa ruta. El proyecto activo es `game/` con Godot 4.8.
- No generar APK ni builds de distribución sin autorización expresa.
- No afirmar que se modificó GitHub, que una prueba pasó o que un archivo existe sin comprobarlo.

## Identidad de diseño que nunca debe perderse

- Mundo abierto continuo con seis ciudades completas: Metrópolis, Costa Azul, Distrito Industrial, Sierra Norte, Valle del Desierto y Ciudad Antigua.
- Android como plataforma prioritaria.
- Campaña y mundo abierto offline.
- Motor principal Godot 4.8 Mobile/Vulkan; Unity histórico y UE5 pausado.
- Núcleo C++20 portable e integración futura con Godot mediante GDExtension/frontera nativa Android.
- 40 eventos principales EV-01 a EV-40, 8 capítulos, 5 actos.
- IDs estables: CHAR, CAR, LOC, CH, EV, SC, DIA, SYS y ART.
- No copiar marcas, vehículos ni propiedad intelectual comercial.

## Estado del último corte

Consultar siempre `docs/ESTADO_ACTUAL.md` y verificar el HEAD real de `main`. Ronda 19 añadió conducción provisional con deriva/contactos, tráfico ambiental de demostración, telemetría local y streaming procedural de seis sectores; CI Godot runs #14–#16 pasaron importación, arranque y smoke test. Esto no valida Android físico ni convierte el prototipo en SYS-01/SYS-02 completos. Consultar `docs/REVISION_TECNICA_RONDA19.md` para commits, límites y fallos corregidos. Las fuentes históricas SYS-01/08/09 siguen pendientes de recuperación.

## Al cerrar cada ronda

Actualizar `docs/ESTADO_ACTUAL.md`, añadir una entrada a `docs/CONTINUIDAD.md` y `docs/CHANGELOG.md`, registrar cualquier decisión en `docs/DECISIONES.md`, ejecutar pruebas y publicar un commit identificable en `main`. Verificar después los archivos y el commit desde GitHub.

**Frase de reanudación:** “Continuar NIGHTLINE desde GitHub. Lee INICIO_NUEVO_CHAT.md, el estado Godot y la Biblia maestra completa; verifica main y sigue el siguiente trabajo pendiente sin alterar el canon.”


## Historial de rondas anteriores (referencias históricas; no usar como estado actual) — Ronda 11

- Revisar `docs/AUDITORIA_SYS04_SYS05.md` antes de programar tuning/garaje: hay dos listas de configuraciones diferentes y no deben fusionarse por suposición.
- Diagnóstico: `NightlineLogBootstrap.cs` crea los logs; `NightlineLogCatalog.cs` permite listarlos y leerlos. La UI y exportación Android segura aún no existen.
- La retención ahora agrupa las partes de cada sesión y conserva las 10 sesiones más recientes.
- No afirmar que estas fuentes están compiladas o probadas: todavía no existe un proyecto Unity ejecutable.


## Última ronda — Ronda 12

- NightlineLogCatalog.ReadLogFile(path, maximumBytes): vista limitada por defecto a 512 KiB; máximo permitido 5 MiB por archivo/parte.
- Revisar docs/CONTRATO_INTEROP_UNITY_CPP.md antes de diseñar el plugin C ABI/P/Invoke. Es propuesta, no implementación.
- Revisar docs/SYS-07_AUTOSAVE_CONTRACT.md antes de conectar disparadores de guardado.
- Revisar docs/SYS-01_TRAZABILIDAD_CONDUCCION.md para mantener la conducción conforme a la Biblia; no reconstruye la fuente histórica SYS-01 que falta.
- Mantener main, no crear ramas, no generar APK sin permiso, no modificar la Biblia.

## Última ronda registrada — Ronda 13

- Revisar docs/REVISION_TECNICA_RONDA13.md para el resumen de endurecimiento y auditorías.
- La especificación técnica de la primera escena vertical Unity está en docs/ESCENA_VERTICAL_UNITY.md; no existe todavía escena ni proyecto Unity compilado.
- Logger: registro limitado a 64 Ki caracteres; catálogo con lectura acotada frente a crecimiento concurrente.
- SYS-03: nuevas defensas frente a NaN/infinito; consultar CI antes de afirmar que los tests pasan.
- El módulo Android antiguo usa WebView/HTML y queda como prototipo heredado. La dirección final sigue siendo Unity 6.7 LTS + URP.
- Mantener main, no crear ramas, no generar APK, no modificar la Biblia.

### Verificación de Ronda 13

- CI C++ run 53174861323: Debug y Release SUCCESS para SYS-02/SYS-03/SYS-07. No confundir con integración Unity o prueba Android física.

## Ronda 14 — punto de continuación

- SYS-07 endurecido: slots 1–3, validación de payload, migración segura y recuperación por CRC. CI run 53175708554: Debug/Release SUCCESS.
- SYS-08 trazado en docs/SYS-08_HUD_INPUT_TRAZABILIDAD.md; falta implementación Unity.
- Contrato interop ampliado; aún sin C ABI, plugin ni P/Invoke.
- SYS-01 VehicleCore y SYS-08/09 históricos no están en el árbol actual; no reconstruirlos sin recuperar fuentes.
- Ver docs/REVISION_TECNICA_RONDA14.md.
- Mantener main, Biblia intacta, sin builds ni APK hasta autorización y proyecto Unity real.

### Verificación final Ronda 14

- SYS-07: GitHub Actions run 53175862030, Debug y Release SUCCESS; incluye migrador adverso fuera de límites y recuperación CRC.
- La durabilidad nativa Android, autosave integrado y pruebas de interrupción siguen pendientes.

### SYS-01 — preparación de QA

- Consultar docs/SYS-01_PLAN_PRUEBAS_CONDUCCION.md para matriz de aceptación del futuro VehicleCore; es trazabilidad/QA, no código de conducción implementado.

## Ronda 15 — interop experimental SYS-03

- Revisar `docs/REVISION_TECNICA_RONDA15.md` y `docs/CONTRATO_INTEROP_UNITY_CPP.md`.
- Existe una fachada C experimental en `core/interop/` para SYS-02 (tráfico) y SYS-03 (policía), con handles opacos y DTOs versionados por tamaño.
- CI inicial SYS-03 run `53176284133`: Debug/Release SUCCESS. La extensión SYS-02 falló en `53176699520` por dependencia include ausente; se corrigió enlazando `nightline_traffic`. Seguimiento run `53176762180`: Debug/Release SUCCESS.
- Esto prueba solo el núcleo C++ portable; no prueba P/Invoke, Unity, Android NDK ni dispositivo.
- SYS-02/SYS-07 todavía no están expuestos por la fachada. No declarar plugin final ni ABI aprobada.
- Mantener main, Biblia intacta, sin APK y sin Unity build hasta autorización/proyecto real.


- La cabecera `NightlineInterop.h` también se compila como C11 mediante `CAbiHeaderSmoke.c`; CI run `53176928250`: Debug/Release SUCCESS.


## Auditoría Ronda 16 — evidencia Godot y estado real

- Leer `docs/REVISION_TECNICA_RONDA16.md` antes de continuar.
- `main` HEAD auditado: `c71b390923dae92943cf9cba010ce3ce5777f9c1`; la Biblia conserva SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`.
- Se detectó `godot-proof` (12 commits sobre main): Godot 4.8 exportó correctamente un APK Debug Android en GitHub Actions en las ejecuciones #10–#12. Run #12: `53190116279`; artefacto `nightline-godot-proof` disponible hasta el 1 de abril de 2027.
- Esto prueba exportación en nube, no instalación/arranque en Android físico ni jugabilidad. El prototipo mueve coche/escena automáticamente y aún no tiene controles ni sistemas de juego.
- Godot sigue siendo experimento; Unity 6.7 LTS + URP continúa como motor de producción aprobado. No fusionar `godot-proof` ni cambiar el motor por inferencia.
- `ci-diag` es sobrescrita con force-push por cada ejecución Godot; no tratarla como historial permanente.
- `main` no contiene un proyecto Unity ejecutable todavía. El logger Unity sigue sin compilar/probar.
- Mantener la Biblia intacta, §21 abierto, sin APK/build de distribución sin autorización y sin ramas nuevas.


## Última ronda — Ronda 19

- Conducción: feedback visual y deriva lateral provisional; no es SYS-01 final.
- Tráfico: cuatro vehículos de demostración, no IA SYS-02.
- Mundo: `NightlineCityStreamer` mantiene seis sectores modulares alrededor del jugador y descarga los lejanos.
- Gráficos: perfiles Ultra/Alto/Equilibrado/Rendimiento ajustan escala 3D, no contenido; persistencia y cambios probados.
- CI: runs #14, #15, #16 y #24 SUCCESS; #24 valida streaming, acelerador y perfiles. Runs fallidos intermedios se documentan en Ronda 19.
- Biblia intacta; no APK de distribución ni prueba física Android.


### Integración nativa C++ — siguiente trabajo

- Consultar `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md` antes de tocar interop. GDExtension/godot-cpp y biblioteca Android arm64 aún no están implementados; la C ABI existente solo cubre parcialmente SYS-02/SYS-03 y SYS-07 sigue pendiente.
- Última validación Godot: run `53208079833` (#26), SUCCESS; el smoke test cubre streaming, cuatro vehículos ambientales, acelerador y perfiles gráficos. Run #25 falló por aserción desactualizada y fue corregido.

## Estado de continuidad — Ronda 20

- Rama de trabajo: `main`; motor aprobado: Godot 4.8 Mobile/Vulkan.
- Última prueba Godot confirmada: run `53208469197` (#28), SUCCESS, con streaming bidireccional y contadores de ciclo de vida.
- C++: PIC habilitado en módulos portables y target compartido `NightlineExtensionLinkSmoke` añadido; comprobar CI C++ antes de considerarlo validado.
- Próximo: confirmar build compartido; seleccionar revisión godot-cpp compatible con Godot 4.8 y registrar licencia; después crear GDExtension mínima desktop.
- No APK de distribución, no Android físico. Biblia SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`, intacta. §21 sigue pendiente.
- Informe: `docs/REVISION_TECNICA_RONDA20.md`.

## Continuidad — cierre Ronda 21

- Rama de trabajo: `main`; motor: Godot 4.8 Mobile/Vulkan.
- Godot CI run #33 `53209895735`: SUCCESS; smoke test incluye streaming bidireccional, tráfico placeholder, entrada de acelerador, perfiles gráficos y determinismo de generación de edificios.
- C++ CI #32–#34: Debug y Release SUCCESS, incluido target de enlace compartido.
- Siguiente: fijar SHA godot-cpp tras validación API 4.8; implementar GDExtension desktop mínima con carga real y lifecycle.
- No declarar integración Android: sin descriptor GDExtension ni .so arm64. No APK de distribución ni Android físico.
- Biblia SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`, intacta; §21 abierto.
- Informe: `docs/REVISION_TECNICA_RONDA21.md`.


## Continuidad — cierre Ronda 22 (estado parcial de CI nativa)

- Rama: `main`; motor: Godot 4.8 Mobile/Vulkan.
- Godot run #37 `53212987004`: SUCCESS; streaming ahora prueba saltos largos, retorno y frontera negativa exacta.
- GDExtension scaffold Linux creado y fijado a godot-cpp 10.0.1-stable SHA `7d69bf214ce5f4bd2a75ce9047f606bdd536e679` (MIT, API 4.8). Run #1/#2 de GDExtension: núcleo C ABI compiló; SCons/carga aún pendientes de resultado.
- La clase `NightlineNativeBridge` solo verifica la carga y ABI. No declarar SYS-02/SYS-03 integrados ni Android arm64.
- Firma Android: el Gradle heredado usa `com.yomboti.nightline`, `versionCode=1`, `assembleDebug`; el proyecto Godot no tiene export preset Android. Inspeccionar APK instalado y certificado antes de elegir clave permanente.
- No generar APK de distribución. No Android físico. Biblia SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`, intacta; §21 abierto.
- Consultar `docs/REVISION_TECNICA_RONDA22.md`, `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md` y `docs/ANDROID_RELEASE_SIGNING.md`.


## Continuidad — Ronda 23

- Rama `main`, Godot 4.8 Mobile/Vulkan.
- Godot run #39 `53213639203`: SUCCESS; QA streaming ahora también comprueba que desplazarse dentro de un mismo sector no recrea sectores.
- La GDExtension falló al cargar por símbolo indefinido de `TrafficSystem::canSpawn`. SConstruct ahora enlaza explícitamente `nightline_interop`, `nightline_police`, `nightline_traffic`, exige `--no-undefined`; workflow hace `ldd -r`.
- GDExtension run #8 `53213639231` seguía en compilación SCons al cierre; no asumir carga aprobada. Revisar la ejecución antes de continuar.
- Workflow GDExtension ahora compila todo el núcleo y ejecuta CTest. Resultado pendiente.
- `.gitignore` excluye `game/.godot`, `game/bin`, checkout de godot-cpp y artefactos SCons.
- Sin Android arm64, sin export preset, sin clave release y sin APK de distribución. Comprobar certificado del APK instalado antes de decidir firma.
- Consultar `docs/REVISION_TECNICA_RONDA23.md`, `docs/ANDROID_RELEASE_SIGNING.md`, `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md`. Biblia intacta, §21 abierto.


## Continuidad — Ronda 24

- Rama `main`; motor Godot 4.8 Mobile/Vulkan.
- C++ CI run #41 `53213817066`: SUCCESS Debug/Release + CTest.
- GDExtension run #8 `53213639231`: SCons y `ldd -r` correctos; Godot abortó con código 134 durante importación headless, antes del smoke test. Causa no determinada.
- GDExtension run #11 `53213817121` seguía en SCons al último chequeo. Verificar su resultado y capturar logs completos antes de tocar el puente.
- Godot run #39 `53213639203`: SUCCESS en QA streaming same-sector.
- La GDExtension solo expone ABI version 1; no hay integración gameplay SYS-02/SYS-03, Android arm64 ni prueba física.
- Sin APK de distribución. No modificar Biblia ni cerrar §21.
- Leer `docs/REVISION_TECNICA_RONDA24.md` y `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md`.



## Última actualización — Ronda 25

- Leer `docs/REVISION_TECNICA_RONDA25.md`.
- Se añadió `.github/workflows/godot-visual-capture.yml` para generar una captura auténtica del prototipo Godot 4.8 en CI (Xvfb/Vulkan Mesa); no compartir como captura hasta verificar el artefacto PNG.
- La escena implementada es un prototipo nocturno con carretera, aceras, edificios, ventanas cian, farolas, niebla, coche provisional, tráfico ambiental y HUD táctil. No son las seis ciudades completas ni arte final.
- Core C++ run `53213817066` (#41) SUCCESS; GDExtension run #11 compiló pero Godot abortó al importar con el editor (código 134). Seguimiento #12 `53214677443` prueba importación sin descriptor y carga en runtime. Captura visual #2 `53214646877` pendiente.
- Mantener `main`, Biblia intacta, sin APK de distribución.



## Última actualización — Ronda 26

- Leer `docs/REVISION_TECNICA_RONDA26.md`.
- Primera captura auténtica conseguida: Visual Capture #3 `53214780589` SUCCESS; artefacto ID `18431627801` con PNG 1920×1080, OGV y log. PNG inspeccionado. No es arte conceptual.
- Render CI Vulkan Forward Mobile sobre llvmpipe software; 90 frames a 30 FPS. No interpretar sus tiempos como rendimiento del Xiaomi.
- GDExtension #12 `53214677443` seguía en Build Linux GDExtension; no declarar carga aprobada hasta runtime smoke.
- Mantener main, Biblia intacta, sin APK de distribución.

- GDExtension smoke test ahora comprueba lifecycle de 64 instancias y ABI=1; workflow actualizado. Esperar CI antes de declarar aprobado.

- Godot validation #40 `53215046408`: SUCCESS (importación, arranque, escena y streaming). Visual Capture #4 `53215046428` en curso; GDExtension #13 `53215046555` y #14 `53215054209` en curso; #14 incluye la aserción de lifecycle 64 instancias. Ningún resultado GDExtension runtime aprobado aún.

- Workflow GDExtension actualizado para ejecutar SCons con `-j2` y evitar compilación serial innecesariamente lenta; commit `c6c690395b80242b38441424e34481a61c7978ea`. Nueva validación pendiente.


## Última continuidad — Ronda 27
- Prioridad: elevar la calidad visual y construir el mundo abierto real; la captura anterior era un prototipo técnico insuficiente.
- Primera mejora: bloque urbano procedural enriquecido en `game/scripts/world/city_sector.gd`, con arquitectura variada, fachadas/ventanas, rótulos, azoteas, mobiliario, árboles, farolas, aceras y señalización. QA visual ampliado.
- No confundir esta capa con seis ciudades completas. Aún faltan atlas, topología, carreteras regionales, barrios diferenciados, hitos, interiores e intersecciones.
- Mantener Godot 4.8 Mobile/Vulkan, solo `main`, Biblia intacta y sin APK de distribución sin permiso.


### Continuación Ronda 27
- Se ampliaron en paralelo `main.tscn`, `main.gd`, `city_streamer.gd`, `nightline_graphics_profile.gd` y `world_stream_smoke.gd`.
- Incluye render nocturno ajustado, faros/pilotos, detalle de ruedas, estadísticas agregadas y nuevas aserciones de QA.
- Esperar resultado de CI antes de declarar validado el conjunto.


### Segunda ampliación Ronda 27
- Luces traseras dinámicas, inventario agregado `CITY_VISUAL` y pruebas de perfiles gráficos.
- Esperar CI de este commit antes de marcarlo validado.


## Ronda 28 — producción de mundo, flota e historia
- HEAD previo verificado: aeeef4f5feb4897bf30d668d4faaff7a48afde46.
- Añadidos perfiles de identidad visual para las seis ciudades, basados en las paletas y condiciones atmosféricas de la Biblia.
- Integrado el selector de identidad de ciudad en el streamer y en la generación arquitectónica de sectores; Metrópolis sigue como perfil activo predeterminado del prototipo.
- Añadido registro de los nueve coches canónicos y asociación con sus conductores, sin inventar estadísticas ni clases aún pendientes del Entregable D.
- Añadido registro de los 40 eventos y estado de profundidad narrativa: EV-01..EV-10 detallados; EV-11..EV-40 todavía requieren escenas y diálogos completos.
- Informe: docs/REVISION_TECNICA_RONDA28.md.
- La Biblia no se modificó. No se fijó la escala/ubicación mundial pendiente de §21. QA CI posterior a la integración pendiente.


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

## Continuación — Ronda 29
- Rama única: `main`. Commit correctivo `0089aad4af3afa890c05b98e1617d06b8d3e1000`.
- Error detectado en CI R28: inferencia de tipo de `x` y `z` en `vehicle_visual_factory.gd`; corregido con anotaciones `float`.
- La validación Godot y captura del commit anterior fallaron; no usar esa captura como evidencia. Confirmar los workflows del commit correctivo antes de continuar con más cambios.
- Mantener en paralelo mundo, vehículos e historia; Biblia intacta, Godot 4.8 Mobile/Vulkan, no APK de distribución.

### Ronda 29 — ajuste CI
- El smoke test de mundo en `0089aad4...` imprimió éxito; falló únicamente el `grep` del workflow por una cadena anterior. Workflow actualizado en `dc179e1645e7fa5e6e4fa4bf3785eb5d31da05b1`.
- Verificar nueva ejecución Godot, captura visual y GDExtension antes de cerrar QA.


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


## Ronda 31 — Mapa maestro regional

- Nuevo documento: `docs/ATLAS_MAESTRO_NIGHTLINE.md`.
- Vista esquemática: `docs/ATLAS_MAESTRO_NIGHTLINE.svg` (topología, no escala ni coordenadas).
- Grafo inicial: `game/data/world/world_route_graph.json` (6 ciudades y 8 corredores bidireccionales, datos del Volumen 6).
- La Biblia maestra sigue intacta. §21 mantiene pendientes país/ubicación ficticia y escala mundial. El grafo todavía no está conectado al runtime Godot.
- Revisar el informe `docs/REVISION_TECNICA_RONDA31.md` antes de continuar con integración de carreteras y streaming.


### Continuación Ronda 31 — mapa regional
- Leer docs/REVISION_TECNICA_RONDA31.md y docs/ATLAS_MAESTRO_NIGHTLINE.md.
- Vista: docs/ATLAS_MAESTRO_NIGHTLINE.svg; datos: game/data/world/world_route_graph.json.
- API lógica: game/scripts/world/world_route_graph.gd; QA: game/tests/world_stream_smoke.gd.
- La API carga/valida el grafo y calcula rutas topológicas, pero el grafo no está aún integrado al mundo 3D ni genera carreteras.
- Revisar el resultado de GitHub Actions Godot antes de seguir. Mantener main, Biblia intacta, Godot 4.8 y sin APK.


## Seguimiento más reciente — R32 QA y §21

- §21 de `docs/Biblia del juego.txt` es «Cuestiones pendientes de decisión»: nombre del protagonista, edades exactas, país/ubicación ficticia, escala en kilómetros, número final de vehículos y clasificación por edades. Las recomendaciones de la tabla son propuestas; no fijarlas sin aprobación. Biblia SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`, intacta.
- Godot run `53232427160` falló por aserción de texto desactualizada en el workflow, aunque el smoke test llegó a validar grafo regional, clima, grip y colisión del corredor. Se corrigió el texto esperado y se añadió test de transición MET↔SIE del WorldDirector.
- Commits de corrección: `9cdf7da8ed602dc537128b0495cf26d3ef35e237` (test) y `5781e307f1ba31b3c3004fdf3359b821e1969298` (workflow). Verificar nueva CI antes de marcarlo aprobado.
- GDExtension run `53232427165` seguía ejecutándose al último chequeo; no asumir resultado.
- `WorldDirector` apunta correctamente a `../CityStream`; el cambio de perfil no significa que ya exista viaje continuo por una red vial 3D completa.


## Decisiones aprobadas más recientes — §21 (1 de enero de 2027)

- Protagonista seleccionable hombre o mujer; edad: 30 años.
- Ubicación: territorio ficticio inspirado en lugares reales, libertad creativa con realismo visual; no pertenece a un país real.
- Escala objetivo: **120–180 km²**. Rango de diseño provisional, pendiente de validación de streaming, tiempos de viaje y rendimiento Android; no equivale a mapa ya construido ni fija distancias entre ciudades.
- Pendientes §21: número final de vehículos y clasificación por edades.
- Consultar `docs/DECISIONES_APROBADAS_SECCION_21.md`. La Biblia canónica permanece intacta.


## Reanudación más reciente — Ronda 34 (2 de enero de 2027)

- Repositorio Yomboti/nightline-street-pursuit, rama main; motor Godot 4.8, objetivo Android/Mobile-Vulkan.
- El grafo topológico de seis ciudades y ocho corredores ya se carga y valida. Nuevo find_corridor_path() devuelve la secuencia exacta de corredores, orientación, ruta principal/alternativa y transición. NightlineWorldDirector.get_corridor_route() la expone al runtime.
- Smoke test ampliado para conectividad por corredor en ambos sentidos y para los metadatos aprobados del mundo. Comprobar GitHub Actions antes de declarar QA aprobado.
- Rango de mundo aprobado: 120–180 km², solo objetivo de diseño sujeto a validación; aún no existe un mapa físico de esa extensión.
- §21 completo: protagonista seleccionable hombre/mujer, edad 30, territorio ficticio inspirado en lugares reales, 120–180 km², catálogo 80–120 vehículos ampliable, objetivo PEGI 12 / ESRB Teen.
- Persisten los límites: ocho corredores no son todavía carreteras 3D transitables; el cambio de ciudad cambia perfiles, no transporta físicamente al jugador por una red continua; las seis ciudades no están completas.
- Próximo: revisar CI; preparar geometría local trazada y probada por corredor, mejorar streaming regional y continuar módulos visuales de ciudad. No modificar docs/Biblia del juego.txt; no generar APK de distribución; trabajar solo en main.


## Evidencia de QA más reciente

- NIGHTLINE Godot validation run 53235602729: SUCCESS, commit d204cdaaf2ba10dfa7aa07a99917d309158a1184. El proyecto importa, inicia y pasa el smoke test de mundo actualizado.
- El test de corredores ahora valida la continuidad y la dirección de cada trayecto. Dos sentidos pueden elegir rutas mínimas distintas si hay más de una alternativa válida.
- Visual capture run 53235602732 y GDExtension run 53235602749 estaban pendientes al último chequeo.


### Corrección pendiente de confirmar

- La captura 53235602732 generó artefactos, pero capture.log reveló parse errors por una referencia a NightlineWorldRouteGraph no resuelta en el proyecto aislado. No considerar esa captura como evidencia limpia.
- WorldDirector ahora precarga explícitamente world_route_graph.gd en commit 912234cba46a4b774571162dda2b3e6fbfcce658. Revisar Godot validation 53235774360, visual capture 53235774367 y GDExtension 53235774343 antes de marcar esta corrección como verificada.


## Reanudación más reciente — Ronda 35 (2 de enero de 2027)

- Repositorio Yomboti/nightline-street-pursuit, rama main; Godot 4.8 Mobile/Vulkan, Android objetivo.
- physical_corridor.gd genera carretera ribbon curva a partir de puntos locales o Curve3D, arcenes, líneas laterales y colisión trimesh. get_build_stats() devuelve métricas.
- world_stream_smoke.gd valida carretera por puntos y curva, colisión y medición de longitud. También verifica semillas procedurales estables por ciudad.
- city_sector.gd usa semilla = world_seed + sector_index*7919 + abs(hash(city_id)); repetible dentro de la misma ciudad y distinta entre ciudades.
- Godot validation run 53236419950 SUCCESS en commit eddf622365e613dedbf3d8f4930b56448c0bbde2. Visual capture run 53236317347 SUCCESS, log limpio, pero la escena visible continúa siendo blockout; los corredores físicos no están integrados en la escena principal.
- Captura Linux llvmpipe reportó 187.52 ms/frame GPU; no es una medición Android.
- GDExtension run 53236317323 aún en curso; build C ABI pasó, build de GDExtension Linux pendiente.
- Mantener los ocho corredores físicos como trabajo pendiente, no afirmar continuidad 3D entre ciudades. No fijar coordenadas ni distancias no aprobadas.
- Biblia del juego.txt intacta; no generar APK de distribución; seguir solo en main.

## Reanudación Ronda 36 — GDExtension CI

- Repo `Yomboti/nightline-street-pursuit`, rama `main`; Godot 4.8 Mobile/Vulkan; no APK de distribución.
- Se inspeccionó el run GDExtension `53236317323`: compilación C ABI, compilación de la extensión Linux y verificación de símbolos pasaron; falló el smoke test porque `NightlineNativeBridge` no estaba registrado en Godot tras restaurar el descriptor.
- Workflow corregido en commit `d7a4c06706283d45b3b8de74c331e8d92eab65b9`: reimportar el proyecto con `game/nightline.gdextension` presente antes de ejecutar el smoke test.
- La nueva CI está pendiente de confirmación. No afirmar GDExtension aprobada hasta ver SUCCESS.
- R35 Godot validation run `53236419950` sigue SUCCESS. Las carreteras ribbon son un generador local probado, no ocho rutas regionales completas. La escena visible continúa siendo blockout.
- No tocar `docs/Biblia del juego.txt`; decisiones §21 cerradas; continuar varios frentes sin inventar coordenadas/distancias; no generar APK.

## Reanudación Ronda 37 — carreteras y seguridad vial

- `physical_corridor.gd` ahora construye línea central discontinua configurable, guardarraíles laterales y postes por MultiMesh, además de ribbon, arcenes, bordes y colisión trimesh.
- `world_stream_smoke.gd` verifica las piezas y que puedan desactivarse. El test completó; run `53237644863` falló solo porque la cadena esperada del workflow estaba desactualizada. Corregida en commit `5d544b1f6867a93eea8c7bda2ea129705ca9fc54`; run `53237674093` pendiente.
- Visual capture run `53237644821` y GDExtension run `53237644896` aún pendientes al último chequeo.
- No integrar todavía como ocho rutas regionales: el generador solo se probó en corredores QA locales. No afirmar mejora visual hasta inspeccionar captura.
- Rama `main`; Godot 4.8; Biblia intacta; no APK; sin coordenadas/distancias globales inventadas.

## Actualización Ronda 38 (2027-01-01)

- HEAD tras R38: ver commits recientes de main (esta ronda integra la vía física por sector urbano y mejoras de silueta CAR-01..CAR-04). La vía regional continua de los 8 corredores sigue pendiente; GDExtension sigue sin validar (fallo de registro 53237644896). Leer docs/REVISION_TECNICA_RONDA38.md, CONTINUIDAD y ESTADO_ACTUAL antes de seguir. Biblia intacta.
## Actualización Ronda 39 (2027-01-01)

- HEAD tras R39: ver commits recientes de main. Novedad: peralte vial por curvatura + chevrones en el generador y por ciudad, spokes/escapes/placa ficticia en CAR-01..CAR-04, y diagnostico GDEXTENSION-DIAG (el editor aborta con 134 al registrar). Siguen pendientes los 8 corredores continuos y la prueba fisica. Leer REVISION_TECNICA_RONDA39, CONTINUIDAD y ESTADO_ACTUAL. Biblia intacta.

## Reanudación Ronda 40 — diagnóstico GDExtension (2 de enero de 2027)

- Repo Yomboti/nightline-street-pursuit, rama main; motor Godot 4.8 Mobile/Vulkan.
- El run GDExtension 53237644896 pasó compilación C ABI, build Linux, símbolos e importación sin descriptor, pero Godot abortó con código 134 al registrar la extensión restaurada; el smoke test fue omitido.
- Commit f6a8f3120706496727b74c68319812689287bdef añade GDB y captura de backtrace para identificar la causa. La nueva ejecución aún debe verificarse.
- Leer docs/REVISION_TECNICA_RONDA40.md y la última sección de CONTINUIDAD/ESTADO_ACTUAL.
- No declarar GDExtension validada; no tocar la Biblia; no generar APK; continuar en main.

## Cierre R40 — GDExtension Linux validada (2 de enero de 2027)

- Run 53244347032 SUCCESS, job linux-gdextension 164886720829 SUCCESS.
- Compilación C ABI y GDExtension Linux, registro con Godot 4.8 y smoke test pasaron.
- Smoke test: 64 instancias NightlineNativeBridge creadas/liberadas; C ABI version=1.
- Logs artifact 18443024975.
- GDExtension validada solo en Linux para registro/ciclo de vida básico; Android ARM64 y conexión con gameplay siguen pendientes.
- El aborto anterior no tiene causa raíz confirmada; no atribuir la solución a GDB.
- Continuar con pruebas Android ARM64, integración de corredores regionales y calidad visual. Biblia intacta, sin APK, solo main.

## Ronda 41 — juntas viales entre sectores (2 de enero de 2027)

- Implementado get_road_continuity_stats() en city_streamer.gd; expuestos límites/ancho en city_sector.gd.
- Smoke test exige 6 sectores con vía, 5 pares adyacentes, gap <= 0.01 m, sin diferencias de ancho.
- Commits fde807e2, c40b9b76, 628e7cd4. Leer docs/REVISION_TECNICA_RONDA41.md.
- Runs Godot 53298878699 y 53298887820; GDExtension 53298878696 y 53298887858; capturas 53298878685 y 53298887843, aún en curso en el último chequeo.
- Esto solo valida continuidad local de sectores; no completa los ocho corredores interurbanos. Biblia intacta, sin APK, sin Android físico.


## Reanudación actual — cierre R41 (2 de enero de 2027)

- Godot validation run 53298949301 SUCCESS (job 165060164536): streaming y continuidad local de juntas aprobados.
- Captura visual R41: runs 53298878685 y 53298887843 SUCCESS; artefacto 18465389058 inspeccionado. Sigue siendo blockout low-poly nocturno; no arte final.
- GDExtension runs 53298878696 y 53298887858 estaban IN_PROGRESS al último chequeo. Consultar sus estados antes de declarar resultado.
- Auditoría del build: core/godot_extension/SConstruct y gdextension-validation.yml solo construyen Linux x86_64. Android ARM64 no está implementado/validado en CI.
- Prioridades siguientes: diseñar y probar un target GDExtension Android ARM64 con NDK y godot-cpp pinned; ampliar geometría real de los ocho corredores; mejorar calidad visual con variedad arquitectónica/materiales/iluminación y capturas comparables; luego pruebas físicas en Xiaomi Mi 10T Pro.
- No inferir Android listo desde Linux. No declarar construidos los ocho corredores. Biblia intacta; solo main; no generar APK sin autorización.


## Reanudación Ronda 42 — Android ARM64 (2 de enero de 2027)

- Nuevo job android-arm64-gdextension en .github/workflows/gdextension-validation.yml; NDK 28.1.13356709, Android API 24, ABI arm64-v8a.
- Compila core CMake y GDExtension SCons en debug/release; verifica ELF AArch64 y publica artefacto CI.
- game/nightline.gdextension ahora incluye android.debug.arm64 y android.release.arm64.
- Commits 7f6013f4 y 345b30a7. Run 53299363359 pendiente; consultar jobs 165061461014 (Android) y 165061461189 (Linux) antes de declarar éxito.
- Leer docs/REVISION_TECNICA_RONDA42.md. Aun con CI SUCCESS, falta validar carga de extensión en Godot Android y en Xiaomi Mi 10T Pro. No generar APK de distribución; Biblia intacta; solo main.


### Incidencia y corrección CI Android R42

- Run 53299363359 falló en setup-android por paquete antiguo `tools` no disponible; no llegó a compilar.
- Corregido en fca444229b8b81b369adf88a0d5f0d366aef18a1 con `packages: ''`. Consultar el próximo run antes de considerar Android ARM64 compilado.


### Segunda corrección del entorno Android R42

- El run 53299365983 falló en el setup SDK por paquete obsoleto `tools`; no llegó a compilar.
- Commit 901b9e420324fa588429eb68d2e2d64fe2e99379 elimina setup-android y localiza el SDK/sdmanager preinstalado. Esperar un nuevo run y revisar antes de afirmar éxito.


### Actualización GDExtension Linux R41

- Runs 53298878696 y 53298887858 SUCCESS en todos los pasos: C ABI, build Linux, registro bajo GDB y smoke test de ciclo de vida del puente nativo.
- Linux x86_64 queda validado en esa revisión; Android ARM64 sigue pendiente de un job nuevo con SDK corregido.


### Tercera corrección CI Android R42

- Run 53299523379 aceptó licencias, pero falló al devolver la tubería `yes | sdkmanager --licenses` por pipefail/SIGPIPE.
- Corregido en ad9aed17fb8684be285fd3cabca049fa0263b13a. Esperar nueva ejecución y confirmar NDK/build/ELF antes de marcar Android ARM64.


### Estado de CI R42 más reciente

- Run 53299623752 (commit ad9aed17): jobs Android 165062294956 y Linux 165062294593 IN_PROGRESS. Android superó localización del SDK y estaba instalando NDK/SCons; compilación pendiente.


### R42 — último diagnóstico de Android ARM64

- Run 53299623752 ya instala SDK/NDK y clona godot-cpp, pero CMake Android falló en `NightlineInterop.cpp`: Clang no acepta helpers con retorno C++ bajo linkage C (`-Wreturn-type-c-linkage`, `-Werror`).
- Corregido en commit 4992ec711a93b81f75a536a8011de29bf7b737ad moviendo helpers fuera de `extern "C"`; ABI pública sin cambios.
- Consultar la siguiente ejecución de GDExtension y verificar CMake, SCons debug/release y ELF AArch64. Android sigue no validado.


### Último estado CI R42

- Run 53299753831: todos los módulos C++ compilaron y pasaron pruebas en Debug y Release.
- Run 53299753909: GDExtension Linux y Android seguían IN_PROGRESS; job Android 165062708718 instalando NDK/SCons. Verificar estado final antes de declarar Android ARM64 válido.


## Reanudación Ronda 43 — detalles arquitectónicos

- Cambios en `game/scripts/world/city_sector.gd`: bandas horizontales, balcones/barandillas para LOC-COS y LOC-ANT, tuberías para LOC-IND. MultiMesh; sin nuevas luces dinámicas.
- Tests añadidos para verificar perfiles de fachada en cuatro ciudades. Commits 14a9918a, c9e9b67d, 83cf98f4.
- Leer `docs/REVISION_TECNICA_RONDA43.md`.
- CI: Godot run 53300134943 queued; captura visual 53300134883 in_progress; GDExtension run 53300134896 queued. Verificar resultados y revisar captura antes de afirmar mejora visual.
- GDExtension Android anterior 53299753909 ya pasó CMake core ARM64 y estaba en compilación SCons debug/release; resultado final pendiente.


### R43 — incidencia y corrección del workflow

- Run 53300134943: importación/arranque correctos; test de streaming y perfiles de fachada ejecutó y pasó. Fallo final por grep con mensaje antiguo.
- Corregido en 0407ad69bd374455adf7f2ce49c2af1417f69ec1. Consultar nuevo run para confirmar CI.


### Resultado de CI R43

- Godot validation run 53300209360 SUCCESS (job 165064142601): importación, escena, comprobación de errores y test de streaming/fachadas aprobados.
- Captura visual 53300134883 seguía in_progress; inspeccionar cuando termine.
- GDExtension Android run 53299753909 seguía en compilación SCons debug/release; no declarar Android ARM64 aprobado hasta confirmar ELF/artefacto.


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


## Ronda 45 — última continuidad

- R44 fue aprobada por Godot 4.8 (run `53300591126`).
- R45 amplía QA: barandillas y losas de balcón emparejadas, altura máxima dentro del perfil urbano, y landmark característico para cada una de las seis ciudades. Verificar run posterior al commit `b1c0d753` antes de marcar R45 aprobada.
- Captura real de run `53300591130` inspeccionada: blockout low-poly, no arte final.
- GDExtension Android ARM64 pendiente de terminar SCons debug/release y verificar ELF AArch64; sin APK de distribución.
- Mantener Biblia canónica intacta, rama `main`, Godot 4.8 y no inventar coordenadas globales/distancias.


## Continuidad Ronda 46 — mapa, carreteras y relieve

- Repositorio `Yomboti/nightline-street-pursuit`, rama `main`; Godot 4.8, Mobile/Vulkan objetivo.
- Nuevo `game/scripts/world/terrain_sector.gd`: terreno procedural por sector, perfiles de relieve de seis ciudades, malla y colisión trimesh. `city_sector.gd` adapta carretera, aceras/cordones y bases de edificios a la elevación.
- QA R46 comprueba terreno/colisión en seis perfiles y relieve de Sierra Norte. Consultar run Godot disparado por el commit `93c92ea4` o posterior; no declarar éxito sin resultado.
- R45 Godot CI `53300823765` SUCCESS. GDExtension `53300742386` seguía en SCons Android/Linux al último chequeo.
- Todavía no está terminado el mapa regional: ocho corredores tienen topología lógica, pero faltan sus trazados 3D completos, ubicaciones y distancias globales aprobadas. No inventar coordenadas/longitudes. Próximo: verificar CI R46, inspeccionar captura, reforzar continuidad de cotas en juntas y construir los corredores con datos espaciales aprobados.
- Biblia intacta; no ramas; no APK de distribución.

- R46 añadió `regional_corridor.gd`, constructor de carretera regional curva con colisión y elementos viales. QA crea una curva sintética, no uno de los ocho trazados canónicos.
- Terreno: normales calculadas por gradiente; props y landmarks ajustados a la altura local. CI R46 actualizado por último commit `c5a9600f`; comprobar run asociado antes de afirmar éxito.

- `game/data/world/corridor_design_targets.json` contiene los ocho rangos provisionales de longitud derivados de los tiempos mm:ss y velocidad arcade 140–170 km/h propuestos en Vol. 6 de la Biblia. Son referencias de diseño, no distancias medidas ni coordenadas. Smoke test verifica coincidencia de los ocho enlaces.

- Ajustados los normales de la malla ribbon de carretera a la pendiente local para evitar iluminación plana en subidas, bajadas y peraltes.

- Afinados los perfiles topográficos: Sierra Norte incorpora crestas y valles más marcados; Valle del Desierto añade ondulación de dunas; Costa Azul incorpora una caída costera gradual en el flanco exterior. Las seis ciudades conservan continuidad determinista entre sectores.

- Corregida la elevación de tuberías y carteles del Distrito Industrial para que partan de la cota real de cada edificio.
- Nueva validación Godot R46 en cola: run `53301736968` sobre commit `4cf25cf7`; comprobar también los cambios posteriores de tipado/relieve antes de cerrar la ronda.


## R46 — último refuerzo de carreteras regionales
El constructor de corredores regionales valida puntos finitos y rechaza puntos consecutivos duplicados/casi duplicados. QA incorpora una prueba negativa. Commits: `406e62897aa796c2169852e36a055e4a90fdb386` y `8e7eefc0d523e9e5275f094e995f045d9f588326`. CI pendiente; no afirmar validación hasta consultar los runs nuevos. Los ocho corredores interurbanos no están terminados porque la geometría global de ciudades sigue sin aprobación.


## Última ronda — Ronda 47 (2 de enero de 2027)

- Continuar desde `main`, HEAD actual; consultar la revisión `docs/REVISION_TECNICA_RONDA47.md`.
- El streamer compara nueve muestras transversales de relieve en cada junta de sector. El QA espera 45 muestras y cero diferencias mayores de 0,01 m.
- No declarar la ronda aprobada hasta revisar GitHub Actions. Esto no sustituye el trazado global de las seis ciudades ni la geometría de los ocho corredores.
- Mantener Biblia intacta, no crear ramas, no generar APK sin autorización.

- QA R47 también coteja los nombres de ruta principal/alternativa de los ocho corredores y recalcula sus longitudes provisionales desde los tiempos/velocidades declarados; commit `ce656128b0f7c637122abe2906b90de98b97d247`.


## Ronda 48 — 2 de enero de 2027

- Revisar `docs/REVISION_TECNICA_RONDA48.md` y validar los runs CI asociados al commit más reciente.
- Sistemas añadidos: perfiles de altura/bioma con smoothstep, constructor de puente/túnel y QA de ambos tipos.
- Los ocho corredores siguen sin trazados globales: no inventar coordenadas. Las fracciones de transición en `corridor_design_targets.json` son guías provisionales. RTE-04 requiere subtrazado espacial separado para el túnel de roca.
- Mantener Biblia intacta, rama `main`, sin APK de distribución no autorizado.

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


## Ronda 50 — atlas geográfico global y mapas urbanos

- Leer `docs/REVISION_TECNICA_RONDA50.md` y los nuevos mapas `docs/ATLAS_GEOGRAFICO_R50.svg` / `docs/ATLAS_CIUDADES_R50.svg`.
- Marco de diseño 13,5 × 11,5 km (155,25 km²), con anclas globales para seis ciudades y ocho rutas principales/alternativas. Preserva la distribución del Atlas Maestro original.
- Datos: `game/data/world/world_geography_layout.json` y `city_district_layouts.json`.
- RTE-04 incluye viaducto principal y túnel de roca secundario; verificar la nueva construcción secuencial y sus colisiones.
- Se corrigió el error de inferencia de tipos de `corridor_structure.gd` detectado por run 53303066262. Ejecutar/inspeccionar CI nuevo; no asumir éxito.
- Pendiente: transformar perfiles locales a coordenadas globales, conectar extremos con ciudades, construir calles y sectores completos, completar alternativas físicas, validar gálibos con vehículos finales y probar Android físico.
- Mantener Biblia intacta, rama `main`, Godot 4.8 Mobile/Vulkan, sin APK de distribución.

### Addendum R50 — integración del marco geográfico

- `corridor_spatial_profiles.gd` registra los ocho perfiles 3D sobre el trazado global principal y reconcilia elevaciones en las seis anclas urbanas.
- Cotas de diseño: MET 120 m, COS 8 m, IND 25 m, SIE 500 m, VAL 180 m, ANT 70 m.
- QA incluye pendientes y longitud de los perfiles registrados, endpoints X/Z y elevación, seis mapas de POI y ocho alineaciones principales/alternativas.
- El mapa regional está documentado y enlazado; no declarar finalizadas las calles urbanas ni las rutas alternativas físicas. Consultar el resultado de CI más reciente.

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

![Mapa geográfico global NIGHTLINE R50](docs/ATLAS_GEOGRAFICO_R50.svg)

Archivo: [docs/ATLAS_GEOGRAFICO_R50.svg](docs/ATLAS_GEOGRAFICO_R50.svg)

**Atlas urbano R50 (seis planos, calles esquemáticas y POI):**

![Atlas urbano de las seis ciudades R50](docs/ATLAS_CIUDADES_R50.svg)

Archivo: [docs/ATLAS_CIUDADES_R50.svg](docs/ATLAS_CIUDADES_R50.svg)

**Atlas Maestro original que gobierna la distribución:**
- [docs/ATLAS_MAESTRO_NIGHTLINE.md](docs/ATLAS_MAESTRO_NIGHTLINE.md)
- [docs/ATLAS_MAESTRO_NIGHTLINE.svg](docs/ATLAS_MAESTRO_NIGHTLINE.svg)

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


### Registro de publicación de continuidad
- Consolidación de los cinco documentos completada en `main`; commits documentales: `aff035512eb60d176150211b69ae851539c0528e`, `29f935c2170ce05d5db782fddde2fe622afb4c48`, `7e10732cc70e0bce023ee5630b52e84b84465264`, `c7bc3d6bef3deeeee6fc5b8e913c3394a9b62631` y `c48b056b8c1427c61721e8591005457dc3107ced`.
- El corte técnico del código se auditó en HEAD `e02c04e40b559aacda61535ae6514af19163ede6`; los commits posteriores de esta secuencia consolidan documentación y referencias, no sustituyen el estado técnico ni acreditan CI adicional.


## Última verificación — Ronda 51 (2 de enero de 2027)

- Último commit de código QA: 76ac27950f6658ed09cf590efab72d4e09da5f47 (verificar el HEAD real de main antes de continuar; commits documentales posteriores pueden existir).
- Corregidos el bloque mal indentado, la aserción de referencia geográfica, la pendiente excesiva de la carretera curva sintética QA y el texto de la aserción final del workflow.
- Godot #209 (53311775191) SUCCESS; GDExtension #177 (53311707229) sigue en compilación Linux/Android ARM64. Captura visual #160 (53311707200) SUCCESS; artefacto 18471521723 inspeccionado, muestra el prototipo blockout y no la calidad final.
- Registro de decisiones actualizado: §21.4, §21.5 y §21.6 aprobados como objetivos; 13 decisiones siguen pendientes.
- Biblia maestra sin modificar; SHA conservado 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368.
- Mapas R50 siguen incluidos en continuidad: ATLAS_GEOGRAFICO_R50.svg, ATLAS_CIUDADES_R50.svg y Atlas Maestro original.
- Informe: docs/REVISION_TECNICA_RONDA51.md.
