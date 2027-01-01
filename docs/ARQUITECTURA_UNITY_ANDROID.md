# NIGHTLINE — Arquitectura Unity 6.7 LTS + URP para Android

**Estado:** dirección tecnológica aprobada; arquitectura preliminar documentada.  
**Fecha:** 1 de enero de 2027.  
**Motor principal:** Unity 6.7 LTS (línea 6000.7).  
**Render pipeline:** Universal Render Pipeline (URP).  
**Alternativa:** Unreal Engine 5 en pausa, conservada como opción futura.  
**Canon:** docs/Biblia del juego.txt, sin modificaciones.

## 1. Objetivo visual y de producto

Crear NIGHTLINE como un juego de carreras arcade nocturno de mundo abierto, con una presentación visual realista y detallada en Android, sin reducir el mundo a una ciudad ni convertirlo en un prototipo WebView.

La calidad debe escalar según el hardware. El objetivo no es forzar el máximo efecto gráfico en todos los móviles, sino preservar materiales, iluminación, siluetas, lectura de carretera, coches y atmósfera mientras se ajusta resolución, sombras, reflejos, efectos y densidad.

La selección de Unity es una decisión de tecnología de producción. No modifica personajes, historia, ciudades, eventos, vehículos, sistemas ni decisiones pendientes de la Biblia.

## 2. Por qué Unity 6.7 LTS + URP

- Unity 6.7 LTS es la versión LTS disponible en la fecha de esta decisión.
- URP permite un mismo proyecto con perfiles gráficos escalables para diferentes dispositivos.
- La línea 6.7 incorpora avances de URP, incluidos Screen Space Reflections y Surface Cache GI; su uso se debe validar por dispositivo y no asumir como requisito mínimo universal.
- HDRP no se selecciona como base Android.
- No se adopta Unity 7 ni una versión Preview/Beta como base inicial de producción.

Referencias oficiales consultadas:
- Unity 6 releases: https://unity.com/releases/unity-6
- Unity 6.7 LTS y características gráficas: https://discussions.unity.com/t/unity-6-7-lts-is-now-available/1743329/1
- Estrategia de render pipelines: https://unity.com/topics/the-path-to-a-single-render-pipeline-in-unity-7
- Comparación oficial de render pipelines: https://docs.unity.com/en-us/engine/6000.7/manual/render-pipelines/choose-a-render-pipeline/feature-comparison
- Optimización de renderizado móvil: https://docs.unity.com/en-us/engine/6000.7/manual/analysis/mobile-performance-optimization/mobile-optimize-rendering

## 3. Arquitectura general

- Unity/C# será responsable de escenas, GameObjects, componentes, física integrada donde corresponda, presentación, UI, audio, carga de contenido y ciclo de vida Android.
- C++20 portable seguirá conteniendo reglas de dominio y sistemas que puedan funcionar sin un motor.
- La interoperabilidad C#/C++ se diseñará mediante una capa explícita y pequeña. En Android se evaluará compilar el núcleo como plugin nativo; no se da por implementado.
- No introducir APIs Unity dentro de `core/`.
- No reescribir los sistemas ya probados solo por cambiar de motor.
- Los módulos actuales SYS-02, SYS-03 y SYS-07 son iniciales y parciales; no equivalen a IA, guardado o juego completo.

## 4. Mundo abierto de seis ciudades

Las seis ciudades canónicas siguen siendo obligatorias: Metrópolis, Costa Azul, Distrito Industrial, Sierra Norte, Valle del Desierto y Ciudad Antigua.

La producción se organizará por sectores cargables y descargables, manteniendo la continuidad de las carreteras y la navegación entre ciudades. La tecnología concreta de streaming se validará con un prototipo; no se fija aún una escala, número de sectores, tamaño de celdas ni distancia de carga porque esos datos no deben inventarse y algunos dependen de decisiones pendientes de §21.

Principios técnicos a evaluar:
- Carga aditiva/asíncrona de escenas o contenido por sectores.
- Addressables para catalogar y cargar contenido bajo demanda, si las pruebas confirman que encaja.
- LOD Groups, culling, occlusion culling y niveles de detalle de materiales.
- Mallas simplificadas y siluetas de edificios distantes.
- Instancing y batching donde reduzcan coste real sin elevar excesivamente memoria.
- Streaming de texturas y control de memoria.
- Separación entre datos persistentes del mundo y objetos visuales temporales.

