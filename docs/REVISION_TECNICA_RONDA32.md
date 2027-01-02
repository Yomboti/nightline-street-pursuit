# Revisión técnica — Ronda 32

## Objetivo
Avanzar la lógica regional, la base física de las carreteras y el sistema climático, respetando el Volumen 6 y la decisión pendiente §21.

## Cambios
- `game/scripts/world/world_director.gd`: carga y valida el grafo regional; expone búsqueda de rutas BFS y coordina cambio de identidad urbana y perfil climático.
- `game/scripts/world/physical_corridor.gd`: constructor reutilizable de carreteras por puntos locales; crea malla segmentada y colisiones estáticas por tramo.
- `game/scripts/world/climate_controller.gd`: ciclo horario de 36 minutos, hora de misión bloqueable, lluvia, niebla, polvo, visibilidad y adherencia regional con transición suave.
- `game/scenes/main.tscn`: incorpora director y clima.
- `game/scripts/main.gd`: aplica el factor de grip del clima a giro y desplazamiento lateral.
- `game/tests/world_stream_smoke.gd`: añade pruebas de ruta regional, perfil de niebla/grip y creación de carretera/colisión.

## Perfiles climáticos
Metrópolis: lluvia intermitente; Costa Azul: bruma marina; Distrito Industrial: lluvia y niebla industrial; Sierra Norte: niebla/llovizna; Valle del Desierto: polvo; Ciudad Antigua: noche serena. Las transiciones son interpoladas y las misiones pueden fijar hora.

## Estado físico y límites
El generador produce segmentos orientados a partir de puntos locales, con superficie y colisión. No es todavía la red de carreteras final ni la física definitiva de neumáticos/suspensión. El director resuelve conectividad lógica, pero no transporta aún al jugador por un corredor completo ni crea automáticamente ocho rutas 3D. No se han asignado coordenadas globales, distancias ni escala mientras §21 esté pendiente.

## QA
La validación Godot 4.8 se dispara con el commit de esta ronda. No marcar aprobada hasta comprobar GitHub Actions. Requiere además perfilado Mobile y prueba en el Xiaomi físico antes de fijar presupuesto de partículas.

## Restricciones
Rama `main`; Godot 4.8 Mobile/Vulkan; Biblia maestra intacta; sin APK/release.
