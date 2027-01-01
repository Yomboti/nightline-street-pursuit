# Revisión técnica — Ronda 18

**Fecha:** 1 de enero de 2027  
**Rama:** `main`  
**Motor de producción:** Godot 4.8  
**Renderizador:** Mobile/Vulkan (pendiente de validación en dispositivo físico)  
**Biblia:** `docs/Biblia del juego.txt`, SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368` — sin cambios.

## Trabajo realizado

1. Se corrigió la dirección de motor en `README.md`, `INICIO_NUEVO_CHAT.md` y `docs/ESTADO_ACTUAL.md`: Godot 4.8 queda como motor principal; Unity se conserva como histórico y UE5 sigue pausado.
2. Se añadió `game/scripts/diagnostics/nightline_session_log.gd` y se registró como Autoload `NightlineLog`.
3. El logger crea un archivo por sesión en `user://NIGHTLINE_Logs/`, registra inicio, versión de motor, plataforma, modelo del dispositivo, directorio de datos, marcas de pausa/reanudación y cierre.
4. Se conectó la escena de conducción al logger para registrar el arranque del prototipo y la inicialización de entradas.
5. El workflow `.github/workflows/godot-validation.yml` importa el proyecto y ejecuta la escena en modo headless; no genera APK automáticamente.

## Evidencia y límites

- La conducción arcade y el HUD táctil ya existían en `main`; siguen siendo una implementación provisional, no SYS-01 completo.
- CI anterior: Godot validation run `53205400692`, commit `60bea27fb291f61e059dd5112d6cce7aab352ac7`, SUCCESS en descarga de Godot 4.8, importación y arranque headless.
- CI Godot run `53206275095` (run #5), commit `5956135e789281ecf52454b7e2f84efc52c71e16`: SUCCESS. Descarga Godot 4.8, importación/validación del proyecto y arranque headless de la escena completados; artefacto de logs `18427937424` disponible hasta 31 de enero de 2027. Esto valida sintaxis/importación y arranque headless, no escritura del logger en Android físico.
- No se ha probado instalación, arranque, escritura de logs, controles, FPS, temperatura, memoria ni estabilidad en Android físico.
- El logger es local y no transmite datos. Registra el ciclo de vida y los mensajes que se envíen explícitamente mediante su API; no captura por sí solo crashes nativos ni todos los errores internos del motor.
- No se ha integrado el núcleo C++ mediante GDExtension.
- La física de conducción sigue provisional y no sustituye fuentes originales ausentes de SYS-01.
- No se modificó la Biblia. Las 16 decisiones de §21 siguen pendientes.

## Próximos trabajos

1. Confirmar CI de la integración del logger y corregir cualquier error real que aparezca.
2. Ampliar el logger con catálogo/compartición segura de registros Android y retención acotada.
3. Mejorar el vehículo 3D y sustituir el movimiento cinemático provisional por una base de física/handling verificable.
4. Añadir tráfico de prueba y geometría de ciudad modular, sin alterar el canon ni reducir las seis ciudades.
5. Definir y compilar una GDExtension Android arm64 para integrar SYS-02/SYS-03/SYS-07, respetando los contratos existentes.
6. Preparar perfiles gráficos y pruebas físicas en el Xiaomi Mi 10T Pro objetivo; Vulkan/Mobile sigue sujeto a medición.
7. Recuperar las fuentes originales SYS-01/08 antes de declarar esos sistemas integrados.

## Verificación CI posterior

- Run `53206275095`: SUCCESS; los seis pasos del job completaron correctamente, incluidos importación y lanzamiento headless.
- Artefacto de logs: `nightline-godot-validation-logs`, ID `18427937424`, 1,297 bytes, expira el 31 de enero de 2027.

## Commits de esta ronda

- README: `499c4f262a060d76e91b267502497a7b9285e06a`
- Continuidad inicial: `33bf058ee480da346303e088719149bb60b8246e`
- Estado actual: `7df51a91c038410d5027c5f932499ae263287667`
- Logger: `0a58e6a12f0a5644bce082d30c93dc6f710013da`
- Autoload: `26ee2d68bb3617575f275f9c0184e1c55051334d`
- Instrumentación de conducción: `5956135e789281ecf52454b7e2f84efc52c71e16`