No se construyen las seis ciudades completas antes de validar una sección vertical representativa.

## 5. Objetivo de calidad visual

### Vehículos

- Modelos originales ficticios y proporciones fieles a la Biblia.
- Materiales PBR para pintura, metal, cristal, goma, plásticos y superficies interiores.
- Mapas normales y de rugosidad/especularidad donde aporten detalle visible.
- Reflejos de entorno mediante probes y técnicas compatibles con el perfil.
- LODs para carrocería, ruedas, interior y piezas pequeñas.
- Faros, pilotos, frenos y luces auxiliares con iluminación y postprocesado medidos.
- Daños y deformaciones solo según el diseño aprobado en la Biblia; no inventar una profundidad de daños.

### Ciudad nocturna

- Iluminación estática horneada cuando sea viable para edificios y arquitectura fija.
- Luces dinámicas selectivas para faros, tráfico y elementos importantes.
- Materiales de asfalto con variación, marcas viales, desgaste, charcos y respuesta especular.
- Reflejos de alta calidad solo en perfiles que los soporten; fallback con reflection probes, cubemaps o materiales simplificados.
- Niebla y atmósfera con técnicas de coste medido.
- Postprocesado moderado, sin depender de filtros que oculten detalles o reduzcan legibilidad.

### Lluvia y clima

- Lluvia con partículas y efectos de pantalla escalables.
- Superficies mojadas y charcos mediante materiales/shaders optimizados.
- Reflejos de lluvia opcionales según GPU y presupuesto.
- No usar simulación física de miles de gotas ni efectos volumétricos costosos como requisito global.

## 6. Perfiles gráficos

Los nombres son categorías de calidad, no promesas de FPS ni especificaciones finales.

| Perfil | Intención |
|---|---|
| Bajo | Prioriza estabilidad, memoria y temperatura; reduce sombras, reflejos y efectos |
| Medio | Equilibrio de calidad y rendimiento para hardware intermedio |
| Alto | Más resolución, sombras y efectos cuando el dispositivo lo permita |
| Ultra | Máxima calidad disponible en hardware Android potente, siempre sujeta a pruebas térmicas y sostenidas |

Cada perfil debe controlar de forma coherente resolución interna, sombras, distancia de dibujado, LOD, densidad visual, reflejos, postprocesado, partículas y calidad de materiales.

No fijar FPS objetivo, resolución mínima, memoria mínima ni lista final de dispositivos hasta medir una escena representativa en teléfonos reales.

## 7. Rendimiento Android

- Medir CPU, GPU, memoria RAM, ancho de banda, tamaño de contenido, carga de escenas y temperatura.
- Controlar overdraw, draw calls, cantidad de cámaras y transparencias.
- Evitar luces dinámicas numerosas y sombras dinámicas de gran alcance.
- Usar SRP Batcher y batching/instancing cuando sean beneficiosos según el perfil.
- Probar Vulkan y OpenGL ES de acuerdo con compatibilidad real de dispositivos; no fijar una API gráfica mínima antes de pruebas.
- Observar rendimiento sostenido y thermal throttling, no solo FPS durante unos segundos.
- La especificación mínima final de Android continúa pendiente según §21.

El Xiaomi Mi 10T Pro con Snapdragon 865 puede servir como uno de los dispositivos de referencia iniciales indicado por el responsable del proyecto, pero no debe convertirse por sí solo en el mínimo oficial.

## 8. Prototipo vertical obligatorio antes de escalar

Primera escena técnica propuesta, no contenido canónico:
1. Un tramo corto de calle nocturna.
2. Un vehículo ficticio de prueba con carrocería, cristales, neumáticos y luces.
3. Asfalto seco y mojado.
4. Faros, iluminación urbana y sombras.
5. Reflejos con fallback para GPU menos capaz.
6. Lluvia escalable.
7. Cámara de conducción y controles táctiles provisionales.
8. Telemetría de CPU, GPU, memoria, FPS y temperatura.

Criterio de salida: la escena debe mostrar el aspecto visual objetivo y mantener estabilidad térmica en los dispositivos de prueba antes de ampliar contenido. Los valores concretos se registrarán como mediciones, no se inventarán por adelantado.

## 9. Orden de trabajo

