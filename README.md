# NIGHTLINE: STREET PURSUIT

Proyecto de videojuego de carreras arcade nocturno, de mundo abierto, con campaña narrativa, persecuciones policiales y vehículos ficticios originales.

## Dirección oficial del proyecto

- **Plataforma prioritaria:** Android.
- **Motor objetivo:** Unreal Engine 5.
- **Mundo:** seis ciudades completas conectadas: Metrópolis, Costa Azul, Distrito Industrial, Sierra Norte, Valle del Desierto y Ciudad Antigua.
- **Campaña y mundo abierto:** diseñados para funcionar sin conexión.
- **Fuente canónica:** [Biblia del juego.txt](docs/Biblia%20del%20juego.txt).
- **Continuidad entre sesiones:** [Registro de desarrollo](docs/CONTINUIDAD.md).

## Regla de producción

La Biblia maestra es la autoridad para narrativa, personajes, diálogos, ciudades, vehículos, eventos, sistemas y requisitos técnicos. Todo cambio de código o documentación debe respetarla. No se sustituyen escenas, datos ni identificadores por resúmenes. Las propuestas se marcan como propuestas y las decisiones pendientes de la sección 21 permanecen abiertas hasta recibir aprobación.

Cada ronda de trabajo debe:
1. Revisar la Biblia y el estado existente antes de modificar.
2. Implementar y probar cambios en el ámbito acordado.
3. Actualizar el registro de continuidad con archivos, sistemas, pruebas, pendientes y próximo paso.
4. Publicar los cambios verificados en la rama `main`.
5. Mantener la Biblia original dentro del repositorio y no editarla como si fuera un changelog.

## Estado de transición

El repositorio conserva una implementación anterior basada en Canvas/WebView. Se considera **prototipo heredado**, no la arquitectura final. La migración hacia el núcleo C++ independiente y la integración posterior con Unreal Engine 5 para Android son la dirección vigente. No se debe presentar la versión WebView como el juego UE5 terminado.

## Estructura documental

- `docs/Biblia del juego.txt` — documento maestro íntegro.
- `docs/CONTINUIDAD.md` — historial acumulativo y punto de reanudación.
- `INICIO_NUEVO_CHAT.md` — instrucciones para recuperar el contexto al abrir otra conversación.
- `docs/ESTADO_ACTUAL.md` — estado verificado de documentación, código, pruebas y próximos trabajos.
- `docs/DECISIONES.md` — seguimiento de las 16 decisiones pendientes de §21.
- `docs/CHANGELOG.md` — historial acumulativo de rondas y cambios.
- `docs/SYS-07_IMPLEMENTACION.md` — contrato, implementación y límites del sistema de guardado.
- `core/save/` — núcleo C++20 portable de SYS-07 y pruebas.
- `core/traffic/` — primera implementación portable SYS-02 y pruebas.
- `core/police/` — primera implementación portable SYS-03 y pruebas.
- `docs/ARQUITECTURA_CORE.md` — límites y flujo previsto entre núcleo portable y adaptadores UE5.
- `docs/SYS-02_IMPLEMENTACION.md` / `docs/SYS-03_IMPLEMENTACION.md` — alcance y límites de las implementaciones iniciales.
- El código y los recursos se incorporarán por módulos, conservando identificadores estables y trazabilidad con la Biblia.

## Alcance de entregas

No declarar el juego terminado por tener un prototipo compilable. Distinguir siempre entre implementado, probado, parcial y pendiente. No generar APK ni publicar builds de distribución sin autorización expresa.
