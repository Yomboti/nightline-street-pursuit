# Plan de integración nativa — Godot 4.8 / Android

**Estado (Ronda 25):** scaffold GDExtension Linux compila y pasa el chequeo ELF. Run #11 compiló, pero el proceso del editor Godot abortó con código 134 durante importación headless; el log no aporta causa concluyente. Workflow actualizado en commit `9447e383a402efa186478efbfc94bb2d516ffbd2` para importar con descriptor temporalmente desactivado y probar después la carga nativa en runtime. Ejecución de seguimiento pendiente. La carga y ABI siguen sin aprobar; Android aún no integrado.
**Motor:** Godot 4.8, renderer Mobile/Vulkan.
**Rama:** main.

## Objetivo

Conectar el núcleo C++20 existente con Godot sin reescribir sus reglas en GDScript y sin exponer contenedores STL, excepciones C++ ni propiedad de memoria interna a Godot.

La ruta elegida es una GDExtension C++ que actúe como adaptador. La fachada C ABI existente se conserva como frontera estable entre el adaptador y los módulos portables.

## Estado real verificado

- core/traffic: módulo SYS-02 con reglas de tráfico y pruebas C++.
- core/police: módulo SYS-03 con Heat, fases, arresto y pruebas C++.
- core/save: módulo SYS-07 con slots, CRC32, backups, migración y pruebas C++.
- core/interop: fachada C ABI experimental para SYS-02 y SYS-03, con handles opacos, estructuras versionadas, tamaños y códigos de estado.
- core/interop/CMakeLists.txt construye actualmente nightline_interop sin declarar explícitamente SHARED; no debe asumirse que ya existe una biblioteca Android compartida.
- Ronda 22 añade un scaffold en `core/godot_extension/`, descriptor Linux en `game/nightline.gdextension` y prueba `game/tests/gdextension_smoke.gd`.
- El scaffold expone `NightlineNativeBridge.get_interop_abi_version()` y enlaza la fachada C ABI existente; no integra aún las funciones SYS-02/SYS-03 como nodos de gameplay.
- El descriptor actual solo declara Linux x86_64 debug/release. No hay todavía biblioteca Android arm64, preset Android Godot ni build NDK.
- SYS-07 todavía no está expuesto por la fachada C ABI. No inventar ni simular esa API.

## Evaluación de dependencia godot-cpp (1 de enero de 2027)

- Se confirma en la documentación oficial Godot 4.8 que `godot-cpp` es el binding C++ oficial para GDExtension y que la selección de API se realiza con `api_version=4.x`; ya no se debe asumir que existe una rama separada por cada versión menor.
- El repositorio oficial `godotengine/godot-cpp` documenta que la línea 10.x usa versionado independiente y puede dirigirse a Godot 4.3 o posterior mediante `api_version`.
- Candidato técnico: repositorio oficial `https://github.com/godotengine/godot-cpp`, con API objetivo 4.8. El repositorio declara licencia MIT.
- Revisión fijada y utilizada en CI: `10.0.1-stable`, SHA `7d69bf214ce5f4bd2a75ce9047f606bdd536e679`, licencia MIT; se fija en el workflow mediante checkout explícito y `api_version=4.8`.
- Regla de compatibilidad: apuntar a la API mínima necesaria; una extensión que requiere una API más nueva no debe asumirse compatible con motores anteriores. Para esta producción se valida explícitamente Godot 4.8.
- Fuentes oficiales consultadas: Godot 4.8, “About godot-cpp” y “Getting started”; README del repositorio godotengine/godot-cpp.

## Scaffold creado en Ronda 22

- `core/godot_extension/SConstruct` construye una biblioteca GDExtension para Linux y enlaza `nightline_interop`, `nightline_police` y `nightline_traffic` estáticas, compiladas con PIC y en orden de dependencia.
- `core/godot_extension/src/NightlineNativeBridge` expone la versión de ABI a GDScript a través de `NightlineNativeBridge`.
- `game/nightline.gdextension` declara únicamente binarios Linux x86_64 para debug/release.
- `game/tests/gdextension_smoke.gd` verifica que Godot carga la clase y obtiene ABI 1.
- `.github/workflows/gdextension-validation.yml` compila núcleo + extensión, importa el proyecto y ejecuta la prueba headless. La validación de carga sigue pendiente; ver informe Ronda 24.
- No declarar integración funcional de tráfico/policía ni Android hasta añadir métodos de operación, validar su lifecycle y probar arm64.

