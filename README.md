# NIGHTLINE: Street Pursuit

Juego de carreras callejeras arcade nocturno. Esta entrega web/Android-WebView contiene el juego jugable completo (Canvas pseudo-3D): Gran Premio, Drift, escape con Heat 1-5 y duelo por tarjeta gris, rivales con rubber-banding, policia, nitro, derrape, tuning de color/neon/aleron y mejoras de rendimiento.

## Web
- `index.html` (raiz) — jugable en cualquier navegador / GitHub Pages.

## Android
- Proyecto Gradle en `app/` (Kotlin + Compose, WebView a pantalla completa, paisaje).
- El juego va empaquetado en `app/src/main/assets/index.html` (misma copia que la web).
- Compilacion SOLO en GitHub Actions (`.github/workflows/build-apk.yml`): JDK 17, SDK del runner, wrapper Gradle 8.9 descargado en el workflow. Artefacto: `Nightline-debug-apk`.
- Para recargar el juego en la APK: copiar el nuevo `index.html` a `app/src/main/assets/index.html` y volver a lanzar el workflow.

## Perfiles de rendimiento
ULTRA / ALTO / MEDIO / BAJO con autodeteccion + override manual en el menu: distancia de dibujado, rivales IA, trafico, particulas, niebla y escala interna. Escalado dinamico si cae el FPS. Overlay debug (FPS, perfil, particulas, Heat).

## Pendiente (declarado)
No es el proyecto Unity 3D del prompt maestro: sin modelos 3D con paragolpes/faldones/vinilos por capas, sin ASTC/URP, sin persistencia entre instalaciones. La APK actual es debug sin firmar para pruebas.
