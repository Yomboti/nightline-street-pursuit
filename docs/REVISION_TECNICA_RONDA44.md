# Revisión técnica Ronda 44 — inventario de fachada de seis ciudades

Fecha: 2 de enero de 2027  
Rama: main  
Motor: Godot 4.8 / Mobile-Vulkan objetivo

## Objetivo

Hacer medible la presencia de detalles arquitectónicos por identidad urbana y extender la comprobación automatizada a las seis ciudades canónicas, sin cambiar la Biblia, la topología regional ni la escala aprobada.

## Cambios

- `game/scripts/world/city_sector.gd`: `get_visual_stats()` expone tres métricas:
  - `facade_band_instances`
  - `balcony_instances`
  - `industrial_pipe_instances`
- `game/tests/world_stream_smoke.gd`: la auditoría revisa Metrópolis, Costa Azul, Distrito Industrial, Sierra Norte, Valle del Desierto y Ciudad Antigua. Contrasta el contador expuesto con el `MultiMesh.instance_count` real del nodo esperado.
- `.github/workflows/godot-validation.yml`: la aserción final se alinea con el nuevo mensaje de seis ciudades para evitar el falso fallo de grep desactualizado.

## Commits

- `528189e4c4905e21d7b0e035a20218f7be71fb69` — métricas de inventario visual por sector.
- `f403d1a5b4520b5df0aa4d9f51c28f86776d49d9` — QA de fachadas para seis ciudades.
- `2a1c9a4cbce0a2b79a65a845c60369d5f68871b0` — aserción CI alineada.
- Documentación R44: continuidad `d56aa454`, estado `a91a2ee2`, changelog `0377bb25`, handoff `34a77757`.

## Evidencia y límites

- Godot validation R43, run `53300209360`: SUCCESS.
- Visual capture R43, run `53300134883`: SUCCESS; artefacto `18465574868` descargado e inspeccionado. La imagen conserva un blockout low-poly con niebla; no es arte final ni demuestra por sí sola un salto de calidad visual.
- El run Godot activado por los cambios R44 debe revisarse antes de marcar estas nuevas aserciones como aprobadas.
- GDExtension Android ARM64: no se ha confirmado todavía SCons debug/release, verificación ELF AArch64 y publicación del artefacto. El core C++ Android ARM64 sí había compilado, pero eso no demuestra que la extensión completa esté lista.
- Los ocho corredores existen como topología lógica. El generador de carretera está probado en geometría local/sectores, no hay todavía ocho carreteras regionales 3D completas e integradas.
- No se han realizado pruebas físicas de runtime en el Xiaomi Mi 10T Pro.

## Próximas prioridades simultáneas

1. Cerrar el run Godot R44 y corregir cualquier fallo real de script o aserción.
2. Cerrar GDExtension Android ARM64: SCons debug/release, ELF y artefactos; después preparar una prueba de carga en Godot Android, sin generar APK de distribución.
3. Avanzar en la geometría regional de corredores desde los datos canónicos, sin inventar coordenadas globales ni distancias.
4. Elevar la calidad visual con cambios visibles y capturas comparables; medir coste móvil antes de incorporar efectos caros.

## Restricciones

- `docs/Biblia del juego.txt` permanece intacta.
- Trabajar solo en `main`.
- Godot 4.8 sigue siendo el motor principal.
- No generar APK de distribución sin autorización expresa.
- No confundir implementado, probado, integrado y validado físicamente.


## Incidencia detectada y corregida

- El primer run R44, `53300543529`, falló en arranque: los contadores intentaban leer arrays locales de `_build_architecture()` desde `_ready()`, fuera de alcance. La importación pasó, pero runtime detectó tres errores de parseo; por ello el test de streaming quedó omitido.
- Corregido en `6c9c85a2fd09096cd03b6fb6bdfc6980d1d83510`: los totales ahora se guardan en variables miembro, asignadas al final de `_build_architecture()`, y se leen desde `get_visual_stats()`.
- La ejecución de validación posterior a esta corrección aún no aparece en la consulta de runs; R44 permanece pendiente de nueva CI. No declarar aprobado el nuevo test hasta que Godot lo ejecute correctamente.