1. Verificar disponibilidad, instalación y compatibilidad de Unity 6.7 LTS y módulos Android en el entorno real de desarrollo.
2. Crear proyecto URP mínimo, sin importar assets comerciales ni copiar IP.
3. Construir la escena vertical y medirla.
4. Validar calidad visual y escalado de perfiles.
5. Definir el sistema de streaming de sectores.
6. Integrar progresivamente C++20 mediante adaptadores C#.
7. Conectar SYS-07 a almacenamiento durable Android.
8. Completar sistemas de conducción, tráfico y policía.
9. Expandir el mundo de seis ciudades y la campaña conforme a la Biblia.

## 10. Límites y estado

- [APROBADO] Unity 6.7 LTS + URP como dirección principal Android.
- [APROBADO] UE5 pausado como alternativa futura, sin borrar sus avances.
- [APROBADO] Mantener C++20 portable separado del motor.
- [PENDIENTE] Crear proyecto Unity y fijar paquetes.
- [PENDIENTE] Escena vertical, mediciones y pruebas físicas.
- [PENDIENTE] Adaptadores C#/C++, plugin nativo y almacenamiento durable.
- [PENDIENTE] Presupuestos de rendimiento, FPS, memoria y dispositivos mínimos.
- [PENDIENTE] Diseño de streaming final.
- Las 16 decisiones de la sección 21 de la Biblia siguen abiertas.
- No se ha generado APK ni se ha ejecutado una compilación Unity en esta ronda.

## 11. Regla de honestidad técnica

Documentado no significa implementado. Implementado no significa probado. Probado en C++ no significa integrado en Unity. Integrado en Unity no significa validado en Android físico. Cada etapa se registrará por separado.


## 12. Registro automático de diagnóstico y errores

### Comportamiento previsto

El primer componente de infraestructura de Unity es `NightlineLogBootstrap`, ubicado en `Unity/Assets/Scripts/Diagnostics/NightlineLogBootstrap.cs`.

- Se inicializa mediante `RuntimeInitializeOnLoadMethod(BeforeSceneLoad)`, antes de cargar la primera escena.
- Crea automáticamente un archivo de sesión en `Application.persistentDataPath/NIGHTLINE_Logs/`.
- Cada sesión tiene nombre UTC propio y se divide en partes de hasta 5 MiB.
- Captura mensajes Unity `Log`, `Warning`, `Error`, `Assert` y `Exception`, incluyendo stack trace cuando Unity lo proporciona.
- Registra inicio, pausa, reanudación, pérdida/recuperación de foco y cierre normal.
- Añade contexto técnico no personal: versión de app/Unity, plataforma, modelo de dispositivo, versión de SO, CPU, RAM, GPU y resolución.
- Escribe y vacía el buffer después de cada línea para reducir la pérdida de datos ante cierres inesperados.
- Mantiene las 10 sesiones más recientes completas; todas las partes de una sesión se conservan juntas. Esta política requiere prueba en Android.
- No transmite logs por Internet ni registra credenciales, tokens o datos de cuenta.

### Ubicación y acceso

Ruta lógica Android: `Application.persistentDataPath/NIGHTLINE_Logs/`. La ruta física depende de la instalación y del sandbox Android. El usuario deberá poder exportar/compartir los logs desde una futura pantalla de Diagnóstico dentro del juego; esa pantalla todavía no está implementada.

### Límites

- El script está añadido al repositorio como fuente Unity, pero aún no existe un proyecto Unity completo donde compilarlo.
- No se ha probado en Editor ni en Android físico.
- `Application.logMessageReceivedThreaded` captura los mensajes administrados que Unity entrega; no garantiza capturar un crash nativo de GPU/driver, cierre forzado del sistema o corte de energía. Para esos casos se necesitarán registros Android/logcat y, si se aprueba, integración adicional de crash reporting.
- La escritura inmediata reduce el riesgo, pero no puede garantizar persistencia ante toda pérdida abrupta de energía.
- El log puede contener mensajes de error con datos incluidos por otros sistemas. Los módulos no deben escribir contraseñas, tokens, claves ni datos personales.
- La limpieza/retención debe verificarse para evitar acumulación de archivos y no borrar la sesión actual.

### Pruebas obligatorias al integrar

