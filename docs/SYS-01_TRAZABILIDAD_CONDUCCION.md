# SYS-01 — Matriz de trazabilidad para la primera integración de conducción

**Estado:** auditoría de requisitos; no es una implementación de física ni una calibración nueva.
**Fuente:** Biblia, Volumen 9, SYS-01.

## Requisitos que deben mantenerse visibles

| Área | Requisito canónico | Comprobación de aceptación |
|---|---|---|
| Clases y tracción | Diferencias reales por clase D–S y FWD/RWD/AWD | Comparar respuestas con datos aprobados; no usar un único comportamiento genérico |
| Superficies | Seco, adoquín, mojado, aguanieve y tierra roja | Aplicar coeficientes de agarre/drift de la Biblia |
| Transmisión | Automática por defecto y opción secuencial manual | Arranque en automática; manual solo al activarlo |
| Frenada | Legible, desplazamiento de peso sutil; evitar subviraje frustrante y trompos aleatorios | Casos de frenada en recta y curva sin introducir fuerzas no aprobadas |
| Drift | Freno corto + giro o botón de freno de mano | Ambas rutas pueden activar derrape |
| Ángulo | Asistencia suave y banda óptima 18°–42° | Medir ángulo y validar carga de nitro/puntuación en esa banda |
| Salida de drift | Realineación progresiva, sin latigazo | Prueba de recuperación al soltar dirección |
| Nitro | Tres cargas independientes; 2,0 s por carga base, escalable | Consumo y duración por carga; no convertirlo en barra indiferenciada |
| Recarga | Drift limpio, adelantamientos cercanos, rebufo y saltos/umbrales de velocidad | Cada fuente debe producir recarga; cantidades no especificadas quedan pendientes |
| Calor | Solo LOC-VAL y EV-21: tres cargas encadenadas a >35 °C; soltar 4 s refrigera | No extenderlo a otras ciudades/eventos |
| Colisiones | Rebote lateral suave con pérdida proporcional al ángulo | Sin fijar coeficiente nuevo |
| Recuperación | Reset tras 3,5 s volcado/atascado o salida total al barranco/mar; pequeña penalización temporal | Probar cada condición; penalización exacta no cuantificada |

## Coeficientes de superficie de la Biblia

| Superficie | Agarre | Drift |
|---|---:|---:|
| Asfalto seco | 1,00 | 1,00 |
| Adoquín — LOC-ANT | 0,92 | 1,05 |
| Mojado — LOC-MET/IND | 0,82 | 1,18 |
| Aguanieve — LOC-SIE | 0,72 | 1,24 |
| Tierra — LOC-VAL | 0,78 | 1,30 |

La Biblia indica que AWD y coches tipo Nomad V8 mitigan la respuesta en tierra; la fórmula exacta de esa mitigación no está fijada aquí.

## Dependencias y límites

- SYS-04 tuning altera motor, transmisión, suspensión, frenos, neumáticos, diferencial, peso y nitro; SYS-01 debe consumir sus resultados sin duplicar la lógica de piezas.
- SYS-10 ofrece asistencias: frenada Off/Baja/Alta, estabilidad Estándar/Precisión, trazada Off/Solo frenada/Completa y aceleración automática opcional.
- No fijar curvas de par, relaciones, fuerzas, coeficientes internos, tick rate ni valores de penalización ausentes de la Biblia.
- Daños realistas y soporte oficial completo de mando permanecen pendientes de §21.
- La fuente original SYS-01 de rondas anteriores no está localizada; esta matriz no la sustituye ni pretende reconstruirla.
