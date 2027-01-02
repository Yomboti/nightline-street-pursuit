# Revisión técnica Ronda 46 — relieve y carretera adaptada

Fecha: 2 de enero de 2027  
Rama: main  
Motor: Godot 4.8 / Mobile-Vulkan objetivo

## Objetivo
Avanzar simultáneamente la base física del mapa, el relieve de las seis ciudades y la carretera sectorial, manteniendo separadas las decisiones espaciales canónicas de los parámetros provisionales de generación.

## Cambios
- Nuevo `game/scripts/world/terrain_sector.gd`: genera una malla de terreno por sector con perfil de relieve dependiente de la identidad urbana, muestras longitudinales basadas en el índice de sector y colisión trimesh. Se reforzaron crestas de Sierra Norte, dunas del Valle y caída costera de Costa Azul.
- `game/scripts/world/city_sector.gd`: crea terreno antes de carretera; la carretera ribbon usa nueve muestras de altura; aceras/cordones y bases de edificios se ajustan a la cota local.
- `game/tests/world_stream_smoke.gd`: comprueba presencia de terreno, colisión y relieve no plano en los seis perfiles, con umbral mayor para Sierra Norte.
- `game/scripts/world/regional_corridor.gd`: constructor reutilizable de geometría regional curva, con puntos espaciales explícitos, guardarraíles, marcas, peralte y colisión.
- QA construye una curva sintética para verificar el constructor regional; no asigna ni inventa el trazado de los ocho corredores canónicos.
- `game/data/world/corridor_design_targets.json` fija rangos provisionales de longitud derivados de los tiempos orientativos y velocidad arcade propuestos en el Volumen 6 de la Biblia; QA comprueba las ocho conexiones contra el grafo. Los rangos no son mediciones finales.
- Normales del terreno calculadas desde su gradiente y normales de la carretera adaptadas a la pendiente; mobiliario, árboles, farolas y landmarks apoyados en la cota local.
- `.github/workflows/godot-validation.yml`: aserción de salida alineada con el nuevo QA.

## Límites de alcance
- La capa de relieve es procedural y sectorial, todavía no es el terreno regional definitivo ni un mapa completo de 120–180 km².
- El generador adapta la carretera urbana sectorial a la elevación; no se han creado aún los ocho corredores interurbanos completos.
- No hay emplazamientos, coordenadas ni distancias globales aprobadas para los corredores. No se han inventado.
- No se ha probado todavía el resultado en Android físico ni se afirma rendimiento de dispositivo.

## Estado de CI
- R45 Godot validation `53300823765`: SUCCESS.
- Una ejecución intermedia R46 (`53301263515`) detectó duplicación de claves y tipado inferido en `city_sector.gd`; se corrigieron ambos problemas. La validación más reciente disponible (`53301736968`) estaba en cola al actualizar esta revisión.
- R46: pendiente de ejecutar/confirmar la nueva validación tras el commit del workflow.
- GDExtension run `53300742386`: en curso al último chequeo, SCons Android ARM64 y build Linux; sin resultado final.

## Siguientes pasos
1. Confirmar CI R46 y corregir errores reales.
2. Inspeccionar una captura de terreno con comparación visual antes/después.
3. Confirmar el nuevo QA de continuidad de elevación en juntas de sectores adyacentes.
4. Definir y construir trazados 3D de los ocho corredores solo con anclajes espaciales aprobados; el constructor reutilizable ya está preparado.
5. Mantener Biblia intacta, main-only y sin APK de distribución.


## Refuerzo posterior de validación regional
- `regional_corridor.gd` ahora rechaza puntos de control no finitos y puntos consecutivos duplicados o separados por menos de 1 cm antes de construir la malla o colisión.
- `world_stream_smoke.gd` incorpora un caso negativo con puntos consecutivos duplicados; el constructor debe rechazarlo y el caso válido curvo debe seguir construyendo carretera y colisión.
- Commits de código: `406e62897aa796c2169852e36a055e4a90fdb386` y `8e7eefc0d523e9e5275f094e995f045d9f588326`.
- Esta modificación vuelve a disparar CI; no se declara aprobada hasta recibir resultados.
- Estado de runs R46 previamente consultados: Godot `53301781218`, GDExtension `53301781200` (Linux y Android ARM64) y captura `53301781244` seguían queued. Los runs posteriores al refuerzo deben comprobarse por separado.
