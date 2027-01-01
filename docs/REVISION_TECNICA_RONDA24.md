# Revisión técnica — Ronda 24

**Fecha:** 1 de enero de 2027  
**Rama:** `main`  
**Motor:** Godot 4.8, Mobile/Vulkan  
**Fuente canónica:** `docs/Biblia del juego.txt` (sin modificaciones; SHA conocido: `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`).

## Resumen

Ronda 24 se centra en comprobar el estado real de la integración GDExtension y corregir documentación desactualizada. No se declara carga nativa aprobada.

## Evidencia de CI

- C++ workflow run `53213817066` (#41): **SUCCESS** en Debug y Release. Los pasos de configuración CMake, build de módulos portables y CTest terminaron correctamente.
- GDExtension workflow run `53213639231` (#8): build SCons terminó correctamente; el chequeo `ldd -r` se ejecutó sin mostrar `undefined symbol` ni `not found`. Sin embargo, Godot terminó abortado con código 134 durante el paso `--headless --editor --path game --quit`, antes de ejecutar `gdextension_smoke.gd`. El log disponible no contiene una causa concluyente; no atribuir el aborto a una causa no demostrada.
- GDExtension workflow run `53213817121` (#11): estaba en curso en la fase “Build Linux GDExtension” al último chequeo. No se puede declarar resultado final.
- Godot run #39 `53213639203`: **SUCCESS**, incluyendo la prueba de que el movimiento dentro del mismo sector no provoca churn de streaming.

## Estado técnico

- El enlace nativo se ordena como `nightline_interop`, `nightline_police`, `nightline_traffic`; SCons aplica `--no-undefined` y el workflow verifica con `ldd -r`.
- La GDExtension compila en Linux, pero la carga en Godot no está validada debido al aborto del proceso editor en run #8.
- `NightlineNativeBridge` expone solamente la versión ABI 1. No integra aún el gameplay SYS-02/SYS-03.
- No existe binario Android arm64 validado, export preset Android verificado ni prueba en el dispositivo físico.
- SYS-07 sigue sin fachada C ABI ni integración Godot.

## Próximas tareas

1. Obtener logs completos del run #11 y confirmar si llega al import y a la prueba de carga.
2. Si Godot vuelve a abortar, aislar el problema: probar importación con extensión temporalmente desactivada, cargar la extensión en un proyecto mínimo, y capturar stderr/core dump sin ocultar errores. No desactivar permanentemente la extensión para conseguir un falso verde.
3. Añadir pruebas de lifecycle y ABI incompatible cuando la carga mínima esté estable.
4. Después integrar SYS-02/SYS-03 mediante handles opacos y validación de DTOs; no exponer punteros ni STL a GDScript.
5. Diseñar la API C ABI SYS-07 desde su contrato canónico antes de conectarla.
6. Preparar Android arm64 solo después de validar Linux.

## Límites y protección del canon

- No modificar `docs/Biblia del juego.txt` ni cerrar por suposición decisiones pendientes de §21.
- El streaming procedural actual no representa las seis ciudades completas.
- Tráfico y conducción visual siguen siendo prototipos parciales, no sistemas canónicos completos.
- No generar APK de distribución. La firma permanente sigue bloqueada hasta inspeccionar el certificado del APK instalado.
