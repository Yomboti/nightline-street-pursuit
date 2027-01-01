# Revisión técnica — Ronda 22

**Fecha:** 1 de enero de 2027  
**Motor:** Godot 4.8 — Mobile/Vulkan  
**Rama:** `main`  
**Biblia:** SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`; sin cambios.

## Trabajo paralelo realizado

### 1. Streaming: saltos largos y límites negativos
- Ampliado `game/tests/world_stream_smoke.gd` para probar un salto de larga distancia, regreso desde ese salto y el límite exacto de -64 m.
- Se comprueba que el rango activo se reemplaza sin acumular nodos y que el conteo de hijos del streamer permanece en seis.
- La primera ejecución Ronda 22, Godot Actions #34, run `53212821508`, falló porque la expectativa de creación/liberación no contemplaba dos sectores que se solapan al volver desde el sector -1 al sector 3.
- Corregida la expectativa con el solapamiento real (37 creados, 31 liberados, pico de seis activos).
- Godot Actions #37, run `53212987004`: SUCCESS. Importación, arranque, prueba streaming/determinismo, saltos largos, límite negativo, tráfico de demostración, acelerador y perfiles gráficos completados.

### 2. Primera GDExtension Godot/C++20
- Revisado el repositorio oficial `godotengine/godot-cpp`.
- Fijada la dependencia a `10.0.1-stable`, commit `7d69bf214ce5f4bd2a75ce9047f606bdd536e679`, licencia MIT. La revisión incluye sincronización con Godot 4.8 stable.
- Añadido `core/godot_extension/SConstruct`, que compila la extensión C++20 y enlaza la fachada `nightline_interop` con el núcleo portable PIC.
- Añadida clase `NightlineNativeBridge`, que consulta `nl_interop_abi_version()` y expone el resultado a GDScript.
- Añadido descriptor `game/nightline.gdextension` para Linux x86_64 debug/release.
- Añadida prueba `game/tests/gdextension_smoke.gd`, que exige ABI versión 1.
- Añadido workflow `.github/workflows/gdextension-validation.yml` con pin SHA, build CMake, build SCons y carga headless en Godot 4.8.
- La CI ha completado instalación de herramientas, checkout del pin y build del núcleo C ABI; compilación de GDExtension y carga en Godot todavía pendientes al redactar este informe.
- Esto es un primer puente de verificación, no integración de tráfico/policía en gameplay. No hay todavía Android arm64, descriptor Android, SYS-07 C ABI ni prueba física.

### 3. Firma permanente y actualizaciones APK
- Auditoría del módulo Android heredado: `app/build.gradle.kts` declara `applicationId = com.yomboti.nightline` y `versionCode = 1`.
- El workflow heredado `.github/workflows/build-apk.yml` ejecuta `assembleDebug`, por lo que no constituye una cadena release estable; no se debe distribuir como APK oficial de actualización.
- El proyecto Godot `game/` todavía no tiene `export_presets.cfg` ni identificador Android configurado.
- Añadido `docs/ANDROID_RELEASE_SIGNING.md`: paquete, clave permanente, secretos de CI, verificación apksigner, versionCode y bloqueo hasta identificar el certificado del APK actualmente instalado.
- No se creó ni se guardó una clave privada. No se configuraron secretos. No se generó APK de distribución.
- No se puede garantizar actualización sin desinstalar hasta comparar el SHA-256 del certificado instalado con el certificado que se utilizará en producción.

### 4. Auditoría documental
- Actualizado `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md` con la revisión exacta de godot-cpp y el estado del scaffold.
- Corregido `docs/SYS-07_AUTOSAVE_CONTRACT.md` para que indique que el contrato aún no está conectado a Godot.
- No se modificó la Biblia ni se cerró ninguna decisión §21.

## Evidencia CI

- Godot #34 `53212821508`: FAILURE en la aserción final de contadores; el resto de la importación y arranque pasó. Fallo visible y corregido.
- Godot #37 `53212987004`: SUCCESS con streaming ampliado.
- GDExtension #1 `53212942651`: build CMake del núcleo C ABI SUCCESS; compilación SCons pendiente al corte.
- GDExtension #2 `53212986883`: build CMake del núcleo C ABI SUCCESS; compilación SCons pendiente al corte.
- Los resultados de CI son pruebas Linux headless, no validación Android física.

## Límites y riesgos abiertos

- El descriptor actual solo incluye Linux x86_64.
- No hay biblioteca GDExtension Android arm64 ni export preset Android de Godot.
- La clase puente solo prueba carga y lectura de ABI; todavía no expone operaciones SYS-02/SYS-03.
- SYS-07 no tiene aún fachada C ABI.
- SYS-01 original sigue pendiente de recuperar; no sustituirlo por el prototipo arcade.
- El streaming sigue siendo infraestructura procedural de prueba, no las seis ciudades canónicas completas ni la campaña.
- No se ha inspeccionado el certificado del APK instalado en el teléfono.
- No se ha probado en Android físico ni se ha generado APK de distribución.
- Biblia intacta; §21 permanece abierto.

## Próximos frentes paralelos

1. Cerrar y corregir la compilación/carga Linux de GDExtension.
2. Añadir pruebas de ABI incompatible, lifecycle y liberación de handles.
3. Exponer operaciones SYS-02 y SYS-03 a través del puente sin pasar punteros a GDScript.
4. Diseñar fachada C ABI SYS-07 a partir de su contrato canónico.
5. Configurar export preset Android, paquete y firma después de inspeccionar el APK instalado.
6. Ampliar QA de streaming, identidad de sectores y límites de memoria.
7. Recuperar fuentes originales SYS-01/08/09 antes de declarar esos sistemas integrados.
