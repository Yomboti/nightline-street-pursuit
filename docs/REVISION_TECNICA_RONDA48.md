# Revisión técnica Ronda 48 — relieve regional, biomas y estructuras

Fecha: 2 de enero de 2027  
Rama: `main`  
Motor objetivo: Godot 4.8 / Mobile-Vulkan

## 1. Perfiles de relieve y transición de bioma

- `game/scripts/world/terrain_sector.gd` delega la altura en `_height_for_profile(profile_city_id, x, local_z)`, reutilizando la misma función para seis perfiles de ciudad.
- `get_transition_height_at()` interpola la altura entre perfil de origen y destino mediante smoothstep. `get_transition_blend()` soporta ambas direcciones.
- Si `transition_enabled` está activo, la malla de terreno y sus normales se calculan con la altura interpolada. Los colores de vértice mezclan los colores de bioma en la misma ventana. La colisión trimesh se genera desde esa malla.
- Las ventanas fraccionales de los corredores son guías de diseño; todavía no están convertidas a coordenadas mundiales ni conectadas a trazados físicos.

## 2. Estructuras de carretera

- Nuevo `game/scripts/world/corridor_structure.gd`.
- Puente: tablero, parapetos y apoyos repetidos por intervalo.
- Túnel: paredes laterales, cubierta y portales orientados según la tangente de entrada/salida.
- `regional_corridor.gd` puede integrar una estructura principal y exige que su geometría esté lista, además de la carretera y colisión. El constructor elimina la estructura anterior al reconstruir.
- La colisión de conducción sigue perteneciendo a la superficie de carretera. Las paredes/cubierta de túnel y los elementos estructurales aún necesitan QA de colisión y clearance con vehículos antes de producción.

## 3. Requisitos de los ocho corredores

`game/data/world/corridor_design_targets.json` versión 2 define bioma de origen/destino, transición smoothstep, fracciones provisionales y estructura principal para RTE-01..RTE-08. RTE-04 registra un segundo túnel de roca como requisito pendiente de subtrazado. No se afirma que la geometría de esos corredores esté construida.

## 4. QA añadido

- Endpoint y punto medio de mezcla de relieve.
- Constructor de carretera regional con puente y apoyos.
- Constructor de carretera regional con túnel, paredes, cubierta y portales.
- Metadatos de transición y estructura de los ocho corredores, además de fórmula de longitudes provisionales.
- CI pendiente de resultado para los commits finales de R48. No declarar aprobado hasta inspeccionar los logs.

## 5. Límites

- Sin coordenadas globales nuevas ni mapa físico completo.
- Las estructuras genéricas no son diseños de ingeniería finales; necesitan clearance, colisiones, drenaje, materiales, LOD y prueba física.
- RTE-04 requiere un segundo subtrazado para el túnel de roca.
- Sin validación Android runtime, sin APK de distribución y sin cambios en `docs/Biblia del juego.txt`.

## Próximos pasos

1. Revisar CI y corregir errores GDScript/mesh.
2. Añadir subtramos espaciales explícitos a cada corredor cuando la disposición global esté aprobada.
3. Dividir los corredores que tengan más de una estructura (RTE-04) y comprobar las transiciones de terreno en ambos extremos.
4. Añadir colisión y gálibo de túneles, y pruebas de clearance para vehículos.
5. Validar pendientes, peraltes, drenaje y límites de pendiente en carreteras de montaña.
6. Inspeccionar capturas y probar rendimiento en Android físico cuando haya build de prueba autorizada.

- Ajuste final R48: la función de altura usa exactamente la misma dirección de mezcla que la interpolación de color; se retiró una variable de perfil que quedó sin uso. Commit: `23c99d219ccbc0beaa41287b65c82db38c4abc2e`.
- Últimos runs visibles de R48: Godot `53302561593`, GDExtension `53302561610`, captura `53302561700`; los tres seguían `queued` en la última consulta. No hay validación CI final disponible todavía.
