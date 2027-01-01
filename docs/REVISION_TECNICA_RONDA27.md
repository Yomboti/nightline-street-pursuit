# Revisión técnica — Ronda 27

**Fecha:** 1 de enero de 2027  
**Rama:** `main`  
**Motor:** Godot 4.8 / Mobile-Vulkan

## Diagnóstico
La captura anterior muestra un prototipo técnico de calidad visual insuficiente. El streaming no equivale a mundo abierto terminado ni a calidad de producción. Se eleva la prioridad de arte y construcción del mundo.

## Trabajo de esta ronda
- Masas arquitectónicas con alturas, anchos, profundidades y colores variados.
- Ventanas generadas desde la posición y dimensiones de cada edificio.
- Pilastras, rótulos emisivos, equipos de azotea, aceras, bordillos, señalización vial, bolardos, bancos, papeleras, farolas y árboles.
- Agrupación de elementos repetidos con MultiMesh.
- Estadísticas por sector y aserciones automatizadas de inventario visual mínimo.

## Límites
- Es una primera capa de bloque urbano; no son seis ciudades completas ni un atlas de mundo.
- Faltan topología, perfiles visuales por ciudad, distritos, carreteras regionales, intersecciones, puentes, túneles, hitos, interiores, peatones, tráfico SYS-02 integrado, decals y assets artísticos de producción.
- No afirmar calidad AAA ni rendimiento Android sin captura comparativa y prueba física.

## QA
- Godot 4.8: importación, arranque y smoke test de streaming/determinismo.
- Verificar inventario visual y repetibilidad por semilla/índice.
- Captura visual posterior pendiente de inspección.
- Biblia intacta; SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`.
- Sin APK de distribución.


## Ampliación paralela — vehículo, iluminación y diagnóstico del mundo

- `game/scenes/main.tscn`: reforzada la respuesta nocturna con glow moderado, tonemapping ACES, contraste/saturación ajustados y niebla menos densa; añadidas piezas emisivas físicas para faros delanteros y pilotos traseros; ajustado el underglow y el rango de cámara.
- `game/scripts/main.gd`: añadidos centros metálicos a las ruedas del jugador y ruedas/faros delanteros a los cuatro vehículos de tráfico ambiental. Siguen siendo vehículos placeholder, no modelos finales ni IA SYS-02.
- `game/scripts/world/city_streamer.gd`: nuevo agregado `get_world_visual_stats()` para contar el contenido de todos los sectores activos.
- `game/scripts/settings/nightline_graphics_profile.gd`: añadidos getters de perfiles disponibles y escala activa para UI/diagnóstico.
- `game/tests/world_stream_smoke.gd`: comprueba luces del jugador, detalle mínimo de vehículos ambientales y un inventario agregado de 108 edificios, 48 farolas y 48 árboles para seis sectores activos.
- La calidad visual final sigue pendiente de captura real y evaluación; los cambios de materiales/emisión no sustituyen modelos artísticos de producción ni pruebas físicas.


## Segunda ampliación paralela — luces de freno y telemetría agregada

- `main.gd`: los pilotos traseros del vehículo del jugador aumentan su emisión al frenar, usar freno de mano o circular marcha atrás.
- `city_streamer.gd`: cada actualización de ventana registra inventario visual agregado (sectores, edificios, ventanas, árboles, farolas y mobiliario).
- `world_stream_smoke.gd`: verifica descubrimiento de perfiles gráficos y escala activa, además de su cambio/restauración.
- La ejecución CI correspondiente a estos últimos cambios está pendiente.
