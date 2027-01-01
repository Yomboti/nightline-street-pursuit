# NIGHTLINE: STREET PURSUIT — Revisión técnica Ronda 30
**Fecha:** 1 de enero de 2027  
**Motor:** Godot 4.8 · Mobile/Vulkan  
**Rama:** main

## Objetivo
Priorizar avances visibles y ejecutables del mundo y los coches, no ampliar únicamente documentación de diseño.

## Cambios de producción

### Identidad visual regional
city_sector.gd genera hitos diferenciados por ciudad: pórtico/señal luminosa, faro/contenedor, depósito/tuberías, rocas/guardarraíl, dunas/cubierta de sombra y arco/fuente de piedra. Son elementos de identidad visual regional en blockout; no representan hitos canónicos específicos ni completan los centros urbanos.

El inventario de sector incluye landmark_elements. city_streamer.gd agrega el total y añade set_city_profile(), que reconstruye los seis sectores activos con un perfil regional solicitado. El método rechaza identificadores no registrados y permite que el futuro director de mundo solicite cambios sin inventar una topología global.

### Modelos de vehículos
vehicle_visual_factory.gd añade parachoques, paneles de capó y zaga, techo separado, cristales laterales y superficies acristaladas frontal/trasera a CAR-01..CAR-04. Conserva las ruedas separadas (neumático/llanta/buje), sus wheelbase y los rasgos diferenciadores previos. La forma base sigue siendo low-poly/proxy y requiere modelado de carrocería más avanzado, interiores, materiales, LOD y animación antes de ser arte final.

## QA
- world_stream_smoke.gd comprueba la presencia de los detalles nuevos en los cuatro vehículos.
- Comprueba que cada una de las seis ciudades genera un conjunto de hitos con al menos tres piezas.
- Recorre las seis identidades mediante el streamer, verifica que la ventana conserva seis sectores y que no quedan sectores con el perfil anterior; comprueba rechazo de ciudad desconocida y restauración de Metrópolis.
- Añade aserción para el inventario agregado de hitos regionales.
- Godot validation #64, run 53219319780, commit 6aa273a1ba326b33227b9bc8c48be166969ee818: SUCCESS. Importación, arranque y smoke test completados.
- Godot validation #61, run 53219237320, falló por CityIdentity no precargado en city_streamer.gd. Se corrigió en commit 6aa273a1ba326b33227b9bc8c48be166969ee818; el run #64 confirmó el arreglo.
- Godot validation #65, run 53219356750, pendiente al redactar el informe: incorpora las aserciones finales del inventario agregado.
- Capturas visuales #27/#28 y GDExtension pendientes; no se afirma aprobación hasta revisar sus resultados y, para la captura, inspeccionar el PNG.

## Commits de código relevantes
- 6fb32bc445feb1b41d8e968c70081e4eabab1736 — carrocería y cristales CAR-01..04.
- b90ef0ca1a189bde67ac558691bae546bfd08305 — hitos regionales por ciudad.
- a309ebca201b135c4d6c9e8eb21ba48a48ca1f3e — cambio runtime de perfil de ciudad.
- 64f9ec31a296edb3d55c39d0e2e7efc32a916d39 — QA de transiciones de las seis ciudades.
- 6aa273a1ba326b33227b9bc8c48be166969ee818 — preload corregido; validación #64 SUCCESS.
- 318aaaf90f2f87c5e043edd80d6d27f3953e717d — inventario agregado de hitos.
- 1b26253e67ce1b8f2f392b21c4c27ef052568f2a — aserciones finales de QA.

## Límites / siguiente fase
1. Construir un atlas de mundo que respete §21; no inventar conexiones ni distancias.
2. Pasar de hitos por sector a barrios y manzanas con siluetas/volúmenes realmente diferenciados por ciudad.
3. Mejorar mallas de carrocería para dejar atrás las cajas base; incorporar cristales con geometría inclinada y detalles de puertas, pasos de rueda e interiores según fichas canónicas.
4. Revisar el Entregable D completo antes de crear CAR-05..CAR-09.
5. Inspeccionar capturas reales y perfilar en Android físico antes de hacer afirmaciones de calidad o rendimiento.

## Integridad y reglas
- docs/Biblia del juego.txt no se modificó; SHA/blob confirmado: 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368.
- Se mantuvo main; no se creó rama.
- No se generó APK de distribución ni se cambió la firma.
- Las marcas/nombres reales de vehículos no se muestran dentro del juego; usar únicamente identidades ficticias.
