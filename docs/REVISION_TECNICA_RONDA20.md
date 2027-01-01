# Revisión técnica — Ronda 20

**Fecha:** 1 de enero de 2027  
**Motor:** Godot 4.8 — Mobile/Vulkan  
**Rama:** `main`  
**Biblia:** SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`; sin cambios.

## Trabajo paralelo realizado

### 1. Streaming de mundo — diagnóstico de ciclo de vida
- `NightlineCityStreamer` ahora mantiene contadores de sectores creados, liberados y máximo simultáneo, y expone `get_stream_stats()` para diagnóstico/pruebas.
- Cada actualización de ventana registra centro, activos, creados, liberados y pico mediante `NightlineLog`.
- Los contadores son instrumentación del prototipo; no son mediciones de memoria/GPU ni un presupuesto de rendimiento.

### 2. QA del streaming bidireccional
- El smoke test ahora avanza el jugador, retrocede a coordenadas negativas y vuelve a avanzar.
- Comprueba seis sectores activos en cada ventana, límites esperados de índices y coherencia de contadores de creación/liberación.
- Godot Actions run `53208469197` (#28): SUCCESS; importación, arranque, aserciones de escena y prueba ampliada de streaming pasaron.
- La prueba es headless en Linux; no demuestra estabilidad, FPS ni rendimiento Android físico.

### 3. Preparación de enlace nativo C++
- `core/CMakeLists.txt` marca los módulos estáticos `nightline_save`, `nightline_traffic`, `nightline_police` y `nightline_interop` con `POSITION_INDEPENDENT_CODE ON`, requisito práctico para enlazarlos dentro de una biblioteca compartida.
- Añadido `core/interop/tests/SharedLinkSmoke.cpp` y target compartido `NightlineExtensionLinkSmoke`, que enlaza la fachada C ABI y sus dependencias estáticas.
- Este target es una prueba de enlace de biblioteca compartida, no una GDExtension: no registra clases Godot, no usa godot-cpp y no produce biblioteca Android.
- Los commits de CMake y prueba están publicados; la validación C++ remota de este nuevo target queda pendiente de confirmar.

## Límites y pendientes
- No existe todavía descriptor `.gdextension`, binding godot-cpp fijado, entry point Godot ni biblioteca Android arm64.
- SYS-07 sigue sin fachada C ABI; no se ha inventado ni simulado.
- El streaming actual sigue siendo infraestructura procedural de prueba, no las seis ciudades completas de la Biblia.
- El tráfico ambiental no sustituye SYS-02 y el manejo provisional no sustituye SYS-01.
- No se ha probado en Android físico ni se ha generado APK de distribución.
- Las 16 decisiones de §21 permanecen pendientes.

## Próximos frentes
1. Verificar CI C++ del target compartido y corregir cualquier fallo antes de continuar.
2. Fijar y documentar una revisión godot-cpp compatible con Godot 4.8 y su licencia antes de introducir dependencia.
3. Crear un esqueleto mínimo GDExtension desktop que exponga únicamente versión ABI y ciclo de vida; luego conectar SYS-02/SYS-03.
4. Diseñar por separado una fachada C ABI para SYS-07 con contrato de durabilidad y errores.
5. Recuperar los fuentes originales SYS-01/08/09 antes de reemplazar prototipos.
6. Mantener la infraestructura de streaming trazada a las seis ciudades canónicas, sin inventar barrios o contenido.
