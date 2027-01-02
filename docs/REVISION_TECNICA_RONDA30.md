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
- Godot validation #65, run 53219356750: SUCCESS; incorpora las aserciones finales del inventario agregado y el ciclo de transición de las seis ciudades.
- Captura visual #28, run 53219356867: SUCCESS; artefacto 18432564141 descargado e inspeccionado. Confirma la escena real, pero aún muestra coches y arquitectura low-poly/proxy, no arte final. Captura #30 del ajuste de ubicación de hitos pendiente. GDExtension Linux pendiente.

## Commits de código relevantes
- 6fb32bc445feb1b41d8e968c70081e4eabab1736 — carrocería y cristales CAR-01..04.
- b90ef0ca1a189bde67ac558691bae546bfd08305 — hitos regionales por ciudad.
- a309ebca201b135c4d6c9e8eb21ba48a48ca1f3e — cambio runtime de perfil de ciudad.
- 64f9ec31a296edb3d55c39d0e2e7efc32a916d39 — QA de transiciones de las seis ciudades.
- 6aa273a1ba326b33227b9bc8c48be166969ee818 — preload corregido; validación #64 SUCCESS.
- 318aaaf90f2f87c5e043edd80d6d27f3953e717d — inventario agregado de hitos.
- 1b26253e67ce1b8f2f392b21c4c27ef052568f2a — aserciones finales de QA.
- ff2fcbb5b12d36f37d856c431fb4ea2fe7c2d587 — ubicación de hitos en antepatios visibles y alternancia de lado.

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


### Cierre de QA adicional — Ronda 30
- Godot validation #65, run 53219356750, terminó SUCCESS. El smoke test comprobó el inventario agregado de hitos y el ciclo de transición por las seis ciudades.
- Se ajustó la posición de los hitos regionales al antepatio peatonal junto a la calzada y se alterna el lado por índice de sector para mejorar su visibilidad desde la cámara y evitar repetirlos siempre en el mismo lado. Commit: ff2fcbb5b12d36f37d856c431fb4ea2fe7c2d587.
- Godot validation #67, run 53219583939, terminó SUCCESS sobre ese cambio: importación, arranque, rechazo de errores de script y smoke test de mundo/vehículos.
- Captura visual #28, run 53219356867, terminó SUCCESS y produjo artefacto 18432564141 (PNG/OGV/log). PNG inspeccionado: evidencia real del prototipo, pero sigue mostrando arquitectura y coches low-poly/proxy; no es arte final ni prueba de calidad Android. La nueva captura #30 del cambio de ubicación de hitos estaba en curso al actualizar este documento.
- GDExtension Linux continúa como validación separada; no bloquea el avance de mundo/vehículos y no se afirma integración Android.


### Ampliación de carrocería y verificación final — Ronda 30
- Se sustituyó la malla rectangular de la base de CAR-01..CAR-04 por una carcasa procedural de ocho vértices y caras trianguladas, con anchura superior y extremos afinados; conserva materiales y piezas específicas. Commit 1ad37dd3f92b91ff1dd2a7e94478dce175eaad51.
- QA ahora exige que cada vehículo use una ArrayMesh generada (una superficie), además de cristales, detalles y sus 12 piezas de rueda. Commit ed8aca39841819d1e9853b5b0541e66bd10aac24.
- Godot validation #69, run 53219725791: SUCCESS. Importación, arranque, revisión de errores y smoke test completo de mundo/vehículos aprobados.
- Captura #30 (run 53219583978, artefacto 18432129277) SUCCESS e inspeccionada: el pórtico/señal regional de Metrópolis ya se distingue junto a la calzada; la escena continúa siendo un blockout low-poly y el coche todavía muestra el estado anterior a la nueva carcasa.
- Captura #32 (run 53219725825), que incluye la nueva carcasa de vehículo, estaba en proceso al actualizar el registro; no declarar su resultado hasta inspeccionar el PNG.


### Captura posterior a la nueva carcasa — Ronda 30
- Visual Capture #32, run 53219725825, terminó SUCCESS sobre commit ed8aca39841819d1e9853b5b0541e66bd10aac24. Artefacto 18433765870 descargado e inspeccionado; PNG 1920×1080.
- La captura muestra la nueva carcasa de carrocería CAR-01 y los detalles traseros, además del pórtico luminoso regional de Metrópolis. Sigue siendo un blockout low-poly; el tráfico ambiental aún utiliza coches genéricos y la ciudad mantiene edificios de masa simple. No presentar como arte final.
- Copia de revisión visual de esta captura: NIGHTLINE_R30_captura.png. El artefacto completo de CI conserva PNG, vídeo OGV y capture.log.
