# Revisión técnica Ronda 33 — Registro de decisiones §21

Fecha: 1 de enero de 2027
Rama: `main`
Motor: Godot 4.8 / Mobile-Vulkan
Tipo: continuidad de diseño y trazabilidad.

## Decisiones nuevas confirmadas

El responsable aprobó tres puntos de §21:
- Protagonista seleccionable al iniciar: hombre o mujer.
- Edad del protagonista: 30 años.
- Ubicación: territorio ficticio inspirado en lugares reales, con libertad creativa conservando realismo visual.

El registro íntegro y sus criterios están en `docs/DECISIONES_APROBADAS_SECCION_21.md`.

## Implicaciones de producción

- La selección de género debe implementarse como una elección inicial del jugador, sin cambiar los hechos ya establecidos de la historia.
- Los 30 años son el dato aprobado del protagonista; no extender esa edad a otros personajes.
- El territorio ficticio permite diseñar referencias geográficas y visuales realistas sin asignar el mundo a un país existente.
- Mantener las seis ciudades canónicas y su identidad regional.
- No inventar escala, kilómetros, coordenadas globales ni fronteras. Esos aspectos dependen del punto 4 aún pendiente.
- Continuar con referencias arquitectónicas, viales y paisajísticas plausibles, respetando la Biblia.
- No modificar `docs/Biblia del juego.txt`.

## Estado de §21

| Punto | Estado |
|---|---|
| 1. Protagonista | Aprobado: selección hombre/mujer |
| 2. Edad del protagonista | Aprobado: 30 años |
| 3. País/ubicación | Aprobado: territorio ficticio inspirado en lugares reales |
| 4. Escala del mundo | Pendiente |
| 5. Número final de vehículos | Pendiente |
| 6. Clasificación por edades | Pendiente |

## Límites técnicos vigentes

El grafo regional y los módulos de clima/corredores descritos en R31–R32 no equivalen todavía a ocho carreteras 3D terminadas ni a seis ciudades físicamente conectadas. No afirmar lo contrario sin implementación y QA. Mantener solo `main`, sin APK de distribución y sin modificar la Biblia.

## Próxima tarea de continuidad

Seguir con la integración real de rutas físicas, transiciones de mundo, clima y construcción visual regional. La escala mundial debe esperar la decisión del punto 4.


## Addendum — aprobación de la escala del mundo (1 de enero de 2027)

El usuario aprobó §21.4: **120–180 km²** como objetivo de diseño para el mundo regional grande de NIGHTLINE. Se trata de un rango de planificación sujeto a pruebas de streaming, densidad de contenido, tiempos de viaje y rendimiento en Godot 4.8/Android. No significa que el mapa esté construido ni establece distancias entre ciudades.

§21 queda ahora así:
- 1. Protagonista seleccionable hombre/mujer: aprobado.
- 2. Edad del protagonista 30 años: aprobado.
- 3. Territorio ficticio inspirado en lugares reales: aprobado.
- 4. Escala objetivo 120–180 km²: aprobado como objetivo de diseño condicionado a validación.
- 5. Número final de vehículos: pendiente.
- 6. Clasificación por edades: pendiente.

Se actualizaron `docs/DECISIONES_APROBADAS_SECCION_21.md`, `docs/CONTINUIDAD.md`, `docs/ESTADO_ACTUAL.md`, `docs/CHANGELOG.md` e `INICIO_NUEVO_CHAT.md`. La Biblia canónica permanece intacta.