1. Confirmar que el archivo aparece al iniciar, antes de la primera escena.
2. Generar Log, Warning, Error, Assert y Exception controlados y verificar nivel/mensaje/stack trace.
3. Forzar cierre normal y pausa/reanudación; comprobar marcadores de ciclo de vida.
4. Provocar un cierre abrupto controlado en entorno de prueba y comprobar cuánto contenido permanece.
5. Forzar rotación por tamaño y validar partes consecutivas.
6. Verificar retención, permisos, lectura y exportación desde Android.
7. Verificar que no se escriben secretos y que el sistema no bloquea el hilo principal de forma apreciable.

El registro es una herramienta de diagnóstico local, no telemetría remota.


## 13. Catálogo local y futura pantalla de Diagnóstico

Se añade `NightlineLogCatalog` como API de lectura para que una futura pantalla de Diagnóstico no dependa de detalles internos del logger.

- `GetLogDirectory()`: devuelve la ruta lógica privada de los logs.
- `GetRecentLogFiles(maximumFiles)`: enumera archivos `nightline_*.log` recientes, con límite acotado.
- `ReadLogFile(path)`: lee un archivo de log validando que permanezca dentro del directorio privado y que tenga el prefijo/extensión esperados.
- La API no comparte, exporta ni transmite archivos. La acción de compartir requerirá una integración Android específica mediante URI segura/ContentProvider o mecanismo equivalente; no se debe compartir una ruta `file://` directamente.
- La pantalla futura deberá permitir ver sesiones/partes, abrir el contenido, copiar un extracto y exportar/compartir el archivo seleccionado con consentimiento del jugador.
- La vista debe advertir que el contenido puede incluir texto técnico producido por otros módulos; los logs nunca deben contener secretos.
- No cargar automáticamente todos los logs en memoria. Leer el archivo seleccionado y considerar paginación/lectura por fragmentos si el tamaño real lo requiere.

**Estado:** catálogo y endurecimiento de retención añadidos como fuentes; sin compilación Unity, pruebas de rutas Android, UI ni exportación real.

## 14. Frontera C++/C# y guardado

- El contrato preliminar de interoperabilidad se documenta en docs/CONTRATO_INTEROP_UNITY_CPP.md; no existe aún plugin nativo ni P/Invoke.
- Los disparadores canónicos de autosave y sus condiciones se trazan en docs/SYS-07_AUTOSAVE_CONTRACT.md.
- El servicio de guardado debe tomar snapshots coherentes, conservar errores visibles y usar almacenamiento Android durable; no declarar éxito solo por completar una llamada portable a flush.
- La matriz de SYS-01 queda en docs/SYS-01_TRAZABILIDAD_CONDUCCION.md; no se inventan curvas físicas, tick rate ni cantidades de recarga ausentes de la Biblia.

## 15. Especificación de la primera escena vertical

La especificación de preproducción está en `docs/ESCENA_VERTICAL_UNITY.md`. Define una prueba técnica acotada en Vértice/LOC-MET, con vehículo ficticio temporal, materiales PBR, calle seca/mojada, faros, lluvia escalable, reflejos con fallback, perfiles Bajo/Medio/Alto/Ultra e instrumentación de CPU/GPU/memoria/temperatura/frame time.

No es una escena Unity implementada ni añade contenido narrativo. No fija escala, kilómetros, distancia de streaming, FPS objetivo ni mínimos Android. Se exige medir en hardware real antes de expandir el mundo de seis ciudades.

### Endurecimiento del diagnóstico — Ronda 13

- `NightlineLogBootstrap` limita cada registro a 64 Ki caracteres antes de escribirlo, para que una sola excepción/stack trace no supere el tamaño nominal de una parte.
- `NightlineLogCatalog` realiza una lectura realmente acotada a `maximumBytes + 1`; detecta si el archivo activo crece entre la comprobación de tamaño y la lectura.
- La lectura compartida permite inspeccionar el log activo sin desbloquear el logger.
- Sigue pendiente compilar y probar ambas fuentes en Unity Editor y Android físico.

## 16. Trazabilidad de HUD y entrada móvil

La matriz de requisitos SYS-08 se encuentra en `docs/SYS-08_HUD_INPUT_TRAZABILIDAD.md`. Desglosa las zonas HUD, minimapa, Heat, velocidad/marcha/nitro, los tres modos de dirección táctil, editor de layout, límites de accesibilidad y dependencia de SYS-07.

Esta matriz no representa prefabs, Canvas, Input Actions ni scripts Unity implementados. El soporte oficial de mando Bluetooth permanece pendiente de §21.
