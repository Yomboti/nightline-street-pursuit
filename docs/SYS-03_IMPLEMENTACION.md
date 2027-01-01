# SYS-03 — Sistema policial y Heat: primera implementación portable

**Canon:** Biblia del juego, SYS-03.  
**Estado:** reglas y transiciones iniciales; no equivale a IA policial completa ni integración con el mundo UE5.

## Perfiles canónicos

| Heat | Unidades | Táctica/unidad especial | Enfriamiento |
|---:|---:|---|---:|
| 1 | 2 | Seguimiento limpio | 20 s |
| 2 | 3 | Flanqueo/cámaras urbanas | 25 s |
| 3 | 4 | Bruma Shield y bloqueos | 35 s |
| 4 | 5 | Vanta Pursuit y cierres dinámicos | 45 s |
| 5 | 6 | Coordinación regional élite | 60 s |

## Implementado

- Tabla de unidades, enfriamiento y presencia de Bruma Shield / Vanta Pursuit.
- Fases Pursuit, Search y Cooldown según visión directa, activación reciente de cámara y tiempo desde pérdida visual.
- El progreso de enfriamiento se multiplica por 1,8 en escondites.
- Taller permitido durante enfriamiento o después de más de cinco segundos sin contacto visual.
- Rechazo de aparición a menos de 220 m visibles.
- Bloqueo válido solo si el hueco rompible está señalizado.
- Arresto tras menos de 12 km/h, rodeado por patrullas, durante 3,5 s continuos.
- Resolución de arresto: multa solicitada limitada a 250–1.500 CR, pago limitado al saldo disponible, saldo nunca negativo y Heat local reiniciado. El identificador del garaje seguro lo aporta el adaptador de mundo.

## Pruebas

- Cinco tablas Heat, umbrales de aparición y hueco señalizado.
- Transiciones de persecución/búsqueda, aceleración de escondite y acceso a taller.
- Acumulación continua de condición de arresto y pago sin saldo negativo.
- C++20, Debug y Release, warnings estrictos -Werror; CTest 1/1 en ambas configuraciones.

## Pendiente

- Selección y movimiento real de patrullas, cámaras y unidades especiales.
- Línea de visión espacial, último punto conocido, conos de búsqueda, rutas, flanqueos y bloqueos dinámicos.
- Avisos HUD, temporizador circular, multa/respawn conectado al sector y diálogo de CHAR-07.
- Activadores Heat y eventos EV-14, EV-25, EV-32, EV-37 y EV-38.
- Pruebas de gameplay e integración UE5/Android.

La cantidad exacta de segundos para declarar enfriamiento se toma de la tabla Heat; no se inventan radios de visión ni rutas.

## Endurecimiento defensivo — Ronda 13

- `maySpawnUnit` rechaza NaN e infinito; solo una distancia finita de al menos 220 m puede autorizar el spawn.
- `update` rechaza muestras no finitas de tiempo desde pérdida visual, delta de tiempo o velocidad y conserva la fase/progreso actual sin disparar arresto ni permitir taller en esa actualización.
- Se añadieron pruebas para entradas NaN e infinitas.
- Los cambios están pendientes de resultado de CI; no se afirma compilación local en esta ronda.
