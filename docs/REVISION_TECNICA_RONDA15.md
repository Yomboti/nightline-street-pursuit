# NIGHTLINE: STREET PURSUIT — Revisión técnica Ronda 15

**Fecha:** 1 de enero de 2027  
**Rama:** `main`  
**Commit de código C ABI:** `3d4844c03ed1169a4bc2cb990ac23d4150386a72`  
**CI:** run `53176284133` — Debug SUCCESS, Release SUCCESS  
**Biblia:** SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368` (sin cambios)

## 1. Objetivo

Dar un primer paso de código real hacia la interoperabilidad C++20 ↔ Unity C#, sin afirmar que existe un plugin Unity o una ABI final. Se seleccionó SYS-03 porque sus entradas y salidas son acotadas y no requieren transferir los mapas/vectores complejos de SYS-07.

## 2. Cambios implementados

- Añadido `core/interop/` y conectado al build unificado en `core/CMakeLists.txt`.
- Añadido `NightlineInterop.h`: interfaz pública C, versión ABI 1, códigos de estado, handle opaco y DTOs `V1` con `struct_size`.
- Añadido `NightlineInterop.cpp`: adaptación a `PoliceSystem`, validación de Heat y booleanos, comprobación de UTF-8, copia de la cadena durante la llamada y contención de excepciones.
- Añadido `NightlineInteropTests.cpp`: pruebas de ciclo de vida, entradas inválidas, structs cortas, actualización de fase, resolución de arresto, límites de créditos, UTF-8 inválido y punteros nulos.
- Actualizado `docs/CONTRATO_INTEROP_UNITY_CPP.md` con el alcance experimental, enumeraciones y limitaciones.

## 3. Resultado de validación

GitHub Actions run `53176284133`:
- Configure Debug y Release: SUCCESS.
- Build Debug y Release: SUCCESS.
- CTest Debug y Release: SUCCESS.

La ejecución incluye los módulos C++ portables existentes y el nuevo objetivo `NightlineInteropTests`. No se ejecutó Unity, P/Invoke, Android NDK, empaquetado arm64 ni prueba en dispositivo.

## 4. Límites conocidos

- La fachada cubre operaciones iniciales de SYS-02 y SYS-03; SYS-07 todavía no está expuesto.
- SYS-02 todavía necesita definir una API de snapshots/consulta de vehículos sin exponer referencias o contenedores C++.
- SYS-07 necesita un DTO/transferencia completa para no truncar progreso, eventos, mapas, vehículos, configuraciones o variables narrativas.
- No hay garantía de seguridad concurrente por handle; el llamador debe serializar el uso.
- No se implementó API de mensaje de error, plugin Unity, carga dinámica, P/Invoke ni integración Android.
- No se ha validado exportación Windows ni ABI en arquitecturas distintas de la compilación CI actual.
- Las firmas actuales son experimentales; no deben considerarse contrato final hasta probarlas desde C# y Android.

## 5. Estado del proyecto preservado

- Se mantuvo el trabajo en `main`.
- La Biblia no se editó y conserva el SHA indicado arriba.
- No se creó proyecto Unity ni se ejecutó Unity Editor.
- No se generó APK ni se inició un build de distribución.
- No se cerraron decisiones pendientes de §21.

## 6. Siguiente trabajo

1. Revisar la fachada con pruebas de marshalling C# cuando exista el proyecto Unity.
2. Completar snapshots/consulta de SYS-02 con buffers caller-owned o consultas indexadas, tras fijar ownership y límites.
3. Diseñar SYS-07 por DTO completo/transferencia versionada y backend de almacenamiento durable Android.
4. Mantener SYS-01 conducción separado: recuperar fuentes históricos si aparecen; no sustituirlos por física especulativa.
5. Añadir pruebas de threading/ABI y validación Android arm64 antes de declarar integración.


## 7. Extensión paralela SYS-02 y corrección de CI

Después de la primera validación se amplió la misma fachada experimental a SYS-02:
- Creación/destrucción de `NLTrafficHandle` con capacidad validada dentro del rango 12–22.
- Funciones C para comprobar spawn, añadir vehículo, desactivar por ID, evaluar directivas y consultar cantidad activa.
- DTOs versionados por tamaño para PlayerFrame, SpawnCandidate, TrafficDirective y TrafficResponse; no se exporta el vector C++ interno.
- Pruebas de capacidad inválida, spawn permitido, alta, ID duplicado, cues de cruce, bloqueo de frenazo brusco en curva ciega durante carrera, desactivación y conteo.

La primera ejecución de esta ampliación, run `53176699520`, falló en Debug y Release durante compilación porque el target interop no heredaba la ruta pública de cabeceras de `nightline_traffic`. Se corrigió la dependencia en `core/interop/CMakeLists.txt` enlazando `nightline_traffic`.

CI de seguimiento `53176762180`: **Debug SUCCESS y Release SUCCESS**, con configure, build y CTest completados en ambas configuraciones. La corrección y la ampliación quedan registradas; no se oculta el fallo inicial.

El bridge ahora cubre operaciones iniciales de SYS-02/SYS-03, pero no devuelve snapshots de vehículos ni implementa IA espacial, no expone SYS-07 y sigue sin Unity/P/Invoke/Android.


## 8. Compatibilidad del encabezado C

- Se habilitó C además de C++ en `core/CMakeLists.txt`.
- Se añadió `core/interop/tests/CAbiHeaderSmoke.c`, que incluye la cabecera pública y compila como C11.
- CI run `53176928250`: **Debug SUCCESS y Release SUCCESS**, con build y CTest completados en ambas configuraciones.
- Esta comprobación confirma compatibilidad sintáctica C11 del encabezado, no el enlace de una aplicación C, ni P/Invoke, ni Android arm64.
