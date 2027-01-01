# Revisión técnica — Ronda 21

**Fecha:** 1 de enero de 2027  
**Motor:** Godot 4.8 — Mobile/Vulkan  
**Rama:** `main`  
**Biblia:** SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`; sin cambios.

## Trabajo paralelo

### 1. QA de generación procedural
- Ampliado `game/tests/world_stream_smoke.gd` para crear dos sectores de prueba con idéntico `world_seed` e índice.
- Se comparan las 18 transformaciones de edificios del MultiMesh, tanto origen como base, con comparación aproximada.
- Se valida reproducibilidad determinista de la disposición de edificios bajo el mismo seed/índice.
- No se usa esta prueba para afirmar que sectores diferentes representen barrios/ciudades canónicos ni que el arte sea definitivo.

### 2. Corrección de CI basada en evidencia
- Runs #29–#32 fallaron durante el desarrollo de la prueba: inicialmente la búsqueda del nodo MultiMesh era incorrecta; después se detectó que la comparación inicial de Transform3D completo no era una buena aserción para este smoke test.
- Se cambió la prueba para localizar nodos por tipo y comparar explícitamente origen/base de cada instancia con `is_equal_approx`.
- Se actualizó el marcador esperado en `.github/workflows/godot-validation.yml`.
- Godot Actions run `53209895735` (#33), commit `d645c310ba52e73044c2882daaba1c854fdc0138`: SUCCESS. Importación, arranque, aserciones de escena y smoke test de streaming/generación determinista completados.
- Los runs fallidos permanecen visibles en el historial; no se ocultan.

### 3. Selección técnica godot-cpp
- Revisadas las páginas oficiales Godot 4.8 y el repositorio oficial godotengine/godot-cpp.
- Candidato: binding oficial godot-cpp, licencia MIT, API objetivo 4.8 mediante `api_version=4.8`.
- La documentación oficial actual indica que las versiones 10.x usan versionado independiente y permiten seleccionar la API objetivo con `api_version`; no se debe seguir `master` sin fijar commit.
- No se añadió submódulo ni se fijó SHA todavía: queda pendiente probar una revisión inmutable en CI antes de introducir dependencia.
- Plan actualizado: `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md`.

## Estado y límites
- La biblioteca compartida del núcleo C++ y todas las pruebas portables ya pasaron en Debug/Release: Actions #32–#34, incluyendo el target `NightlineExtensionLinkSmoke`.
- Esto verifica enlace de biblioteca compartida y núcleo portable; todavía no es una GDExtension Godot ni un binario Android.
- No existe aún descriptor `.gdextension`, binding integrado, entry point ni biblioteca Android arm64.
- SYS-07 sigue sin fachada C ABI. SYS-01 original sigue pendiente de recuperar; no reemplazar por el prototipo arcade.
- Streaming sigue siendo infraestructura procedural de prueba; las seis ciudades canónicas completas y la campaña permanecen sujetas a la Biblia.
- No Android físico, no APK de distribución. §21 permanece abierto.

## Siguientes frentes
1. Seleccionar y fijar SHA de godot-cpp tras build limpio con API 4.8.
2. Implementar GDExtension mínima desktop que exponga versión ABI y lifecycle, con test de carga real en Godot.
3. Mantener en paralelo auditoría SYS-01 y contrato C ABI SYS-07 sin inventar sistemas ausentes.
4. Ampliar pruebas de streaming en límites, saltos largos y liberación de nodos.
5. Planificar pruebas Android arm64 y rendimiento en dispositivo, sin generar APK de distribución.
