# NIGHTLINE: STREET PURSUIT

Proyecto de videojuego de carreras arcade nocturno, de mundo abierto, con campaña narrativa, persecuciones policiales y vehículos ficticios originales.

## Dirección oficial del proyecto

- **Plataforma prioritaria:** Android.
- **Motor principal aprobado:** Unity 6.7 LTS.
- **Renderizado:** Universal Render Pipeline (URP), con calidad escalable por dispositivo.
- **Motor alternativo en pausa:** Unreal Engine 5. Se conserva como opción futura; no se elimina el trabajo previo.
- **Mundo:** seis ciudades completas conectadas: Metrópolis, Costa Azul, Distrito Industrial, Sierra Norte, Valle del Desierto y Ciudad Antigua.
- **Campaña y mundo abierto:** diseñados para funcionar sin conexión.
- **Núcleo de reglas:** C++20 portable, separado del motor; integración Unity mediante adaptadores, pendiente.
- **Fuente canónica:** [Biblia del juego.txt](docs/Biblia%20del%20juego.txt).
- **Arquitectura técnica Unity/Android:** [ARQUITECTURA_UNITY_ANDROID.md](docs/ARQUITECTURA_UNITY_ANDROID.md).
- **Continuidad entre sesiones:** [Registro de desarrollo](docs/CONTINUIDAD.md).

## Regla de producción

La Biblia maestra es la autoridad para narrativa, personajes, diálogos, ciudades, vehículos, eventos, sistemas y requisitos técnicos. Todo cambio de código o documentación debe respetarla. No se sustituyen escenas, datos ni identificadores por resúmenes. Las propuestas se marcan como propuestas y las decisiones pendientes de la sección 21 permanecen abiertas hasta recibir aprobación.

La selección de Unity 6.7 LTS + URP es una decisión de tecnología de producción aprobada por el responsable del proyecto; no modifica el canon narrativo ni resuelve las 16 decisiones reservadas de §21.

Cada ronda de trabajo debe:
1. Revisar la Biblia y el estado existente antes de modificar.
2. Implementar y probar cambios en el ámbito acordado.
3. Actualizar el registro de continuidad con archivos, sistemas, pruebas, pendientes y próximo paso.
4. Publicar los cambios verificados en la rama `main`.
5. Mantener la Biblia original dentro del repositorio y no editarla como si fuera un changelog.

## Estado de transición

El repositorio conserva una implementación anterior basada en Canvas/WebView. Se considera **prototipo heredado**, no la arquitectura final.

El núcleo C++20 portable ya contiene implementaciones iniciales de SYS-02 (tráfico), SYS-03 (policía) y SYS-07 (guardado). Estos módulos no dependen de UE5 y se conservan. La integración con Unity todavía no está implementada ni probada.

Unreal Engine 5 queda pausado como alternativa futura. No se elimina su documentación histórica ni se afirma que exista una migración de motor ya ejecutada.

## Estructura documental

- `docs/Biblia del juego.txt` — documento maestro íntegro.
- `docs/ARQUITECTURA_UNITY_ANDROID.md` — dirección de motor, renderizado, mundo abierto, diagnóstico automático y plan de validación Android.
- `Unity/Assets/Scripts/Diagnostics/NightlineLogBootstrap.cs` — logger automático de sesión Unity (fuente añadida; pendiente de compilación y prueba).
- `docs/CONTINUIDAD.md` — historial acumulativo y punto de reanudación.
- `INICIO_NUEVO_CHAT.md` — instrucciones para recuperar el contexto al abrir otra conversación.
- `docs/ESTADO_ACTUAL.md` — estado verificado de documentación, código, pruebas y próximos trabajos.
- `docs/DECISIONES.md` — seguimiento de las 16 decisiones pendientes de §21.
- `docs/CHANGELOG.md` — historial acumulativo de rondas y cambios.
- `docs/SYS-07_IMPLEMENTACION.md` — contrato, implementación y límites del sistema de guardado.
- `docs/SYS-07_HARDENING_RONDA14.md` — validación de límites, migraciones, CRC y matriz de fallos del guardado.
- `core/save/` — núcleo C++20 portable de SYS-07 y pruebas.
- `core/traffic/` — primera implementación portable SYS-02 y pruebas.
- `core/police/` — primera implementación portable SYS-03 y pruebas.
- `docs/ARQUITECTURA_CORE.md` — límites del núcleo portable y sus adaptadores de motor.
- `docs/CONTRATO_INTEROP_UNITY_CPP.md` — contrato propuesto C ABI/P/Invoke (no implementado).
- `docs/SYS-01_TRAZABILIDAD_CONDUCCION.md` — trazabilidad de conducción contra la Biblia.
- `docs/SYS-07_AUTOSAVE_CONTRACT.md` — disparadores y reglas del guardado automático.
- `docs/SYS-02_IMPLEMENTACION.md` / `docs/SYS-03_IMPLEMENTACION.md` — alcance y límites de las implementaciones iniciales.
- `docs/ESCENA_VERTICAL_UNITY.md` — especificación de la primera escena técnica Unity.
- `docs/REVISION_TECNICA_RONDA13.md` — auditoría y endurecimiento de la ronda 13.

## Alcance de entregas

No declarar el juego terminado por tener un prototipo compilable. Distinguir siempre entre implementado, probado, parcial e integrado. No generar APK ni publicar builds de distribución sin autorización expresa.

- `docs/SYS-08_HUD_INPUT_TRAZABILIDAD.md` — requisitos HUD móvil, controles táctiles, editor de layout y accesibilidad (sin implementación Unity aún).
- `docs/SYS-01_PLAN_PRUEBAS_CONDUCCION.md` — plan de aceptación para el futuro VehicleCore, sin inventar parámetros físicos.

- `docs/REVISION_TECNICA_RONDA14.md` — validación SYS-07, trazabilidad SYS-08 y estado de interop.

- `core/interop/` — fachada C ABI experimental para SYS-03, con pruebas C++; aún no integrada en Unity/Android ni ABI final.
- `docs/REVISION_TECNICA_RONDA15.md` — registro de la primera frontera C ABI experimental y su CI.