## Arquitectura prevista

1. Godot/GDScript: escenas, renderizado, física de presentación, HUD, audio, cámara, streaming y orquestación.
2. NightlineGodotExtension (C++): clases Godot registradas mediante godot-cpp; valida parámetros y expone métodos de alto nivel.
3. Fachada C ABI: funciones nl_traffic_* y nl_police_*, handles opacos y DTOs de tamaño/versionado.
4. Núcleo C++20: reglas de tráfico y policía. El adaptador no duplica sus decisiones.

Flujo:

GDScript -> clases GDExtension -> C ABI versionada -> módulos C++20

## ABI y seguridad

- Comprobar nl_interop_abi_version() al inicializar; rechazar versiones no compatibles.
- Mantener struct_size en todos los DTOs y códigos NLInteropStatus.
- Los handles se crean y destruyen dentro del wrapper; no pasar punteros crudos a GDScript.
- No permitir que excepciones C++ crucen el límite C ABI/Godot.
- No exponer std::vector, std::string ni objetos C++ a GDScript.
- Definir claramente qué hilo posee cada handle. Primera integración: llamadas serializadas desde el hilo principal; no compartir handles concurrentemente.
- Validar valores finitos, límites de capacidad, enums y UTF-8 antes de llamar al núcleo.
- Registrar errores con códigos y mensajes acotados; no incluir información personal.

## Targets Android

- ABI principal: arm64-v8a para el dispositivo objetivo Snapdragon 865.
- ABI secundaria: armeabi-v7a solo si se decide mantener soporte 32-bit.
- Android NDK/CMake deben producir la biblioteca compartida de la extensión y sus dependencias.
- Añadir un descriptor .gdextension con rutas por plataforma/arquitectura y registrar el entry point correcto.
- La versión de godot-cpp debe fijarse a una revisión compatible con Godot 4.8; no seguir master sin pin.
- El workflow debe compilar la extensión y validar que el APK de prueba incluye la biblioteca arm64 y el descriptor. Esto no demuestra que el plugin cargue en teléfono.

## Orden de implementación

1. Cerrar la prueba CI del scaffold Linux y corregir cualquier error de build/carga.
2. Añadir pruebas de ABI incompatible y liberación de handles; evitar exponer punteros a GDScript.
3. Enlazar SYS-02: crear/destruir NLTrafficHandle, spawn, deactivate, evaluate y active count.
4. Enlazar SYS-03: Heat, update, fase, cooldown y resolución de arresto; mapear DTOs sin exponer memoria.
5. Diseñar API C ABI de SYS-07 por separado, con almacenamiento durable y contrato de fallos antes de conectar guardado.
6. Configurar export preset Android y compilar la extensión arm64 con NDK.
7. Verificar carga real en el Mi 10T Pro y medir coste de llamadas, memoria, latencia y pausa/reanudación.

## Criterios de aceptación

- CI Linux: build limpio, carga GDExtension, ABI compatible, pruebas SYS-02/SYS-03 y ausencia de fugas de handles.
- CI Android: biblioteca arm64 presente, dependencias resueltas y APK de prueba firmado solo como artefacto técnico de CI.
- Dispositivo físico: extensión cargada, tráfico/policía responden correctamente, guardado probado aparte, sin cierres ni bloqueos.
- Ningún sistema se declara integrado por el mero hecho de compilar una biblioteca.

## Restricciones de canon y producción

- No modificar docs/Biblia del juego.txt.
- No resolver por suposición decisiones pendientes de §21.
- No reducir las seis ciudades ni la campaña para acomodar la integración.
- No sustituir SYS-01 histórico ausente por la física arcade provisional.
- No generar APK de distribución sin autorización explícita.
