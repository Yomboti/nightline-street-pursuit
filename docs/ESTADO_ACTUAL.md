# NIGHTLINE: STREET PURSUIT — Estado actual

**Corte:** 1 de enero de 2027  
**Rama:** main  
**Fuente canónica:** Biblia del juego.txt  
**SHA de la Biblia:** 6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368

## Dirección

- Mundo abierto grande con seis ciudades completas conectadas.
- Android prioritario; Unreal Engine 5 como motor objetivo.
- Campaña y mundo abierto offline.
- Núcleo C++20 portable, con adaptadores UE5 posteriores.
- La Biblia es la autoridad; las 16 decisiones de §21 siguen pendientes.

## Estado técnico

### SYS-02 — Tráfico civil
- Implementado: reglas iniciales de capacidad, spawn frontal, señalización de carril, cues de cruce y protección en curva ciega.
- Probado: C++20 Debug y Release, CTest 1/1 en cada configuración.
- Parcial/pendiente: pooling real, IA de circulación, carriles, semáforos, pilotos espontáneos, integración UE5 y perfilado Android.
- Documento: docs/SYS-02_IMPLEMENTACION.md.

### SYS-03 — Policía / Heat
- Implementado: tabla Heat 1–5, fases, enfriamiento, escondites, regla de taller, anti-spawn, bloqueo señalizado y condición de arresto.
- Probado: C++20 Debug y Release, CTest 1/1 en cada configuración.
- Parcial/pendiente: IA espacial, patrullas reales, cámaras, bloqueos, HUD, eventos narrativos e integración UE5.
- Documento: docs/SYS-03_IMPLEMENTACION.md.

### SYS-07 — Guardado
- Implementado: núcleo C++20 portable, tres ranuras, CRC32, temporales, .bak, espejos, recuperación y migración delegada.
- Probado: round-trip, independencia de slots, ajustes separados, restauración fallida, persistencia de migración y corrupción de respaldo.
- CI previo: Debug/Release aprobados en runs 53168502003, 53168904647 y 53168987049. La matriz de tres módulos pasó: run 53169563484, los seis jobs save/traffic/police × Debug/Release en success.
- Pendiente: sincronización durable de plataforma, integración UE5, autosave conectado y QA Android real.
- Documento: docs/SYS-07_IMPLEMENTACION.md.

### SYS-01 / SYS-08 y fuentes históricos
- Los paquetes de rondas anteriores se comunicaron, pero sus fuentes originales no se encontraron en el árbol auditado.
- No reconstruirlos de memoria ni declarar integración. Recuperar los ZIP/fuentes originales antes de importarlos.

## Arquitectura

- Contratos y límites: docs/ARQUITECTURA_CORE.md.
- traffic, police y save son bibliotecas CMake separadas.
- Ninguna está integrada todavía en Unreal Engine 5.

## Automatización y entregas

- .github/workflows/sys07-tests.yml se amplía a matriz save, traffic, police × Debug/Release.
- El workflow APK permanece manual (workflow_dispatch); no iniciar builds APK sin autorización.
- No se modificó la Biblia ni se cerró ninguna decisión §21.

## Próximos trabajos

1. Confirmar la nueva CI de seis jobs.
2. Ampliar pruebas SYS-07 de cada ruta de recuperación y fallos de escritura.
3. Completar pooling/IA de tráfico y comportamiento policial espacial.
4. Diseñar adaptadores UE5 y el servicio durable Android.
5. Recuperar los fuentes originales SYS-01/08 y cualquier trabajo previo pendiente.
