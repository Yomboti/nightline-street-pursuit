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

- La fachada solo cubre SYS-03.
- SYS-02 necesita definir cómo devolver snapshots de tráfico sin exponer referencias o contenedores C++.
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
2. Añadir SYS-02 con buffers de salida caller-owned o consultas indexadas, tras fijar ownership y límites.
3. Diseñar SYS-07 por DTO completo/transferencia versionada y backend de almacenamiento durable Android.
4. Mantener SYS-01 conducción separado: recuperar fuentes históricos si aparecen; no sustituirlos por física especulativa.
5. Añadir pruebas de threading/ABI y validación Android arm64 antes de declarar integración.
