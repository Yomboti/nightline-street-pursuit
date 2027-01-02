# Revisión técnica Ronda 43 — identidad arquitectónica por ciudad

Fecha: 2 de enero de 2027  
Rama: main  
Motor: Godot 4.8 / Mobile-Vulkan objetivo

## Objetivo

Aumentar la lectura visual de las seis identidades urbanas sin introducir coordenadas globales ni cambiar la topología regional aprobada.

## Implementación

- `game/scripts/world/city_sector.gd`: se añadieron detalles de fachada instanciados mediante MultiMesh.
- Bandas horizontales de fachada para articular plantas y romper la lectura de cajas lisas.
- Balcones y barandillas para Costa Azul y Ciudad Antigua.
- Tuberías verticales de fachada para Distrito Industrial.
- Se conservan las paletas, perfiles, semillas deterministas y distribución base ya existentes.
- No se añadieron luces dinámicas adicionales; se evita elevar innecesariamente el coste de render en móvil.
- No se cambiaron la geometría vial, las posiciones regionales ni el área objetivo.

## Pruebas añadidas

`game/tests/world_stream_smoke.gd` crea sectores deterministas para LOC-COS, LOC-ANT, LOC-IND y LOC-MET y exige que cada uno produzca el MultiMesh de detalle correspondiente con al menos una instancia.

## Commits

- 14a9918a30ee8db9151fd56d36c9118c25ab4365 — detalles de fachada.
- c9e9b67df1ba397dac09a6cd2802f5e8931c2bfb — test de perfiles de fachada.
- 83cf98f41e48bcfac316b2306e79ebb8eda7d0b6 — aserciones de test más robustas usando Dictionary.get.

## CI

- Godot validation run 53300134943: queued al último chequeo.
- Visual capture run 53300134883: in_progress.
- GDExtension run 53300134896: queued; job Android y Linux aún no ejecutados.
- Run anterior 53299753909: core C++ portable compiló; job Android alcanzó build GDExtension después de compilar core ARM64, pero seguía in_progress al último chequeo. No se declara todavía éxito.
- No afirmar mejora visual hasta inspeccionar captura R43 y comparar con R41.

## Límites y próximos pasos

- La prueba verifica presencia de detalles por perfil, no una evaluación artística completa ni rendimiento Android.
- Inspeccionar captura R43; medir draw calls, memoria y FPS en dispositivo cuando exista exportación autorizada.
- Continuar con validación real de GDExtension Android ARM64 y luego carga/runtime en Godot Android.
- Biblia intacta; no APK de distribución; no prueba física todavía.


## Corrección CI del smoke test R43

- Run 53300134943 ejecutó correctamente importación, inicio de escena y el script `world_stream_smoke.gd`. El log confirma que el mensaje nuevo de cobertura de fachadas se imprimió y que las aserciones de perfiles pasaron.
- El job terminó FAILURE solo porque `godot-validation.yml` todavía buscaba el mensaje anterior de R41. No fue fallo de GDScript ni de los nuevos MultiMesh.
- Actualizada la aserción en commit 0407ad69bd374455adf7f2ce49c2af1417f69ec1. El siguiente run debe confirmar la corrección.


## Validación Godot R43 — resultado confirmado

- Run 53300209360 (run_number 111): SUCCESS. Job validate-project 165064142601 completó importación, arranque de escena, comprobaciones de errores y `world_stream_smoke.gd`.
- La aserción actualizada del workflow reconoció el mensaje nuevo; por tanto queda cerrada la incidencia de grep obsoleto.
- El test de perfiles de fachada está aprobado en CI Linux. La captura visual 53300134883 seguía IN_PROGRESS al último chequeo; aún no se evalúa el cambio visual en imagen.
- GDExtension Android sigue pendiente: run 53299753909 estaba en SCons Android debug/release al último chequeo; no se ha confirmado ELF ni artefacto.
