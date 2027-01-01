# SYS-07 — Hardening del formato portable y matriz de fallos

**Ronda:** 14  
**Estado:** validación de entradas implementada en C++; durabilidad nativa Android e integración autosave siguen pendientes.

## 1. Endurecimiento incorporado

- Rechazo de identificadores de ranura distintos de Slot 1, Slot 2 y Slot 3 antes de construir rutas.
- Validación previa a serialización del estado completo: campos de personaje, variables narrativas, eventos, vehículos, mapas, coleccionables, talleres, miradores, récords, ciudad y garaje.
- Límite por string de 16 MiB y límite por colección/mapa de 100.000 elementos, alineados con los límites defensivos del lector binario existente.
- Rechazo de estado migrado si el migrador entrega datos fuera de los límites del formato.
- Validación del payload de ajustes de usuario antes de serializarlo.
- El lector binario comprueba que el cursor no haya superado el tamaño del buffer antes de calcular bytes restantes.
- Conversión de enteros con signo a/desde su representación binaria mediante `std::bit_cast`, evitando conversiones fuera de rango dependientes de implementación.
- Pruebas para ranuras inválidas en save/load, payload por encima de 16 MiB y migrador adverso que intenta generar un estado fuera de límites; se comprueba que el guardado anterior sigue siendo legible.
- Prueba de corrupción de un byte con CRC incorrecto y recuperación desde `.bak`.
- Prueba de migración no disponible: la versión nueva devuelve error y el guardado anterior sigue siendo legible por el lector de esquema antiguo.

## 2. Matriz de fallos y estado real

| Escenario | Protección actual | Pendiente |
|---|---|---|
| Slot fuera de 1–3 | Rechazo antes de escribir/leer | Pruebas save/load con identificadores inválidos añadidas |
| String o colección fuera de límites | Rechazo previo a serializar; lector acota | Casos de límite exacto y máximo + 1 para cada familia |
| Temporal incompleto | Lectura de verificación antes de promover | Inyección de fallo durante escritura |
| CRC incorrecto | Rechazo del archivo y búsqueda de respaldo | Matriz individual para actual, .bak, espejo por slot y espejo global |
| Fallo al restaurar respaldo | Carga devuelve error explícito | Simular todos los puntos de fallo de rename |
| Migrador no disponible/falla | Carga devuelve error | Fixtures de cada versión de esquema |
| Migrador devuelve estado fuera de límites | Rechazo antes de serializar esquema nuevo | Test adverso añadido; el original sigue siendo legible por la versión anterior |
| Corte después de escribir temporal | No hay garantía durable | Sincronización nativa y pruebas de corte en Android |
| Corte tras rotación o promoción | Flujo de recuperación parcial por archivos | Matriz de interrupción por etapa y filesystem |
| Fallo al actualizar espejos tras guardar principal | Save devuelve fallo aunque el archivo principal ya pueda estar actualizado | Definir resultado parcial/recuperable sin informar falso éxito |

## 3. Durabilidad: limitación importante

El flujo actual usa `ofstream::flush`, cierre, lectura de verificación y renombrados. Esto no garantiza que los datos y metadatos hayan llegado al almacenamiento físico ante pérdida de energía. No se marca como guardado durable.

Antes de cerrar SYS-07:
1. Definir interfaz de almacenamiento con operaciones de escritura, sincronización de archivo, reemplazo y sincronización de directorio.
2. Implementar el backend Android privado usando operaciones nativas apropiadas.
3. Mantener un backend portable para pruebas sin atribuirle garantía Android.
4. Probar terminación forzada en cada etapa del protocolo y recuperación en el siguiente arranque.
5. Conectar los cinco grupos de autosave y la restricción de guardado manual durante carrera/persecución.

## 4. Resultado de CI

GitHub Actions run `53175862030`, commit `357d3f253afd61054f8c32e9e6b1d90cf2055a9a`: **Debug SUCCESS y Release SUCCESS**. Incluye el test del migrador adverso y la recuperación CRC. No se ejecutó Unity ni Android físico.

## 5. Canon preservado

Se mantienen tres ranuras, respaldo espejo, CRC32, .tmp → .bak → actual, migración delegada y ajustes de accesibilidad separados. No se inventan valores por defecto ni reglas de gameplay. La Biblia no se modifica.
