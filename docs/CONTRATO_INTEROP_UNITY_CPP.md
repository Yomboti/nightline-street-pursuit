# Contrato propuesto de interoperabilidad C++20 ↔ Unity C#

**Estado:** diseño técnico preliminar; no implementado ni aprobado como ABI final.
**Motor:** Unity 6.7 LTS + URP.
**Regla:** el núcleo core/ permanece C++20 portable y no incluye cabeceras ni tipos de Unity.

## 1. Objetivo

Conectar SYS-02 (tráfico), SYS-03 (policía) y SYS-07 (guardado) con Unity mediante una frontera pequeña, verificable y reemplazable. La capa C# adapta el estado de escena y presenta resultados; el núcleo decide reglas de dominio.

## 2. Frontera de módulos

| Capa | Responsabilidad | No debe hacer |
|---|---|---|
| Unity C# adapters | Recoger inputs de escena, convertir unidades/IDs, llamar al bridge y aplicar resultados | Duplicar reglas canónicas dentro de MonoBehaviours |
| Bridge nativo C ABI | Validar argumentos, convertir DTOs y controlar ciclo de vida de objetos C++ | Renderizar, leer GameObjects o decidir gameplay |
| C++20 core | Ejecutar reglas deterministas y persistencia portable | Depender de Unity, Android SDK, JNI o APIs gráficas |
| Android platform storage | Proveer rutas privadas, reemplazo durable y operaciones específicas de plataforma | Cambiar el formato de dominio sin migración |

## 3. Reglas ABI propuestas

- Exponer una interfaz C estable mediante extern "C"; no exportar clases C++, STL, excepciones, referencias ni std::string a través de P/Invoke.
- Usar tipos de ancho fijo y estructuras con campo struct_size/versión para evolución compatible.
- Los textos cruzan como UTF-8 con puntero + longitud explícita; no asumir terminación nula ni codificación ANSI.
- Los arrays cruzan como puntero + cantidad; el propietario y la duración de cada buffer deben estar definidos por función.
- Ninguna excepción C++ puede cruzar la frontera. Cada función devuelve un código de resultado; una API de mensajes de error acotados todavía no está definida.
- Los handles opacos tienen creación/destrucción explícitas. No se pasan punteros a objetos Unity al código nativo.
- No retener punteros a memoria administrada después de retornar. Si una operación requiere datos, copiarlos durante la llamada.
- No usar callbacks nativos hacia C# en el primer corte; el flujo será llamada síncrona C# → C ABI → C++.
- Exportar símbolos explícitamente y comprobar arquitectura/ABI del binario en cada build Android.
- El bridge debe ser independiente del renderer y de URP.

## 4. Contratos por sistema

### SYS-02 — tráfico
C# suministra snapshot de jugador (posición, dirección y tipo de vía), candidato de aparición e identificador estable. C++ devuelve autorización/denegación y directivas/cues. Unity crea, mueve y recicla los GameObjects mediante su propio pool. El núcleo no controla transformaciones ni NavMesh.

### SYS-03 — policía
C# entrega Heat, visibilidad, disparo reciente de cámara, estado de escondite, tiempos transcurridos, velocidad y condición de rodeo. C++ devuelve fase, progreso de enfriamiento, permiso de taller y resultado de arresto. La selección espacial de patrullas, visión, navegación, animación, HUD y diálogos pertenecen a adaptadores/sistemas Unity aún por implementar.

### SYS-07 — guardado
No exponer ProgressionState directamente: contiene STL y mapas. Diseñar un DTO C compatible o una serialización de transferencia versionada antes de crear la función ABI. El adaptador debe mapear todos los campos canónicos, preservar tres ranuras, respaldo, CRC, migración y ajustes globales separados. La capa Android debe aportar sincronización durable; flush/rename portable no bastan para garantizarla.

## 5. Ciclo de vida y errores

- Inicializar la biblioteca una vez por proceso y liberar handles antes del cierre cuando corresponda.
- Comprobar resultado de cada llamada; nunca interpretar un error como valor por defecto válido.
- Registrar código de error y contexto técnico en el logger local sin incluir tokens, datos personales ni blobs completos de guardado.
- Si la biblioteca nativa no carga, no declarar que los sistemas están operativos: mostrar error controlado y evitar corromper progreso.
- La política de threading todavía debe definirse por sistema; no llamar a Unity APIs desde threads nativos.

## 6. Validación antes de integración

1. Pruebas unitarias C++ Debug/Release existentes.
2. Pruebas ABI nativas de tamaños, versión, UTF-8, errores y ciclo de vida (parcial SYS-03 implementado; SYS-02/SYS-07 pendientes).
3. Pruebas P/Invoke en Unity Editor para plataforma de desarrollo.
4. Build Android arm64 y comprobación de carga de biblioteca.
5. Pruebas en dispositivo: latencia, memoria, estabilidad, pérdida de foco y cierre.
6. SYS-07: interrupción durante guardado, recuperación, migración y persistencia durable en almacenamiento privado.

