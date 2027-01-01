# SYS-08 — Matriz de trazabilidad HUD móvil y controles

**Fuente:** Biblia del juego, Vol. 9, SYS-08, y secciones 14/21.  
**Estado:** matriz de requisitos para implementación Unity; no es UI implementada.  
**Motor previsto:** Unity 6.7 LTS + URP.

## 1. Principios de pantalla

- HUD despejado y legible en relación 16:9 y 20:9.
- El área central libre para conducción debe mantenerse entre 72–78 % según la especificación canónica.
- Elementos de HUD no deben ocultar la trazada, obstáculos, tráfico ni avisos de persecución.
- Contraste recomendado mínimo 4.5:1 sobre fondos oscuros translúcidos y zonas táctiles mínimas de 48 × 48 dp (SYS-09).
- La información crítica no depende solo del color: usar forma, texto y número cuando corresponda (SYS-10).

## 2. Distribución de HUD durante conducción

| Zona | Elemento | Requisito verificable |
|---|---|---|
| Superior izquierda | Minimapa circular/redondeado | GPS de ruta, talleres, conos policiales Heat e icono de objetivo |
| Superior derecha | Heat | Mostrar niveles 1–5 cuando esté activo |
| Superior derecha | Posición | Mostrar posición, por ejemplo 1/4, cuando el modo la utilice |
| Superior derecha | Reloj/contador | Mostrar el contador de CP cuando corresponda |
| Superior derecha | Pausa | Acceso táctil visible y sin interferir con conducción |
| Inferior centro/derecha | Velocímetro | Lectura numérica km/h o mph |
| Inferior centro/derecha | Marcha | Marcha actual 1–8 o R |
| Inferior centro/derecha | Nitro | Tres cargas segmentadas e independientes |
| Inferior centro/derecha | Integridad | Barra sutil solo cuando aplique en persecuciones/escoltas |
| Superior centro | Radio | Tarjeta breve y contextual que no tape la trazada |
| Contextual | Aviso térmico | Solo en LOC-VAL, de acuerdo con SYS-01 |

No mostrar elementos contextuales sin condición activa. No inventar indicadores permanentes adicionales.

## 3. Modos de dirección táctil

La Biblia exige tres modos seleccionables:

1. Flechas izquierda/derecha.
2. Volante flotante.
3. Inclinación mediante giroscopio, opcional, con botón de calibración rápida.

### Pruebas de aceptación

- Cada modo puede seleccionarse desde ajustes.
- El modo de inclinación no se activa sin sensor disponible; presentar estado no disponible sin bloquear los otros modos.
- La calibración rápida se solicita mediante acción explícita del jugador.
- Cambiar modo no debe alterar la configuración de conducción del vehículo ni los datos de tuning.
- El comportamiento de dirección se valida con SYS-01; esta matriz no fija sensibilidad ni curvas numéricas adicionales.

## 4. Editor de layout táctil

El jugador debe poder:
- arrastrar posición de los controles;
- escalar tamaño entre 75 % y 140 %;
- ajustar opacidad entre 30 % y 100 %;
- ajustar sensibilidad de giro y freno.

### Pruebas de aceptación

- Los controles editables se pueden mover y redimensionar sin quedar fuera del área utilizable de pantalla.
- La previsualización debe representar el tamaño y opacidad que se aplicarán durante conducción.
- Debe existir una forma de confirmar o cancelar cambios sin guardar accidentalmente una edición incompleta.
- Persistencia de layout y formato de configuración se definirán al implementar SYS-08 y SYS-07; no se crea un esquema de datos ni un valor predeterminado nuevo en esta matriz.

## 5. Mando Bluetooth

El soporte oficial completo permanece **[PENDIENTE §21]**. La arquitectura puede reservar una capa desacoplada de entrada, pero no se declara soporte completo, compatibilidad de modelos ni mapeo definitivo de gatillos/stick hasta aprobación y pruebas.

## 6. Relación con sistemas

- SYS-01 entrega velocidad, marcha, nitro, estado de drift y avisos de recuperación.
- SYS-02 entrega avisos de tráfico/cues pertinentes; la lógica de tráfico no debe duplicarse en HUD.
- SYS-03 entrega Heat, fase, último punto conocido y condiciones de búsqueda cuando la implementación espacial exista.
- SYS-07 debe persistir progreso y ajustes de usuario, manteniendo los ajustes de accesibilidad separados en `UserSettings.sav`.
- SYS-09 controla navegación de menús y límite de dos toques desde pausa/garaje.
- SYS-10 controla subtítulos, contraste, daltonismo, vibración y opciones de movimiento.

## 7. Accesibilidad y lectura

- Heat siempre incluye número 1–5 además del color.
- Iconos de minimapa usan forma/texto/color para diferenciar información.
- Subtítulos: Pequeño/Medio/Grande, fondo opaco o semitransparente y etiqueta de hablante con contraste.
- Vibración, motion blur, camera shake y destellos intensos deben poder reducirse/desactivarse según SYS-10.
- La jerarquía de lectura mantiene despejada la carretera y no hace depender una alerta crítica de un matiz cromático.

## 8. Matriz de estado

| Bloque | Documentado en Biblia | Fuente Unity implementada | Integrado/probado |
|---|---|---|---|
| Distribución HUD | Sí | No | No |
| Minimapa y conos Heat | Sí | No | No |
| Velocímetro/marcha/nitro | Sí | No | No |
| Flechas | Sí | No | No |
| Volante flotante | Sí | No | No |
| Inclinación/calibración | Sí | No | No |
| Editor de layout | Sí | No | No |
| Mando Bluetooth | Pendiente §21 | No | No |
| Persistencia de layout | Requiere SYS-07 | No | No |
| Accesibilidad visual | Sí, SYS-10 | No | No |

## 9. Límites

- No se crean todavía prefabs, Canvas, Input Actions ni scripts Unity.
- No se inventan posiciones exactas en píxeles, sensibilidad inicial, tamaños por control ni curvas de inclinación.
- No se resuelve el soporte oficial de mando pendiente de §21.
- La Biblia maestra permanece sin cambios.
