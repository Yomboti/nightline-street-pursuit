# Revisión técnica — Ronda 19

**Fecha:** 1 de enero de 2027  
**Motor:** Godot 4.8 — renderer Mobile/Vulkan  
**Rama:** `main`  
**Biblia:** SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`, sin modificaciones.

## Trabajo paralelo realizado

### 1. Vehículo y feedback visual
- Se añadieron inclinación visual de carrocería al girar y cabeceo sutil al acelerar/frenar.
- Se añadió rotación visual de ruedas proporcional a la velocidad provisional.
- No se cambiaron ni se declararon coeficientes canónicos SYS-01; el modelo sigue siendo un prototipo de manejo.

### 2. Tráfico ambiental
- Se añadieron cuatro vehículos de ambiente con siluetas, cabinas y luces traseras emisivas.
- Se mueven en sentido contrario por carriles alternos y se reciclan por delante del jugador.
- Se añadió contacto provisional con pérdida de velocidad y empuje lateral, con enfriamiento para evitar impactos repetidos por frame.
- Es una demostración visual y de contacto; no es IA SYS-02, no aplica reglas completas de carril ni representa tráfico realista.

### 3. Mundo por sectores
- Añadidos `game/scripts/world/city_sector.gd` y `city_streamer.gd`.
- La escena principal mantiene una ventana acotada de seis sectores (dos detrás, el actual y tres por delante), crea sectores al avanzar y libera los que quedan fuera de ventana.
- Los edificios se representan mediante `MultiMeshInstance3D`; los sectores incorporan calzada, aceras, ventanas emisivas, farolas y marcas viales.
- El smoke test headless comprueba seis sectores al inicio, desplazamiento de ventana, presencia de los cuatro vehículos ambientales y avance con acelerador. Es una prueba técnica de streaming, no la construcción de las seis ciudades completas ni contenido canónico.

### 4. Diagnóstico y telemetría
- Cada diez segundos, el prototipo registra velocidad, dirección, estado de drift y FPS mediante `NightlineLog`.
- Los datos se escriben localmente; no se envían por red.
- La telemetría es de diagnóstico, no una medición de rendimiento certificada ni una captura completa de errores nativos.

### 5. Perfiles gráficos Android
- Añadido `game/scripts/settings/nightline_graphics_profile.gd` como Autoload `NightlineGraphics`.
- Perfiles configurables: Ultra (1.00), Alto (0.92), Equilibrado (0.82) y Rendimiento (0.72). Ajustan escala 3D; no eliminan contenido, ciudades, tráfico ni distancia lógica.
- La selección se guarda en `user://nightline_graphics.cfg`.
- El smoke test cambia Alto → Equilibrado → Alto y comprueba el factor de escala.

### 6. CI reforzada
- El workflow ahora exige marcadores de inicio de escena e inicialización de entradas.
- Rechaza errores GDScript/runtime detectados en el log.
- CI Godot run `53207848018` (#14), commit `cec5c69`: SUCCESS; importación, arranque y aserciones de inicio/entrada pasaron.
- CI Godot run `53207849138` (#15), commit `616676b`: SUCCESS; smoke test de streaming pasó.
- CI Godot run `53207861968` (#16), commit `2a00a21`: SUCCESS; escena principal con streaming integrado pasó importación, arranque y smoke test.
- Run #7 (`53207742079`) detectó errores de inferencia de tipos en entradas; se corrigieron con tipos `bool`. Run #11 también detectó indentación incorrecta, corregida en commit `cec5c69`. Los fallos quedan registrados, no ocultos.
- CI run `53207988460` (#24), commit `77f1e5d`: SUCCESS; importación, arranque, streaming, acelerador y perfiles gráficos aprobados.
- CI run `53208075220` (#25) falló por una aserción CI desactualizada tras ampliar el texto de éxito del smoke test; se corrigió la aserción.
- CI run `53208079833` (#26), commit `c56ecbb`: SUCCESS; importación, arranque, streaming, cuatro vehículos ambientales, acelerador y perfiles gráficos aprobados.
- Los fallos anteriores de la prueba detectaron ownership incorrecto de tráfico y referencia estática al Autoload en el script de test; ambos se corrigieron. Los errores no se ocultaron.

## Límites
- No se ha probado en Android físico.
- No hay mediciones reales de GPU, memoria, temperatura, FPS sostenidos o consumo.
- Los coches ambientales no son SYS-02.
- El manejo no es SYS-01 final y no reemplaza las fuentes originales ausentes.
- No se integró aún el núcleo C++ mediante GDExtension.
- No se generó APK de distribución.
- Se mantiene el mundo de seis ciudades de la Biblia; el tramo actual es solo una escena técnica.

## Próximos trabajos
1. Medir coste de creación/liberación de sectores y añadir presupuestos de memoria y LOD antes de aumentar densidad.
2. Separar el tráfico ambiental de una futura implementación SYS-02 real con el núcleo C++.
3. Implementar la GDExtension siguiendo `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md`; aún no hay binding ni biblioteca Android.
4. Recuperar las fuentes SYS-01 originales y trazar el manejo antes de sustituir la física provisional.
5. Validar logger, controles, perfiles y renderer en Android físico con un APK de prueba autorizado.

## Integración nativa C++
- Añadido `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md`, que documenta la arquitectura GDExtension, la frontera C ABI experimental, los requisitos Android arm64, ABI/threading y criterios de aceptación.
- El plan es documental: no se afirma que exista ya una GDExtension ni una biblioteca `.so` Android.

## Archivos de streaming y perfiles
- `game/scripts/settings/nightline_graphics_profile.gd` — perfiles de escala 3D persistentes.
- `game/tests/world_stream_smoke.gd` — prueba headless de streaming, tráfico ambiental, movimiento y perfiles.
- `docs/PLAN_GDEXTENSION_GODOT_ANDROID.md` — plan de integración del núcleo C++.

## Archivos de streaming
- `game/scripts/world/city_sector.gd` — sector modular procedural.
- `game/scripts/world/city_streamer.gd` — ventana de streaming acotada.
- `game/tests/world_stream_smoke.gd` — prueba headless de carga/descarga y avance.

## Commits de código
- `8bbc6991b6b901a2d7c3dabe6eb1fd523a4021ed` — tráfico ambiental provisional y feedback visual del vehículo.
- `ff795f96a90df690edc2a3727054afeaa38cf7e6` — aserciones adicionales en CI Godot.
