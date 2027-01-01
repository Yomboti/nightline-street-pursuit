# NIGHTLINE: STREET PURSUIT — Estado actual

**Corte:** 2027-01-01  
**Rama:** `main`  
**Fuente canónica:** [Biblia del juego.txt](Biblia%20del%20juego.txt)  
**SHA de la Biblia verificado:** `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`

## Dirección del proyecto

- Juego de carreras arcade nocturno, mundo abierto con seis ciudades completas conectadas.
- Android como plataforma prioritaria; Unreal Engine 5 como motor objetivo.
- Campaña y mundo abierto 100 % offline.
- Núcleo C++ portable, con integración UE5 posterior.
- El prototipo HTML/Canvas y WebView anterior es legado; no sustituye al producto UE5.

## Estado técnico verificado

### SYS-07 — Guardado y recuperación
- **Implementado:** núcleo C++20 portable inicial en `core/save/`.
- **Probado:** compilación y CTest 1/1 en Debug y Release en el entorno local.
- **Integrado UE5/Android:** no.
- **Pendiente:** sincronización durable de plataforma, conexión de autosave con gameplay, migraciones históricas y QA real en Android.
- Detalles: [SYS-07_IMPLEMENTACION.md](SYS-07_IMPLEMENTACION.md).

### SYS-01/02/03/08
- Hay avances históricos comunicados en paquetes locales de rondas 01/02.
- Esos fuentes no estaban presentes en las rutas esperadas del árbol GitHub inspeccionado en la ronda 03.
- No declarar dichos módulos integrados en main hasta recuperar/importar los originales y verificarlos.

### Automatización
- CI de SYS-07 configurado para Debug y Release; la corrección de restauración (run `53168904647`) pasó Debug y Release. La revisión posterior de persistencia de migraciones (run `53168987049`, commit `d6c47b6`) está en ejecución.
- Workflow de APK cambiado a ejecución manual; no se iniciarán nuevas compilaciones APK automáticamente por cada push.

## Estado documental

- Biblia maestra: conservada, no modificada.
- Decisiones §21: 16 pendientes; ninguna cerrada por inferencia.
- Continuidad: INICIO_NUEVO_CHAT.md, CONTINUIDAD.md, DECISIONES.md y CHANGELOG.md.

## Siguiente trabajo

1. Completar y verificar CI de la prueba de restauración fallida; después ampliar pruebas de corrupción, migración y fallos de escritura.
2. Diseñar adaptador durable Android/UE5 y puntos de autosave sin acoplar SaveSystem a UI.
3. Recuperar las fuentes exactas de rondas 01/02 y sincronizarlas sin reconstrucción especulativa.
4. Continuar SYS-02/03 y luego SYS-04/05/06 según los contratos de la Biblia.

## Criterios

Distinguir documentado, implementado, probado e integrado. Compilar no significa completar. No modificar la Biblia ni resolver §21 sin aprobación.
