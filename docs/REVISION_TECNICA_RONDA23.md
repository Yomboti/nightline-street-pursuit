# Revisión técnica — Ronda 23

**Fecha:** 1 de enero de 2027  
**Motor:** Godot 4.8 — Mobile/Vulkan  
**Rama:** `main`  
**Biblia:** SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`; intacta.

## Trabajo en paralelo

### 1. GDExtension: investigación y corrección del enlace nativo
- Se inspeccionaron los logs de la primera carga real de la GDExtension.
- La compilación de SCons y el enlace de la biblioteca compartida habían terminado, pero Godot rechazó la carga por símbolo indefinido de `TrafficSystem::canSpawn`. Esto demostró que el enlace directo de `nightline_interop` no incorporaba correctamente los archivos estáticos dependientes `nightline_police` y `nightline_traffic`.
- Corregido `core/godot_extension/SConstruct`: rutas de bibliotecas para interop/police/traffic y orden de enlace explícito `nightline_interop`, `nightline_police`, `nightline_traffic`.
- Añadido `-Wl,--no-undefined` en Linux para que el linker rechace símbolos sin resolver antes de producir una biblioteca inválida.
- Añadida comprobación `ldd -r` en el workflow y fallo explícito si aparecen símbolos indefinidos o dependencias no encontradas.
- El workflow Godot GDExtension run #8 `53213639231` se encontraba en compilación SCons cuando se cerró este informe; la carga real todavía no estaba validada.
- Los runs anteriores #6/#7 terminaron en FAILURE al cargar la biblioteca por el símbolo indefinido. No se ocultan esos fallos.
- El puente sigue exponiendo solo la versión ABI 1; todavía no integra operaciones de SYS-02/SYS-03 en gameplay ni tiene build Android arm64.

### 2. Streaming: evitar trabajo innecesario
- Ampliado `game/tests/world_stream_smoke.gd` para mover el coche dentro del mismo sector y verificar que no se crean ni liberan sectores adicionales.
- La aserción exige que se mantengan seis sectores activos, seis creados y cero liberados al moverse de z=0 a z=1.
- Godot validation run #39 `53213639203`: SUCCESS. Importación, arranque headless, aserciones de escena y smoke test ampliado aprobados.
- Se mantienen las pruebas previas de determinismo, salto largo, retorno y frontera negativa exacta -64 m.

### 3. Cobertura del núcleo C++
- Actualizado `.github/workflows/gdextension-validation.yml` para compilar el árbol CMake completo y ejecutar `ctest --output-on-failure` antes de compilar GDExtension.
- Esto añade ejecución conjunta de pruebas de guardado, tráfico, policía e interop al flujo de integración nativa.
- El workflow actualizado aún no había iniciado una ejecución visible al cierre de este informe; no se declara esa suite aprobada por adelantado.

### 4. Higiene de repositorio
- Actualizado `.gitignore` para ignorar `game/.godot/`, `game/bin/`, el checkout temporal de `godot-cpp`, binarios generados de SCons y su base de estado.
- Se evita incorporar bibliotecas nativas compiladas o cachés locales por accidente.

## Evidencia CI

- Godot run #39 `53213639203`: SUCCESS.
- GDExtension run #8 `53213639231`: IN_PROGRESS en SCons al corte; carga pendiente.
- GDExtension runs previos #6/#7: FAILURE en carga por símbolo indefinido de TrafficSystem; corrección de enlace aplicada después.
- Los resultados actuales son Linux headless; no representan validación Android física.

## Estado y límites

- El scaffold Linux GDExtension está creado y compiló previamente, pero su carga no se considera validada hasta que un run posterior a la corrección pase.
- El enlace explícito de las dependencias estático y la prohibición de símbolos indefinidos son cambios nuevos pendientes de CI.
- No hay biblioteca GDExtension Android arm64 ni preset Android Godot.
- No se configuró clave de firma ni secretos; no se generó APK de distribución.
- La firma del APK instalado sigue sin verificarse; no prometer actualización in-place hasta comparar certificado y paquete.
- SYS-01 sigue en estado de auditoría: la matriz de trazabilidad canónica no es implementación ni sustituye la fuente original.
- El streaming es infraestructura procedural de prueba, no seis ciudades completas ni la campaña.
- No se modificó la Biblia ni se cerró ninguna decisión §21.

## Próximos frentes

1. Cerrar CI GDExtension con compilación sin símbolos indefinidos y carga real de la clase puente.
2. Revisar resultados de CTest completo y corregir cualquier regresión.
3. Añadir pruebas de ciclo de vida y manejo de errores del puente nativo.
4. Diseñar bindings para tráfico/policía solo contra los contratos y la Biblia, sin exponer punteros a GDScript.
5. Preparar exportación Android después de confirmar certificado del APK existente y paquete compatible.
