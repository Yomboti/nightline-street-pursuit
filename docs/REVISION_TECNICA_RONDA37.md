# Revisión técnica Ronda 37 — seguridad vial procedural

Fecha: 1 de enero de 2027  
Repo: Yomboti/nightline-street-pursuit  
Rama: main  
Godot: 4.8

## Trabajo

`game/scripts/world/physical_corridor.gd` ahora añade:
- Línea central discontinua, con longitud de trazo y separación configurables.
- Guardarraíles a ambos lados de la carretera, con altura configurable.
- Postes espaciados generados mediante MultiMesh y separación configurable.
- Interruptores para desactivar línea central, guardarraíles y colisión cuando el perfil de vía no los requiera.
- Conserva calzada ribbon, arcenes, líneas laterales y colisión trimesh.

`game/tests/world_stream_smoke.gd` comprueba geometría curva, nodos de línea central, guardarraíles y postes, así como la desactivación de componentes opcionales.

## QA

El run `53237644863` ejecutó el test y alcanzó el mensaje de éxito nuevo. El job terminó FAILURE porque el workflow aún buscaba el mensaje antiguo. Se actualizó `.github/workflows/godot-validation.yml` en commit `5d544b1f6867a93eea8c7bda2ea129705ca9fc54`. La nueva ejecución `53237674093` está pendiente.

Visual capture `53237644821` y GDExtension `53237644896` también seguían pendientes al cierre. No se declara ninguna de ellas aprobada.

## Límites

El generador sigue probado en corredores locales de QA; no se ha conectado a la escena principal ni a la geometría de los ocho corredores regionales. No se declara mejora visual antes de revisar una captura nueva. No se modificó la Biblia, no se fijaron coordenadas/distancias globales y no se generó APK.
