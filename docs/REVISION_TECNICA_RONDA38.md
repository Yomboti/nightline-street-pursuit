# Revisión técnica Ronda 38 — vía física por sector y siluetas vehiculares

Fecha: 1 de enero de 2027
Repo: Yomboti/nightline-street-pursuit
Rama: main
Godot: 4.8

## Cierre R37 verificado en Actions

- Godot validation run 53237674093: SUCCESS.
- Visual capture run 53237644821: SUCCESS (prototipo blockout; sin mejora visual demostrada en ciudades/vehículos).
- GDExtension run 53237644896: FAILURE en el paso "Register restored native extension with Godot". Compilaron la C ABI y la librería Linux; el smoke test de runtime no se ejecutó. No está validada.

## Trabajo R38

### Mapa — integración vial por sector
- `game/scripts/world/city_sector.gd` instancia `NightlinePhysicalCorridor` por sector como `PhysicalRoad_SECTOR-<ciudad>-<índice>`, con puntos locales `(0,0.02,0) -> (0,0.02,sector_length)`, color derivado del perfil de ciudad, línea central discontinua, arcenes y líneas de borde con el acento de la ciudad, guardarraíles desactivados en ciudad y colisión trimesh activa.
- Los visual stats del sector exponen `road_meshes`, `road_length_local`, `road_collision` y `road_corridor_id`.
- `game/scripts/world/city_streamer.gd` añade `get_sector_road_stats()` para auditar la vía en los sectores activos.
- Alcance: integración por sector urbano. No son los ocho corredores regionales continuos, no hay coordenadas ni distancias globales nuevas.

### Vehículos — siluetas CAR-01..CAR-04
- `game/scripts/content/vehicle_visual_factory.gd`: espejos L/R, manillas, inserciones oscuras de paso de rueda y fender flares por eje en los cuatro modelos; raíles de techo en CAR-01 y aleta de antena en CAR-02.
- Nuevo `wheel_radius` por modelo (CAR-01 0.33, CAR-02 0.36, CAR-03 0.35, CAR-04 0.37) aplicado a neumático, llanta y centro de rueda.
- Nombres ficticios y proporciones canónicas existentes se conservan; sin marcas ni logotipos reales.

### QA
- `game/tests/world_stream_smoke.gd` ahora exige >=24 detalles y Mirror_L/R por vehículo, y verifica nodos `RoadSurface`/`RoadCenter_Dashed`/colisión en un sector con vía integrada, sus stats y el agregado del streamer.
- Godot validation 53239430817 y 53239599153: SUCCESS. Visual capture 53239599241: SUCCESS con PNG inspeccionado (calzada visible tras el arreglo double-sided en 6828dae9). El primer intento 53239355941 fallo por inferencia de tipo en arch_z y se corrigio en dc2dc4f5.

## Límites

- La geometría vial regional continua entre las seis ciudades sigue pendiente.
- GDExtension sigue sin validar; la identidad 3D completa de las seis ciudades y los vehículos finales también.
- Sin validación física en Xiaomi Mi 10T Pro todavía; los tiempos Linux no son rendimiento Android.
- No se modificó `docs/Biblia del juego.txt`; no se generó APK de distribución.
