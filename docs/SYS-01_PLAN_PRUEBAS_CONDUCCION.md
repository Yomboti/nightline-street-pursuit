# SYS-01 — Plan de pruebas de conducción arcade

**Estado:** plan de aceptación trazado contra la Biblia; no es física implementada ni define coeficientes nuevos.
**Fuente:** Vol. 9, SYS-01 y SYS-10.  
**Prioridad de producción:** P0, según el paquete de producción maestro.

## 1. Matriz de vehículos y superficies

La conducción debe diferenciar clases D–S y tracciones FWD/RWD/AWD. El conjunto de pruebas debe incluir vehículos representativos de las clases y tracciones una vez que las fichas CAR canónicas se conecten al prototipo. No asignar clase/tracción a coches sin consultar su ficha en la Biblia.

| Superficie | Identificador | Agarre | Drift | Prueba |
|---|---|---:|---:|---|
| Asfalto seco | — | 1,00 | 1,00 | Línea base de aceleración, frenada, curva y recuperación |
| Adoquín | LOC-ANT | 0,92 | 1,05 | Comparar agarre y estabilidad frente a línea base |
| Mojado | LOC-MET / LOC-IND | 0,82 | 1,18 | Frenada, curva y derrape con superficie húmeda |
| Aguanieve | LOC-SIE | 0,72 | 1,24 | Respuesta y control con agarre reducido |
| Tierra roja | LOC-VAL | 0,78 | 1,30 | Respuesta de tracción y mitigación AWD/Nomad V8 |

No calcular una fórmula de mitigación AWD/Nomad V8: la Biblia indica la mitigación, pero no define su fórmula.

## 2. Transmisión y control

- Confirmar transmisión automática por defecto.
- Verificar opción secuencial manual sin cambiar la configuración por defecto.
- Aceleración progresiva.
- Frenada legible y desplazamiento de peso sutil al entrar en curva.
- Evitar subviraje frustrante y trompos aleatorios.
- Verificar frenada en recta y curva con clases/tracciones representativas.

No introducir curvas de par, relaciones de marcha, fuerzas, límites de giro ni frecuencias de simulación que no estén aprobados.

## 3. Drift y puntuación

1. Activación mediante freno corto + giro.
2. Activación mediante botón dedicado de freno de mano.
3. Asistencia de ángulo suave para control táctil.
4. Comprobar banda óptima 18°–42° para carga de nitro y multiplicación de puntuación.
5. Soltar derrape y comprobar realineación progresiva sin latigazo.
6. Repetir en cada superficie y tracción sin cambiar los coeficientes canónicos.

## 4. Nitro

- Tres cargas independientes, no una barra indiferenciada.
- Duración base por carga: 2,0 s en clase base, escalable según la configuración aprobada del vehículo.
- Fuentes de recarga que deben probarse por separado: drift limpio, adelantamiento cercano al tráfico, rebufo y saltos/umbrales de velocidad.
- No asignar cantidades de recarga que la Biblia no especifique.

### Caso térmico restringido

Solo en LOC-VAL y EV-21:
- encadenar tres cargas seguidas;
- condición ambiental superior a 35 °C;
- observar elevación del indicador térmico;
- soltar nitro durante cuatro segundos y verificar refrigeración.

No extender este comportamiento a otras ciudades o eventos.

## 5. Colisiones y recuperación

- Rebote lateral suave en guardarraíl.
- Pérdida de velocidad proporcional al ángulo de impacto, sin coeficiente inventado.
- Reset tras 3,5 s volcado/atascado.
- Reset tras salida total al barranco/mar en LOC-COS y LOC-SIE.
- Recolocar en pista limpia con pequeña penalización temporal; la magnitud exacta permanece sin fijar.

## 6. Asistencias SYS-10

Cada caso se ejecuta con las opciones canónicas:
- Frenada asistida: Off / Baja / Alta.
- Estabilidad: Estándar / Precisión.
- Trazada dinámica: Off / Solo frenada / Completa.
- Aceleración automática opcional.

No inferir valores internos de fuerza o sensibilidad a partir del nombre del nivel.

## 7. Telemetría y aceptación

Registrar durante cada caso:
- clase y tracción del vehículo;
- superficie/LOC;
- velocidad, marcha y entrada del jugador;
- ángulo de drift y tiempo dentro de la banda óptima;
- carga de nitro consumida/recargada;
- resultado de frenada, curva, colisión y recuperación;
- perfil gráfico y dispositivo cuando exista build Unity.

La aceptación requiere consistencia entre clases/tracciones/superficies y cumplimiento de los comportamientos de la Biblia. No se fija FPS, tick rate, distancia de frenado ni puntuación de referencia sin perfilado y calibración autorizada.

## 8. Dependencias y estado

- SYS-04 aporta tuning mecánico; SYS-01 debe consumir los resultados y no duplicar la lógica de piezas.
- SYS-10 aporta asistencias.
- SYS-02 aporta tráfico para adelantamientos cercanos y rebufo.
- SYS-07 persiste configuración y progreso cuando la integración esté lista.
- No se localizó la fuente histórica SYS-01 VehicleCore en el árbol actual. Este plan no la reconstruye.
- No existe proyecto Unity ejecutable, física implementada ni prueba en Android real.
