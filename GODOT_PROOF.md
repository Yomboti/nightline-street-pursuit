# NIGHTLINE · Prueba Godot en la nube (rama `godot-proof`)

Prueba de viabilidad **aislada**: no modifica el proyecto principal de Unity 6.7 LTS ni el núcleo C++ (`core/`), que siguen en `main`.

## Qué demuestra

- Una calle nocturna 3D (asfalto, edificios con ventanas de neón emisivas, farolas con luces reales) y un coche con neón de bajos, generada por código al arrancar.
- Cámara chase con retardo y FOV según velocidad.
- Exportación a **APK Android gratis en GitHub Actions**, sin PC: Godot headless + Android SDK en el runner.

## Archivos

| Archivo | Función |
|---|---|
| `game/project.godot` | Proyecto Godot 4.x, renderer GL Compatibility, escena principal |
| `game/scenes/main.tscn` | Escena: entorno nocturno con niebla, luz direccional, carretera, coche, cámara, HUD |
| `game/scripts/main.gd` | Genera la calle (edificios, ventanas, farolas), avance en bucle y cámara |
| `game/export_presets.cfg` | Preset Android (arm64) y Linux |
| `.github/workflows/godot-android.yml` | Instala Godot 4.3 + plantillas, SDK Android 34, exporta el APK y lo sube como artefacto `nightline-godot-proof` |

## Cómo obtener el APK

Pestaña **Actions** → run «NIGHTLINE Godot Proof (Android)» → artefacto `nightline-godot-proof` → `nightline.apk`.

## Límites declarados

- Es una **prueba de viabilidad**, no el juego completo ni un reemplazo del motor aprobado (Unity 6.7 LTS + URP).
- La escena se construye por código/texto (`.tscn`); no hay edición visual en el repo.
- Sin Heat, rivales, guardado ni tuning todavía: eso se porta desde `core/` si se aprueba el cambio de motor.
- Firma **debug** para pruebas en el Xiaomi; release firmada propia queda para cuando se apruebe.
