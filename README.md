# NIGHTLINE: STREET PURSUIT

Proyecto de videojuego de carreras arcade nocturno, de mundo abierto, con campaña narrativa, persecuciones policiales y vehículos ficticios originales.

## Dirección oficial del proyecto

- **Plataforma prioritaria:** Android.
- **Motor principal aprobado:** Godot 4.8 estable.
- **Renderizado:** Mobile/Vulkan como perfil principal Android, con validación física y perfiles de calidad escalables.
- **Motores anteriores:** Unity 6.7 LTS + URP queda como histórico; Unreal Engine 5 permanece pausado. Se conserva su documentación y trabajo previo.
- **Mundo:** seis ciudades completas conectadas: Metrópolis, Costa Azul, Distrito Industrial, Sierra Norte, Valle del Desierto y Ciudad Antigua.
- **Campaña y mundo abierto:** diseñados para funcionar sin conexión.
- **Núcleo de reglas:** C++20 portable, separado del motor; integración futura con Godot mediante GDExtension Android, pendiente.
- **Fuente canónica:** [Biblia del juego.txt](docs/Biblia%20del%20juego.txt).
- **Proyecto Godot:** `game/` (Godot 4.8, Mobile/Vulkan, escena 3D y conducción arcade provisional).
- **Continuidad entre sesiones:** [Registro de desarrollo](docs/CONTINUIDAD.md).

## Regla de producción

La Biblia maestra es la autoridad para narrativa, personajes, diálogos, ciudades, vehículos, eventos, sistemas y requisitos técnicos. Todo cambio de código o documentación debe respetarla. No se sustituyen escenas, datos ni identificadores por resúmenes. Las propuestas se marcan como propuestas y las decisiones pendientes de la sección 21 permanecen abiertas hasta recibir aprobación.

La selección de Godot 4.8 como motor principal es una decisión explícita del responsable del proyecto; no modifica el canon narrativo ni resuelve las 16 decisiones reservadas de §21.

Cada ronda de trabajo debe:
1. Revisar la Biblia y el estado existente antes de modificar.
2. Implementar y probar cambios en el ámbito acordado.
3. Actualizar el registro de continuidad con archivos, sistemas, pruebas, pendientes y próximo paso.
4. Publicar los cambios verificados en la rama `main`.
5. Mantener la Biblia original dentro del repositorio y no editarla como si fuera un changelog.

## Estado de transición

El repositorio conserva una implementación anterior basada en Canvas/WebView y fuentes experimentales Unity. Se consideran **histórico/prototipo heredado**, no la arquitectura final. El proyecto de juego activo está en `game/` y usa Godot 4.8.

El núcleo C++20 portable ya contiene implementaciones iniciales de SYS-02 (tráfico), SYS-03 (policía) y SYS-07 (guardado). Estos módulos no dependen de UE5 y se conservan. La integración con Godot mediante GDExtension Android todavía no está implementada ni probada.

Unity 6.7 + URP queda como dirección histórica y Unreal Engine 5 sigue pausado. La primera base Godot está incorporada a `main`; aún no equivale a una versión completa del juego ni a una integración del núcleo C++.

## Estructura documental

- `docs/Biblia del juego.txt` — documento maestro íntegro.
- `docs/ARQUITECTURA_UNITY_ANDROID.md` — documentación histórica de Unity; no es la arquitectura de producción vigente.
- `Unity/Assets/Scripts/Diagnostics/NightlineLogBootstrap.cs` — logger histórico Unity (no continuar esa ruta).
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
- `docs/CONTRATO_INTEROP_UNITY_CPP.md` — contrato C ABI experimental parcial para SYS-02/SYS-03; falta GDExtension Android.
- `docs/SYS-01_TRAZABILIDAD_CONDUCCION.md` — trazabilidad de conducción contra la Biblia.
- `docs/SYS-07_AUTOSAVE_CONTRACT.md` — disparadores y reglas del guardado automático.
- `docs/SYS-02_IMPLEMENTACION.md` / `docs/SYS-03_IMPLEMENTACION.md` — alcance y límites de las implementaciones iniciales.
- `docs/ESCENA_VERTICAL_UNITY.md` — especificación de la primera escena técnica Unity.
- `docs/REVISION_TECNICA_RONDA13.md` — auditoría y endurecimiento de la ronda 13.
- `docs/REVISION_TECNICA_RONDA18.md` — logger y transición a Godot.
- `docs/REVISION_TECNICA_RONDA19.md` — conducción, tráfico ambiental, streaming de sectores, perfiles gráficos y CI.

## Alcance de entregas

No declarar el juego terminado por tener un prototipo compilable. Distinguir siempre entre implementado, probado, parcial e integrado. No generar APK ni publicar builds de distribución sin autorización expresa.

- `docs/SYS-08_HUD_INPUT_TRAZABILIDAD.md` — requisitos HUD móvil, controles táctiles, editor de layout y accesibilidad (sin implementación Unity aún).
- `docs/SYS-01_PLAN_PRUEBAS_CONDUCCION.md` — plan de aceptación para el futuro VehicleCore, sin inventar parámetros físicos.

- `docs/REVISION_TECNICA_RONDA14.md` — validación SYS-07, trazabilidad SYS-08 y estado de interop.

- `core/interop/` — fachada C ABI experimental para SYS-03, con pruebas C++; aún no integrada en Godot/Android ni ABI final.
- `docs/REVISION_TECNICA_RONDA15.md` — registro de la primera frontera C ABI experimental y su CI.
