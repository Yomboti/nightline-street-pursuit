# Ronda 14 — validación del guardado y trazabilidad HUD/interop

**Fecha:** 1 de enero de 2027  
**Rama:** main  
**Biblia:** sin modificaciones; SHA conocido `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`.

## 1. SYS-07 — límites y validación de datos

Se endureció la entrada del sistema de guardado:
- Solo acepta Slot 1, Slot 2 y Slot 3; identificadores fuera del rango se rechazan antes de acceder a archivos.
- Se validan tamaños de strings, cantidades de elementos, mapas y colecciones antes de serializar.
- Se valida el estado producido por un migrador antes de escribir el nuevo esquema.
- Los ajustes globales también se limitan al tamaño máximo del formato.

Pruebas añadidas/ampliadas:
- Rechazo de ranuras inválidas en save/load.
- Rechazo de payload de personaje por encima del máximo de 16 MiB.
- Migración no disponible: el lector nuevo falla sin modificar el guardado antiguo, que sigue siendo legible por la versión anterior.
- Corrupción de un byte del contenido con CRC incorrecto y recuperación desde .bak.
- Se mantienen los casos previos de independencia de ranuras, recuperación y migración persistida.

### Incidencia de CI y corrección

La ejecución `53175592566` falló en Debug y Release porque la primera modificación dejó sin uso el helper `validSlot`, y `-Werror` convirtió el warning en error. La corrección posterior reutilizó el helper compartido; se añadió además validación del payload antes de serializar.

Ejecución de seguimiento `53175708554`: Debug SUCCESS; Release todavía en curso al redactar este registro. No se declara la matriz completa aprobada hasta que termine Release.

## 2. SYS-08 — HUD y entrada móvil

Se añadió `docs/SYS-08_HUD_INPUT_TRAZABILIDAD.md` a partir del texto literal de la Biblia. Incluye:
- distribución de minimapa, Heat, posición, contador, pausa, velocímetro, marcha, nitro, integridad, radio y aviso térmico;
- tres modos táctiles: flechas, volante flotante e inclinación con calibración;
- editor de controles con límites de tamaño y opacidad definidos por la Biblia;
- relación con SYS-01, SYS-02, SYS-03, SYS-07, SYS-09 y SYS-10;
- mando Bluetooth marcado pendiente §21.

No se crearon Canvas, prefabs, Input Actions ni scripts Unity. La matriz no es implementación.

## 3. Interoperabilidad Unity/C++

Se amplió `docs/CONTRATO_INTEROP_UNITY_CPP.md` con las estructuras reales existentes en los headers C++ y dos límites concretos:
- SYS-02 mantiene colección de vehículos dentro del objeto; el bridge no puede exponer referencias C++ y debe decidir snapshots o buffers caller-owned.
- SYS-07 contiene mapas, vectores y strings; requiere DTO versionado completo o formato de transferencia, sin truncar variables narrativas ni configuraciones.

No se creó todavía ABI ni P/Invoke porque el proyecto Unity no existe y no hay un destino real donde probar carga de biblioteca y marshalling.

## 4. Recuperación de fuentes históricas

El árbol completo de `main` no contiene fuentes anteriores identificables de SYS-01 VehicleCore ni SYS-08/09 HUD & Input. La Biblia contiene requisitos completos, pero no sustituye el código fuente perdido. No se reconstruyen ni se inventan implementaciones antiguas. Se mantienen la matriz SYS-01 y la nueva matriz SYS-08 como trazabilidad.

## 5. Estado técnico

- SYS-07: código C++ actualizado; CI de seguimiento parcial al redactar; no durabilidad Android.
- SYS-08: trazabilidad documental completa contra la Biblia; sin implementación.
- Interop: contrato ampliado; sin plugin, C ABI o P/Invoke.
- Unity: sin proyecto ejecutable ni escena implementada.
- Android físico: sin pruebas.
- APK: no generado.
- Biblia: intacta.

### Resultado final de CI

La ejecución de seguimiento `53175708554` terminó con **Debug SUCCESS y Release SUCCESS** para los módulos C++ portables de `core/`. La incidencia de la ejecución anterior queda corregida.

## 6. Seguimiento adicional de SYS-07

Se añadió una prueba adversa de migrador que intenta producir un nombre de personaje por encima del máximo del formato. La carga debe fallar antes de serializar el esquema nuevo, y la versión anterior debe seguir pudiendo leer el guardado original. También se cubre corrupción de un byte con CRC inválido y recuperación desde `.bak`.

GitHub Actions run `53175862030`, commit `357d3f253afd61054f8c32e9e6b1d90cf2055a9a`: **Debug SUCCESS y Release SUCCESS**. La ejecución incluye el test adverso de migración y la recuperación CRC.

## 7. Trabajo paralelo SYS-01

Se añadió `docs/SYS-01_PLAN_PRUEBAS_CONDUCCION.md` para convertir los requisitos de conducción de la Biblia en casos verificables: clases/tracciones, cinco superficies, transmisión, frenada, drift, nitro, caso térmico restringido a LOC-VAL/EV-21, colisiones, reset y asistencias SYS-10.

Es un plan de QA; no implementa física, no añade coeficientes y no sustituye el código histórico SYS-01 que no se localizó.
