# Ronda 13 — revisión técnica paralela

**Fecha:** 1 de enero de 2027  
**Rama:** main  
**Canon:** Biblia maestra sin modificaciones.  
**Alcance:** endurecimiento del diagnóstico, validación defensiva de SYS-03, auditoría de los límites de SYS-02/03/07 y preparación de la escena vertical Unity.

## 1. Diagnóstico local

### NightlineLogBootstrap
- Se limita cada registro individual a 64 Ki caracteres antes de escribirlo.
- Motivo: una excepción o stack trace excepcionalmente grande no debe producir por sí sola una parte superior al límite nominal de 5 MiB.
- El registro truncado conserva el comienzo y añade `[RECORD_TRUNCATED]`.
- La rotación por sesión y la retención de diez sesiones completas se mantienen.

### NightlineLogCatalog
- La comprobación inicial de tamaño se conserva como rechazo temprano.
- La lectura final ahora utiliza un buffer máximo de `maximumBytes + 1` y permite detectar si el archivo activo creció entre la comprobación y la lectura.
- Se abre con acceso compartido de lectura/escritura para poder inspeccionar el archivo de sesión que todavía está recibiendo registros.
- Se elimina el BOM UTF-8 si existiera.
- La lectura sigue limitada a 512 KiB por defecto y 5 MiB como máximo explícito.

**Pendiente:** compilar en Unity, probar rotación con mensajes enormes, lectura concurrente y retención en Android. No existe validación de Editor ni dispositivo.

## 2. SYS-03 — validación defensiva de entradas

- `maySpawnUnit` ahora rechaza distancias NaN e infinitas; una distancia no finita ya no puede autorizar una aparición.
- `update` rechaza de forma segura muestras no finitas de tiempo desde pérdida visual, delta de tiempo o velocidad.
- Ante una muestra inválida devuelve la fase/progreso actual sin avanzar timers, abrir taller ni disparar arresto.
- Se añadieron pruebas para NaN e infinito.

Este endurecimiento no cambia Heat, unidades, enfriamientos, tácticas ni umbrales canónicos. La lógica espacial y la IA policial siguen pendientes.

## 3. Auditoría de los módulos existentes

| Sistema | Implementación actual | Límite confirmado |
|---|---|---|
| SYS-02 Tráfico | Capacidad 12–22, anti-spawn 90/160 m, semiplano frontal conservador, IDs activos, slots reutilizables, cues de señalización/cruce y regla de curva ciega | No hay carriles, semáforos, rutas, intersecciones, maniobras ni pooling de actores Unity |
| SYS-03 Policía | Tabla Heat 1–5, fases, temporizador de búsqueda/enfriamiento, multiplicador de escondite, acceso a taller, umbral de aparición, hueco señalizado y resolución básica de arresto | No hay patrullas espaciales, línea de visión, cámaras físicas, flanqueo, bloqueos dinámicos, HUD ni conexión a eventos |
| SYS-07 Guardado | Serialización versionada, CRC32, tres ranuras, .tmp/.bak, espejos, recuperación y migrador delegado | No hay fsync Android, almacenamiento Unity durable, autosave conectado ni QA físico |

No se amplía el alcance de los sistemas mediante parámetros inventados. La documentación de SYS-02 y SYS-03 sigue siendo la descripción del alcance inicial, no una declaración de IA terminada.

## 4. SYS-07 — revisión de durabilidad

La implementación portable utiliza flush y operaciones de archivo, pero eso no equivale a persistencia durable ante pérdida de energía. La integración Android debe definir una capa de escritura/sincronización nativa y probar interrupciones reales. No se añade una falsa garantía portable ni se marca el sistema como terminado.

La siguiente matriz de fallo debe ejecutarse antes de cerrar SYS-07:
1. Fallo antes de crear .tmp.
2. Fallo durante escritura de .tmp.
3. Fallo después de flush, antes de validar bytes.
4. Fallo después de validar .tmp, antes de rotar actual.
5. Fallo después de rotar actual a .bak.
6. Fallo después de promover .tmp, antes de actualizar espejos.
7. Corrupción independiente de cada respaldo.
8. Migración fallida y migración exitosa seguida de segundo arranque.

## 5. Auditoría de la estructura de Android heredada

El árbol contiene un módulo Android antiguo cuya `MainActivity.kt` instancia un `WebView` y carga `file:///android_asset/index.html`. Se conserva como prototipo heredado; **no** se considera el juego Unity ni la aplicación nativa final solicitada.

La dirección de producción continúa siendo Unity 6.7 LTS + URP. No se crea una nueva versión WebView/Canvas para sustituir el juego. Antes de iniciar el proyecto Unity habrá que decidir qué archivos heredados se conservan solo como referencia y cuáles se retiran, sin borrar historial ni material útil.

## 6. Siguiente fase de validación

- Confirmar en GitHub Actions los jobs Debug y Release de los cambios C++.
- Recuperar o inspeccionar los fuentes completos de SYS-01 y SYS-08 históricos; no reconstruirlos a partir de resúmenes.
- Crear el proyecto Unity real cuando el entorno de desarrollo permita ejecutar Unity Editor.
- Implementar primero una escena técnica vertical acotada en LOC-MET/Vértice, sin añadir eventos, diálogos ni cambios narrativos.
- Medir rendimiento y estabilidad en hardware real antes de definir mínimos Android o expandir las seis ciudades.

## 7. Estado honesto de esta ronda

- **Código fuente modificado:** logger, catálogo de logs, SYS-03 y pruebas SYS-03.
- **Documentación creada:** esta revisión y la especificación de escena vertical.
- **Compilación Unity:** no ejecutada.
- **Pruebas Android físicas:** no ejecutadas.
- **C++ CI:** pendiente de resultado tras el push de los cambios.
- **APK:** no generado.
- **Biblia:** sin modificar.

## 8. Resultado de integración continua

GitHub Actions **Core C++ tests**, ejecución `53174861323` (commit de cambios SYS-03 `5739d75f0d54da1f76d02fbc509b65a1a427691e`): **Debug SUCCESS y Release SUCCESS**. El workflow compila y ejecuta CTest para todos los módulos portables de `core/` (SYS-02, SYS-03 y SYS-07).

Esto valida los módulos C++ en los runners de CI. No valida Unity, el plugin C ABI, Android físico ni rendimiento gráfico.
