# Revisión técnica Ronda 45 — identidad urbana y calidad de perfiles

Fecha: 2 de enero de 2027  
Rama: main  
Motor: Godot 4.8 / Mobile-Vulkan objetivo

## Objetivos simultáneos

1. Aumentar la cobertura automatizada de los seis perfiles urbanos.
2. Medir consistencia de balcones y alturas de edificios.
3. Comprobar que cada ciudad conserva un landmark reconocible.
4. Revisar el estado visual real y mantener abierta la validación de GDExtension Android ARM64.

## Cambios de código

- `game/scripts/world/city_sector.gd`: nuevo contador `balcony_rail_instances`, además de los contadores R44.
- `game/tests/world_stream_smoke.gd`:
  - comprueba que las losas y barandillas de balcón tienen igual cantidad de instancias;
  - comprueba que la altura máxima generada queda dentro de los límites de `CityIdentity`;
  - verifica un nodo landmark por ciudad: `Neon_Pylon_Left`, `Harbor_Lighthouse`, `Process_Tank`, `Granite_Outcrop_A`, `Sand_Dune_A`, `Stone_Arch_Left`.
- Workflow Godot alineado con el nuevo mensaje final.

## Commits

- `63e41c271a71fbe1b370897a3645ba4745fa24dc` — contador de barandillas.
- `7653e95d0a801c9678d7362a146a742b51a1006b` — QA de barandillas y alturas.
- `7f20f2e17ebec2ff045405b13d050f8c93a6e1f8` — CI de QA ampliado.
- `8d4d000485355654cecfdbc41733a13572d2a2aa` — QA de landmarks de seis ciudades.
- `b1c0d75350791305d76df5482e42d47298b237a8` — aserción CI final alineada.

## Validación y evidencia

- R44 Godot validation `53300591126`: SUCCESS, incluidos import, arranque, ausencia de errores de scripts y prueba de streaming/fachadas de seis ciudades.
- Primer run R45 `53300742231`: el test imprimió el mensaje final ampliado, pero CI comprobó un mensaje anterior porque el workflow actualizado aún no había entrado en ese run. Es fallo de aserción desactualizada, no fallo de las nuevas comprobaciones. Workflow actualizado después; validar con run del commit `b1c0d753`.
- Visual capture `53300591130`, artefacto `18466871466`: descargado e inspeccionado. Muestra blockout low-poly con niebla, calle, edificios, luces, dos vehículos y HUD. No es arte final ni demuestra realismo suficiente.
- GDExtension Android ARM64: run `53300591173` estaba en SCons Android debug/release; run `53300742386` había comenzado y aún no se había confirmado resultado. No afirmar extensión Android terminada ni runtime en dispositivo.

## Límites

- Seis ciudades tienen perfiles visuales y nodos landmark comprobados en QA cuando el run R45 pase.
- Ocho corredores siguen siendo topología lógica. La geometría de carretera probada es local/sectorial, no ocho corredores regionales 3D completos.
- Sin validación física en Xiaomi Mi 10T Pro.
- No modificar `docs/Biblia del juego.txt`; no crear ramas; no generar APK de distribución.

## Siguientes frentes

1. Confirmar CI R45 tras `b1c0d753`; corregir cualquier error real.
2. Resolver GDExtension Android ARM64 y validar carga/runtime posteriormente.
3. Mejorar el lenguaje visual de edificios, skyline, materiales y entorno con capturas comparables.
4. Avanzar la geometría regional solo cuando pueda anclarse a datos espaciales aprobados, sin inventar coordenadas.


## Seguimiento CI

- Run `53300747893` (run 118) pasó el test ampliado de barandillas y alturas, pero ejecutó la versión anterior del workflow y por eso no verificó la nueva aserción de landmarks.
- El workflow quedó alineado en `b1c0d75350791305d76df5482e42d47298b237a8`. Run `53300823765` (run 120) está en cola para validar el estado final, incluyendo landmarks de las seis ciudades.
- Los runs GDExtension `53300591173` y `53300742386` siguen en SCons debug/release según la última lectura; sin resultados ELF ni artefactos todavía.
