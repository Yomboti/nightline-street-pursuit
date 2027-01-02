# Revisión técnica Ronda 36 — corrección de GDExtension CI

Fecha: 1 de enero de 2027  
Repositorio: Yomboti/nightline-street-pursuit  
Rama: main  
Motor: Godot 4.8 / Mobile-Vulkan

## 1. Hallazgo

Se revisó el run GitHub Actions `53236317323`. Los pasos de compilación C ABI, compilación de la GDExtension Linux y comprobación de símbolos completaron correctamente. El fallo se produjo al cargar `res://tests/gdextension_smoke.gd`.

El log mostró que Godot no reconocía el tipo global `NightlineNativeBridge`. El workflow había retirado temporalmente `game/nightline.gdextension` para importar el proyecto sin la extensión, luego restauraba el descriptor, pero ejecutaba el smoke test sin volver a importar/registrar la extensión en el editor.

## 2. Corrección aplicada

Archivo: `.github/workflows/gdextension-validation.yml`

- Se conserva la importación inicial sin la extensión para comprobar que el proyecto base puede importarse.
- Se restaura el descriptor mediante la función existente.
- Se añade un paso independiente que ejecuta Godot 4.8 en modo editor con el descriptor ya presente.
- El paso nuevo rechaza errores de script/registro.
- El smoke test nativo de 64 instancias se ejecuta después de esa segunda importación.

Commit: `d7a4c06706283d45b3b8de74c331e8d92eab65b9`.

## 3. Estado de validación

- Godot validation R35, run `53236419950`: SUCCESS.
- GDExtension run anterior `53236317323`: FAILURE en runtime smoke test; compilación y enlace nativos completados.
- Nueva ejecución disparada por el commit correctivo: pendiente de resultado.
- No se declara la GDExtension aprobada hasta que el nuevo smoke test pase.
- No se ha probado el binario en Android ni en el Xiaomi Mi 10T Pro.

## 4. Límites de alcance

Esta ronda corrige la secuencia de validación nativa. No añade todavía geometría física a los ocho corredores regionales, no conecta las seis ciudades con una red 3D continua y no cambia la calidad visual del blockout. El objetivo regional de 120–180 km² sigue siendo un objetivo de diseño sujeto a validación, no un mapa construido.

## 5. Protección del proyecto

- No se modificó `docs/Biblia del juego.txt`.
- Se mantiene la rama única `main`.
- No se generó APK de distribución.
- No se inventaron coordenadas ni distancias entre ciudades.
