# SYS-02 — Tráfico civil: primera implementación portable

**Canon:** Biblia del juego, SYS-02.  
**Estado:** núcleo de reglas inicial; no equivale a tráfico urbano completo ni a pooling integrado en UE5.

## Implementado

- Capacidad configurable validada dentro del rango canónico móvil de 12–22 vehículos simultáneos.
- Protección de aparición: 90 m en ciudad y 160 m en autopista, en el semiplano frontal del jugador.
- La Biblia no fija el ángulo del cono frontal. Esta versión protege conservadoramente todo el semiplano frontal; no aplica la distancia mínima detrás del jugador.
- Registro de vehículos activos y reutilización de slots de datos desactivados, evitando que el vector crezca indefinidamente con el recambio de tráfico. No sustituye todavía al pooling de actores UE5.
- Rechazo de coordenadas o vectores de dirección no finitos.
- Cambio de carril: el indicador se activa con la solicitud y el cambio solo se autoriza tras confirmación de señalización.
- Conflictos en cruces producen cues de claxon y luces de freno.
- La frenada brusca queda bloqueada si coinciden curva ciega y carrera activa.

## Pruebas

- Capacidad 12 y 22; rechazo de perfil fuera de 12–22.
- Umbrales 90 m / 160 m y semiplano frontal.
- Límite de activos, IDs duplicados y desactivación.
- Intermitente previo, señalización de cruce y regla de curva ciega.
- C++20, Debug y Release, warnings estrictos -Werror; CTest 1/1 en ambas configuraciones.

## Pendiente

- Pooling real de actores/instancias y reciclaje sin crecimiento de memoria.
- Seguimiento de carriles, semáforos, rutas, intersecciones y maniobras.
- Temporización de avisos, modelos de frenada y distancias de percepción.
- IA de pilotos espontáneos, integración con eventos de carrera y perfilado Android.
- Adaptador UE5; este núcleo no depende de Unreal.

No se han añadido velocidades, tiempos de señalización ni reglas de IA no especificadas por la Biblia.
