# NIGHTLINE — Historial de cambios

Registro acumulativo de hitos documentales y técnicos. Las entradas antiguas se conservan; las correcciones de estado se agregan como notas posteriores en lugar de reescribir la historia.

## 2027-01-01 — Continuidad documental y auditoría de GitHub

- Confirmado que `main` es la única rama de trabajo.
- Verificada la presencia de `docs/Biblia del juego.txt`, `README.md` y `docs/CONTINUIDAD.md`.
- Verificada la Biblia maestra en 4.257 líneas; blob SHA en el momento de la inspección: `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`.
- Añadidos `INICIO_NUEVO_CHAT.md`, `docs/ESTADO_ACTUAL.md`, `docs/DECISIONES.md` y este `docs/CHANGELOG.md`.
- Se detectó que las fuentes C++ de las rondas 01/02 no están en las rutas esperadas del árbol inspeccionado. Se registra la limitación para evitar declarar código como integrado sin verificarlo.
- No se realizó compilación nueva en este corte.

## Rondas técnicas anteriores — registro histórico

### Ronda 01 (paquete local comunicado)
- SYS-01: núcleo parcial de conducción, superficies, drift, nitro y solicitud de reset.
- SYS-02/03: reglas iniciales de tráfico y policía.
- SYS-07: guardado con tres slots, CRC32 y flujo temporal/backup; serializer completo y durabilidad de plataforma pendientes.
- SYS-08: validación de parámetros del HUD móvil.
- Pruebas comunicadas: C++20 Debug/Release, dos grupos de pruebas; Debug con aserciones activas.
- Estado GitHub: fuentes no localizados en el árbol inspeccionado el 2027-01-01.

### Ronda 02 (paquete local comunicado)
- SYS-01: regla térmica para LOC-VAL/EV-21, >35 °C, tres cargas encadenadas y enfriamiento de cuatro segundos.
- SYS-02: TrafficPool con capacidades de prueba Bajo 10, Medio 16 y Alto 22; distancias de aparición 90 m ciudad / 160 m autopista.
- SYS-03: PolicePool de seis unidades, fases persecución/búsqueda/enfriamiento, escondites ×1,8 y acceso seguro al taller tras más de cinco segundos sin contacto visual.
- Pruebas comunicadas: Debug 2/2 y Release 2/2 con comprobaciones activas en Release.
- Estado GitHub: fuentes no localizados en el árbol inspeccionado el 2027-01-01.

## Política

Añadir una nueva entrada por ronda con fecha, resumen, archivos, pruebas, commit y pendientes. No borrar ni reescribir las entradas históricas para ocultar errores o cambios de criterio.
