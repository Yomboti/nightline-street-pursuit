# Revisión técnica — Ronda 26

**Fecha:** 1 de enero de 2027  
**Rama:** `main`  
**Motor:** Godot 4.8, Mobile/Vulkan  
**Canon:** `docs/Biblia del juego.txt` intacta.

## Resultado visual confirmado

- Workflow: [Visual Capture #3](https://github.com/Yomboti/nightline-street-pursuit/actions/runs/53214780589).
- Resultado: **SUCCESS**.
- Artefacto: `nightline-current-visual-capture`, ID `18431627801`, 613,294 bytes, disponible hasta 2027-01-31 23:15 UTC.
- Contiene `project/nightline-current.png` (1920×1080), `project/nightline-current.ogv` y `capture.log`.
- PNG extraído y abierto para inspección. Es una captura auténtica del juego ejecutado desde el repositorio en Godot 4.8.
- Log: Vulkan 1.4.318, renderer Forward Mobile, dispositivo software `llvmpipe (LLVM 20.1.0, 256 bits)`; Movie Maker grabó 90 frames a 30 FPS. GPU render reportado por software: media 67.72 ms/frame. **No usar este dato como rendimiento de Android ni como benchmark de hardware**, porque el renderer fue llvmpipe.
- Imagen: vista trasera del coche rosa provisional, vehículo ambiental en primer plano, carretera, edificios oscuros con ventanas azules, farolas cálidas y controles táctiles.
- Esto verifica el estado visual del prototipo, no las seis ciudades terminadas ni el arte final.

## GDExtension / núcleo

- Core C++ run `53213817066` (#41): SUCCESS en Debug/Release y CTest.
- GDExtension run #11 `53213817121`: compiló el target, pero Godot abortó en la importación headless con código 134.
- Seguimiento #12 `53214677443`: a la última consulta seguía en el paso Build Linux GDExtension; importación separada y runtime smoke aún no habían comenzado. No declarar carga aprobada.
- Mantener análisis de la causa del aborto separado de la compilación C++ y de la carga runtime.

## Trabajo paralelo siguiente

1. Esperar resultado #12; si el build termina, revisar importación limpia sin descriptor y carga en runtime por separado.
2. Conservar el workflow visual y añadir, en la siguiente mejora, capturas de movimiento o varios puntos de la grabación, sin simular contenido que el juego no tenga.
3. Añadir QA de lifecycle y ABI incompatible cuando la carga básica pase.
4. Continuar pruebas streaming y revisar el ciclo de vida de sectores.
5. Preparar la ruta Android arm64 después de estabilizar Linux; no afirmar rendimiento móvil sin prueba física.

## Protección del proyecto

- No modificar la Biblia ni cerrar decisiones de §21 por inferencia.
- No presentar prototipos de tráfico/conducción como sistemas canónicos completos.
- No generar APK de distribución.
- Firma Android sigue bloqueada hasta inspeccionar el certificado del APK instalado.


## Ampliación QA GDExtension (commit `34da45c5c22802a0efe66a891fdb9359575e3765`)

- `game/tests/gdextension_smoke.gd` ahora crea 64 instancias de `NightlineNativeBridge`, comprueba ABI versión 1 en cada una y libera las referencias limpiando el array.
- Workflow actualizado en commit `a3bbfc358b4a313b41a6e7d7672d5da5a6a798de` para exigir el nuevo marcador de ciclo de vida.
- Esto amplía la prueba básica de ciclo de vida RefCounted; no demuestra todavía concurrencia, handles SYS-02/SYS-03 ni integración Android.
- La ejecución que estaba compilando antes de estos commits no contiene este cambio; debe validarse en la ejecución posterior disparada por los nuevos commits.


## CI posterior a la ampliación del smoke test

- Godot validation #40, run `53215046408`: **SUCCESS**. Importación, arranque headless, aserciones de escena y QA de streaming pasan con el estado actual del proyecto. Esta suite no carga GDExtension.
- Visual Capture #4, run `53215046428`: en curso en instalación de herramientas al último chequeo.
- GDExtension #13 `53215046555` y #14 `53215054209`: en curso en preparación/checkout de dependencia al último chequeo. #14 corresponde al workflow actualizado que exige el nuevo marcador de lifecycle de 64 instancias.
- Run #12 `53214677443` seguía en el paso de build de la extensión; no marcar como éxito ni fallo mientras esté en curso.

- Workflow GDExtension actualizado para ejecutar SCons con `-j2` y evitar compilación serial innecesariamente lenta; commit `c6c690395b80242b38441424e34481a61c7978ea`. Nueva validación pendiente.

- Visual Capture #4 `53215046428`: **SUCCESS**; segunda grabación auténtica producida después de los cambios del smoke test. Artefacto #4 pendiente de inspección adicional, la primera captura #3 ya fue descargada y verificada.
- GDExtension #13 `53215046555`, #14 `53215054209` seguían compilando en el chequeo; #15 `53215139439` usa SCons `-j2` y estaba en preparación de dependencias. No hay todavía carga runtime aprobada.
