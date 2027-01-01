# SYS-08 — Trazabilidad de HUD móvil y controles

**Estado:** matriz de requisitos y aceptación; no es una implementación de UI.
**Fuente canónica:** Biblia del juego, Volumen 9, SYS-08. Los asuntos de mando completo siguen pendientes de §21.

## 1. Composición del HUD de conducción

| Zona | Elementos canónicos | Condición de aceptación |
|---|---|---|
| Área central | Mantener 72–78 % libre en 16:9 / 20:9 | Elementos de HUD no tapan la trazada ni la lectura de obstáculos |
| Superior izquierda | Minimapa circular/redondeado: GPS de ruta, talleres, conos policiales Heat e icono de objetivo | Se muestran solo marcadores relevantes y legibles |
| Superior derecha | Heat 1–5 cuando está activo, posición 1/4, reloj o contador CP y pausa | Heat no ocupa espacio innecesario cuando no está activo |
| Inferior centro/derecha | Velocímetro numérico km/h o mph, marcha 1–8/R, nitro segmentado y barra sutil de Integridad | Integridad aparece solo cuando aplica en persecuciones/escoltas |
| Superior centro/contextual | Tarjeta breve de radio que no tapa la trazada | Mostrar información contextual sin convertirla en panel persistente |
| Contextual LOC-VAL | Aviso térmico | No mostrar el indicador térmico en otras ciudades/eventos |

## 2. Modos de dirección

- Flechas izquierda/derecha.
- Volante flotante.
- Inclinación mediante giroscopio opcional, con botón de calibración rápida.

No se define todavía cuál será el modo inicial seleccionado en la primera instalación; no añadir un default no especificado.

## 3. Editor de layout táctil

| Parámetro | Rango canónico |
|---|---:|
| Escala de controles | 75 %–140 % |
| Opacidad | 30 %–100 % |
| Posición | Arrastrable |
| Sensibilidad | Ajustable para giro y freno |

Criterios:
- Cada control puede reposicionarse y escalarse.
- La opacidad debe respetar el rango.
- Sensibilidad de giro y freno se configura sin introducir valores de sensibilidad predeterminados no presentes en la Biblia.
- Los cambios deben persistir mediante SYS-07 como parte de ajustes del usuario, sin mezclarlos con el progreso de campaña.

## 4. Mando y estado pendiente

La Biblia contempla una capa Enhanced Input preparada para gatillos analógicos y stick, pero el soporte oficial completo de mando Bluetooth HID permanece [PENDIENTE §21]. Por tanto:
- Diseñar la abstracción de entrada desacoplada.
- No declarar una matriz de mandos compatibles ni soporte completo antes de resolver §21 y probar hardware.
- No hacer depender los controles táctiles de la presencia de mando.

## 5. Pruebas de aceptación pendientes

1. Verificar área central libre en 16:9 y 20:9.
2. Verificar que cada elemento aparece en la zona indicada.
3. Heat oculto cuando no está activo; visible y legible en niveles 1–5.
4. Posición, reloj/CP y pausa no se solapan.
5. Velocímetro, marcha, nitro y barra de Integridad aparecen con sus condiciones.
6. Barra de Integridad no se presenta fuera de persecuciones/escoltas.
7. Tarjeta de radio no tapa la trazada.
8. Aviso térmico solo en LOC-VAL.
9. Probar los tres modos de dirección y calibración de giroscopio.
10. Verificar límites mínimo/máximo de escala y opacidad.
11. Guardar, reiniciar y comprobar persistencia de layout/sensibilidad.
12. Probar resoluciones, relaciones de aspecto, notch y áreas seguras en Android real.

## 6. Dependencias

- SYS-01: velocidad, marcha, nitro, estado de drift y contexto de conducción.
- SYS-02: tráfico, marcadores y avisos de cruce.
- SYS-03: Heat, fase policial y conos/alertas.
- SYS-07: persistencia de configuración y recuperación.
- SYS-09: pausa y navegación.
- SYS-10: contraste, daltonismo, subtítulos y opciones de sensibilidad reducida.

## 7. Límites

- No existe aún una escena o UI Unity implementada.
- No se ha definido un HUD final ni un layout de controles visualmente aprobado.
- No se resuelve el soporte completo de mando HID.
- No se fija un valor de sensibilidad inicial ni modo inicial de dirección.
- Esta matriz no modifica la Biblia ni ninguna de las 16 decisiones de §21.
