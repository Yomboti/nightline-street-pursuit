# Revisión técnica Ronda 35 — geometría vial y diversidad regional

Fecha: 2 de enero de 2027
Rama: main
Motor: Godot 4.8 / Mobile-Vulkan
Alcance: generador de carreteras curvas, colisión, determinismo regional y CI.

## 1. Generador físico de corredores

Archivo: game/scripts/world/physical_corridor.gd

- Admite PackedVector3Array de puntos locales y Curve3D.
- Curve3D se hornea a muestras; el generador produce una superficie ribbon continua en lugar de una caja independiente por tramo.
- Añade arcenes, líneas laterales y material separado para cada superficie.
- Crea StaticBody3D con CollisionShape3D basado en trimesh de la superficie de rodadura.
- Expone get_build_stats(): ID, cantidad de segmentos, longitud local, mallas, colisión y anchura.
- UV longitudinal acumulado por distancia local.

## 2. Variación procedural de las ciudades

Archivo: game/scripts/world/city_sector.gd

- La semilla de arquitectura combina world_seed, sector_index e identidad city_id.
- Sectores de la misma ciudad/índice generan la misma distribución.
- Ciudades distintas reciben semillas diferentes sin alterar las referencias visuales/canónicas.
- No se inventan coordenadas ni se asignan ubicaciones globales.

## 3. Pruebas

Archivo: game/tests/world_stream_smoke.gd

- Verifica una carretera a partir de puntos.
- Verifica Curve3D y su longitud local.
- Verifica al menos cuatro mallas y colisión trimesh válida.
- Verifica semillas iguales para sectores equivalentes y distintas entre Metrópolis/Costa Azul.
- Mantiene pruebas del grafo, rutas, streaming, clima y grip.

## 4. CI y evidencia

- Primer run 53236317337 falló por una aserción antigua que esperaba el texto anterior; el log confirma que la prueba de carretera recta y curva sí terminó correctamente.
- Actualizado .github/workflows/godot-validation.yml:
  - comprueba el nuevo mensaje de test;
  - mueve temporalmente game/nightline.gdextension durante import/runtime/smoke test y lo restaura con trap;
  - la compilación/carga nativa queda en gdextension-validation.yml.
- Godot validation run 53236419950: SUCCESS, commit eddf622365e613dedbf3d8f4930b56448c0bbde2.
- Visual capture run 53236317347: SUCCESS, commit 0fb75d463dd7e5c3b38fce68665b6ae75809a1ad; capture.log sin errores de scripts.
- La imagen de captura aún es el prototipo blockout. El nuevo generador de corredores no está instanciado en main.tscn, por lo que no hay una mejora visual de carretera visible todavía.
- Captura Linux llvmpipe: 187.52 ms/frame GPU; no extrapolar a Android.
- GDExtension run 53236317323: pendiente al redactar este documento. C ABI completado; compilación Linux GDExtension seguía activa.

## 5. Estado real y límites

- No se han creado los ocho corredores 3D completos ni el mapa transitable de 120–180 km².
- No hay todavía integración del grafo topológico con geometría física por corredor.
- No se validó rendimiento en el Xiaomi Mi 10T Pro.
- No se modificó docs/Biblia del juego.txt; SHA conocido 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368.
- No se generó APK de distribución.

## 6. Próximos pasos

1. Diseñar perfiles locales por corredor, revisar curvas, pendientes y ancho de calzada.
2. Añadir líneas centrales discontinuas, peraltes y guardarraíles configurables.
3. Integrar la selección de corredor del WorldDirector con la carga de escenas/curvas de carretera.
4. Desarrollar topografía y fachadas específicas por ciudad, con capturas comparativas.
5. Cerrar GDExtension CI y después medir en Android físico.