## 7. No decidido / no implementado

- Nombres y firmas definitivas de producción; las firmas SYS-03 actuales son experimentales.
- DTO completo de SYS-07 y su estrategia de transferencia.
- Política de threading y frecuencia de llamadas de SYS-02/SYS-03.
- Plataforma de Editor y arquitecturas Android adicionales.
- Integración CMake/NDK con Unity y empaquetado del plugin.
- No existe todavía proyecto Unity, plugin integrado, P/Invoke ni prueba Android.

## 8. Estado de interfaces reales del núcleo

La inspección de los encabezados actuales confirma las estructuras que deben mapearse, sin exponerlas directamente por P/Invoke:

- SYS-02: `TrafficProfile`, `PlayerFrame`, `SpawnCandidate`, `TrafficDirective`, `TrafficResponse` y `TrafficVehicle`.
- SYS-03: `Heat`, `HeatProfile`, `Situation`, `UpdateResult` y `ArrestResult`.
- SYS-07: `Slot`, `ProgressionState`, `VehicleState`, `UserSettings` y `LoadResult`.

Antes de definir la ABI final, hay que resolver dos asuntos de diseño:
1. SYS-02 mantiene un vector de vehículos dentro del objeto; el bridge debe decidir si expone snapshots por consulta o buffers caller-owned, sin entregar referencias C++.
2. SYS-07 contiene mapas, vectores y strings; requiere un DTO versionado completo o serialización de transferencia. La capa de transferencia debe cubrir todos los campos enumerados por la Biblia y no puede truncar silenciosamente configuraciones o variables narrativas.

La ABI experimental descrita abajo no se considera ABI de producción. No se declara integración hasta probar P/Invoke y carga nativa en un proyecto Unity real.


## 9. Adaptador experimental SYS-03 (Ronda 15)

**Estado:** implementado como fachada C experimental para SYS-02/SYS-03; SYS-03 y SYS-02 pasaron CI en el seguimiento de Ronda 15 (run 53176762180, Debug/Release). No está integrada en Unity ni aprobada como ABI final.

Archivos:
- `core/interop/include/nightline/interop/NightlineInterop.h`
- `core/interop/src/NightlineInterop.cpp`
- `core/interop/tests/NightlineInteropTests.cpp`
- `core/interop/CMakeLists.txt`

La interfaz expone:
- `nl_interop_abi_version()` y versión inicial `1`.
- SYS-02: `nl_traffic_create(capacity, out_handle)` / `nl_traffic_destroy(handle)`, `nl_traffic_can_spawn`, `nl_traffic_add`, `nl_traffic_deactivate`, `nl_traffic_evaluate` y `nl_traffic_active_count`.
- SYS-03: `nl_police_create(heat, out_handle)` / `nl_police_destroy(handle)`.
- `nl_police_update(handle, situation, result)`.
- `nl_police_resolve_arrest(handle, request, result)`.

Los tipos públicos son C simples de tamaño fijo, con `struct_size` en cada DTO. El handle oculta `PoliceSystem`; no se exportan clases C++, STL, referencias ni memoria propiedad del núcleo. Los textos de garaje se reciben como UTF-8 + longitud y se validan/copían durante la llamada; el núcleo no retiene el puntero. Los booleanos viajan como `uint8_t`. Los errores se devuelven mediante `NLInteropStatus`; ninguna excepción debe cruzar la ABI.

Los valores numéricos actuales de fase siguen el orden del enum C++: 0=Cooldown, 1=Pursuit, 2=Search. Heat válido: 1–5. Cada handle es de uso serial por el llamador; la seguridad de llamadas concurrentes no está implementada ni prometida.

Pruebas incorporadas: versión ABI, creación/validación de Heat y capacidad de tráfico, actualización de fase, structs de tamaño insuficiente, flags booleanos inválidos, spawn/add/duplicados/desactivación/conteo, cues de tráfico, arresto y límites de créditos, UTF-8 inválido, punteros nulos y destrucción segura de handles nulos.

**Límites importantes:** la fachada cubre parcialmente SYS-02 y SYS-03; no expone SYS-07 ni snapshots del vector de vehículos. No tiene función de consulta de mensaje de error, no define threading concurrente, no se ha compilado como biblioteca Android arm64, no se ha cargado desde C# y no se ha ejecutado en Unity Editor ni en un dispositivo. La exportación Windows aún no está validada. Mantener esta interfaz experimental hasta completar revisión de ABI, P/Invoke, NDK y pruebas de dispositivo.


### Verificación adicional de cabecera C

El build integrado habilita compilador C además de C++ y compila `core/interop/tests/CAbiHeaderSmoke.c` como C11. Esto verifica que el encabezado público no depende de sintaxis C++ al ser consumido por una capa C. CI run `53176928250`: Debug SUCCESS y Release SUCCESS, incluyendo el smoke test C11. Sigue sin ser prueba P/Invoke/Android.
