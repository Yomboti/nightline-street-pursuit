# Revisión técnica — Ronda 25

**Fecha:** 1 de enero de 2027  
**Rama:** `main`  
**Motor:** Godot 4.8, Mobile/Vulkan  
**Fuente canónica:** `docs/Biblia del juego.txt` (sin modificaciones; SHA conocido: `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`).

## Resumen

Ronda 25 abre un frente paralelo de evidencia visual auténtica del prototipo ejecutable, sin confundir referencias artísticas con capturas del juego. También se vuelve a comprobar la integración nativa pendiente.

## Estado visual comprobado en el código

La escena actual `game/scenes/main.tscn` y sus scripts contienen:

- Escena nocturna con niebla, ambiente violeta/azul y carretera oscura.
- Sectores de 64 m, carretera de 8 m, aceras laterales, edificios MultiMesh, ventanas emisivas azul/cian, farolas cálidas y marcas de carril.
- Cámara de seguimiento, coche provisional con carrocería rosa, cabina oscura, ruedas, faros y HUD de velocidad/controles táctiles.
- Cuatro vehículos de tráfico ambiental provisionales.
- El streaming mantiene seis sectores en su ventana activa y libera los que quedan fuera.

Esto describe la implementación actual del prototipo; no representa las seis ciudades completas ni arte final, y no valida rendimiento Android.

## Captura visual automatizada

- Añadido `.github/workflows/godot-visual-capture.yml`.
- El workflow prepara una copia aislada del proyecto, retira únicamente el descriptor GDExtension de esa copia de captura, inicia Godot 4.8 con Xvfb y Vulkan Mesa/Lavapipe, graba una secuencia breve y extrae un PNG.
- Artefacto esperado: `nightline-current-visual-capture`, con PNG, vídeo OGV y log.
- Commit de creación: `550877d18e43cd2342531215d5b1a5cfdd0df3dc`.
- Primera ejecución #1 `53214569719`: falló en preparación porque la ruta fija del ICD Lavapipe no existía; no llegó a renderizar ni produjo PNG. Corregido en commit `dd0470cda569aa0d9bf4cbefcc799df7035158bb` para descubrir el ICD dinámicamente. Segunda ejecución #2 `53214646877`: Godot sí renderizó 90 frames a 30 FPS en Vulkan/Lavapipe y produjo `project/nightline-current.ogv`, pero FFmpeg buscó el vídeo en el directorio de trabajo equivocado y el paso falló. Corregido en commit `8c10f20dad8a061f73cb5ae06aa09fcd0d325686`; tercera ejecución #3 `53214780589` en curso. Aún no hay PNG verificado.
- La captura se hace desde el proyecto Godot real en CI; no genera APK ni cambia el proyecto del juego.

## CI y GDExtension

- Core C++ run `53213817066` (#41): **SUCCESS**, build completo y CTest.
- GDExtension run `53213817121` (#11): compiló la biblioteca, pero falló en el paso de importación del editor. El log muestra que el proceso Godot abortó con código 134 tras escanear el proyecto, verificar GDExtensions, importar `icon.svg` y cargar el layout del editor. No muestra una causa concluyente.
- Corregido el workflow en commit `9447e383a402efa186478efbfc94bb2d516ffbd2`: ahora importa primero con el descriptor GDExtension temporalmente desactivado y luego restaura el descriptor para probar la carga en runtime. Esto permite separar el fallo del editor de la carga nativa. Seguimiento #12 `53214677443` en curso; todavía está compilando la GDExtension.
- Run #8 `53213639231`: compilación y chequeo ELF sin símbolos sin resolver; Godot abortó durante importación headless.
- No declarar carga GDExtension aprobada ni integración SYS-02/SYS-03.

## Próximos trabajos paralelos

1. Verificar la segunda ejecución del workflow de captura; corregir problemas Xvfb/Vulkan/encoder si falla.
2. Descargar y revisar el artefacto PNG real antes de compartirlo.
3. Verificar el workflow GDExtension actualizado: importación sin extensión y carga nativa en runtime; revisar logs por separado.
4. Añadir QA de lifecycle y ABI incompatible una vez que la extensión cargue.
5. Seguir ampliando pruebas de streaming y memoria.
6. Conectar SYS-02/SYS-03 solo mediante handles opacos y después de validar GDExtension.
7. Diseñar SYS-07 C ABI desde el contrato canónico.
8. Preparar Android arm64 después de cerrar Linux y mantener pendiente la validación física.

## Límites y protección del canon

- No modificar `docs/Biblia del juego.txt` ni resolver decisiones abiertas de §21 por suposición.
- No convertir el prototipo procedural en sustituto de las seis ciudades canónicas.
- No declarar la conducción ni el tráfico provisional como SYS-01/SYS-02 completos.
- No generar APK de distribución. La firma permanente sigue bloqueada hasta inspeccionar el certificado del APK instalado.
