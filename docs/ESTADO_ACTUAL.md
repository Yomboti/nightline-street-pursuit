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
- Probado localmente: Debug y Release, CTest 1/1 independiente.
- Parcial/pendiente: pooling real, IA de circulación, carriles, semáforos, pilotos espontáneos, integración UE5 y perfilado Android.

### SYS-03 — Policía / Heat
- Implementado: tabla Heat 1–5, fases, enfriamiento, escondites, regla de taller, anti-spawn, bloqueo señalizado y condición de arresto.
- Probado localmente: Debug y Release, CTest 1/1 independiente.
- Parcial/pendiente: IA espacial, patrullas reales, cámaras, bloqueos, HUD, eventos narrativos e integración UE5.

### SYS-07 — Guardado
- Implementado: núcleo C++20 portable, tres ranuras, CRC32, temporales, .bak, espejos y migración delegada.
- Probado: round-trip, independencia de slots, ajustes separados, restauración fallida, persistencia de migración y corrupción simultánea de todos los respaldos.
- CI anterior: run 53169563484, seis jobs (save/traffic/police × Debug/Release), todos success.
- Pendiente: sincronización durable de plataforma, integración UE5, autosave conectado y QA Android real.

## Build integrado

- core/CMakeLists.txt añade save, traffic y police.
- Build local conjunto Debug y Release: 3/3 pruebas aprobadas en cada configuración.
- CI run 53169782147 del build unificado: Debug y Release success.
- Corrección SYS-02 de reutilización de slots: CI run 53169902379 detectó que faltaba publicar el guard de coordenadas NaN. El guard quedó corregido en commit 1ca426c; CI run 53170009629 finalizado: Debug y Release success.
- La nueva CI unificada ejecutará dos jobs, Debug y Release, con los tres módulos en el mismo árbol CMake.

## Fuentes históricos

Los paquetes de rondas anteriores se comunicaron, pero sus fuentes originales SYS-01/08 no se encontraron en el árbol auditado. No reconstruirlos de memoria ni declarar integración; recuperar los ZIP/fuentes originales antes de importarlos.

## Automatización y entregas

- Workflow Core C++ tests configura, compila y prueba el núcleo completo.
- El workflow APK permanece manual (workflow_dispatch); no iniciar builds APK sin autorización.
- No se modificó la Biblia ni se cerró ninguna decisión §21.

## Próximos trabajos

1. Confirmar CI del build unificado Debug/Release.
2. Completar pooling/IA de tráfico y comportamiento policial espacial.
3. Diseñar adaptadores UE5 y el servicio durable Android.
4. Recuperar los fuentes originales SYS-01/08 y cualquier trabajo previo pendiente.
