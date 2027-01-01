# NIGHTLINE — Política de firma y actualización Android

**Estado:** diseño y auditoría; no hay todavía una clave de producción configurada ni un APK Godot de distribución.
**Motor de producción:** Godot 4.8.
**Rama:** main.

## Objetivo

Permitir instalar futuras versiones encima de la versión anterior sin desinstalar ni perder los datos locales. Android solo acepta una actualización si coinciden la identidad de paquete y el certificado de firma (o existe una cadena de rotación de claves válida). La versión nueva también debe llevar un `versionCode` superior.

## Hallazgos del repositorio

- El módulo Android Gradle heredado declara `applicationId = "com.yomboti.nightline"` y `versionCode = 1` en `app/build.gradle.kts`.
- El workflow heredado `.github/workflows/build-apk.yml` ejecuta `assembleDebug`. Ese APK usa la firma de depuración automática de Gradle; en runners hospedados la clave debug no debe considerarse estable entre ejecuciones.
- El proyecto Godot de producción está en `game/`; todavía no contiene `export_presets.cfg` y su `project.godot` no fija un identificador Android. El workflow Gradle anterior no compila el juego Godot y no debe tratarse como entrega oficial.
- No se ha verificado el certificado del APK que pudiera estar instalado en el teléfono. Por tanto, aún no se puede garantizar que una APK firmada con una clave nueva actualice esa instalación.

## Política obligatoria de publicación

1. Confirmar el certificado del APK actualmente instalado/último entregado antes de la primera actualización.
2. Conservar el identificador de paquete `com.yomboti.nightline` al migrar el proyecto Godot, salvo que una decisión explícita indique otra cosa. No publicar un paquete distinto como si fuera actualización.
3. Crear o importar una sola clave de firma de producción después de comprobar el certificado anterior. No crear una clave nueva para cada build.
4. Guardar el keystore y contraseñas fuera del repositorio. La CI los recibirá exclusivamente mediante GitHub Actions Secrets y un Environment protegido.
5. Mantener una copia de seguridad cifrada y fuera de GitHub del keystore original. Perder la clave puede impedir futuras actualizaciones.
6. Incrementar `versionCode` en cada entrega y registrar el nombre de versión.
7. Verificar cada APK con `apksigner verify --verbose --print-certs` y comparar la huella SHA-256 del certificado con la huella de referencia registrada.
8. Publicar únicamente el artefacto que haya superado compilación, verificación de firma y controles de identidad/versión.

## Secretos previstos para GitHub Actions

- `NIGHTLINE_UPLOAD_KEYSTORE_BASE64`
- `NIGHTLINE_UPLOAD_KEYSTORE_PASSWORD`
- `NIGHTLINE_UPLOAD_KEY_ALIAS`
- `NIGHTLINE_UPLOAD_KEY_PASSWORD`

No añadir valores de ejemplo que parezcan credenciales reales. No guardar keystore, contraseñas, archivos `*.jks` o `*.keystore` en el repositorio. El workflow de distribución debe requerir disparo manual y el Environment protegido `android-release`.

## Comprobación del APK existente

Antes de sustituir la instalación actual, obtener el APK exacto que está instalado o fue usado para instalarla y ejecutar:

```bash
apksigner verify --verbose --print-certs nightline-installed.apk
```

Registrar la huella SHA-256 del certificado de firmante. Si el APK no está disponible, se puede extraer del dispositivo con ADB cuando el paquete lo permita; no se debe inferir su firma por el nombre del archivo.

## Condición de bloqueo actual

- No generar ni distribuir APK de producción.
- No configurar todavía una clave de firma nueva ni cambiar el paquete.
- No prometer actualización sin desinstalar hasta comparar la firma del APK instalado con la futura firma.
- Si la versión instalada fue firmada con una clave debug efímera distinta, una APK release firmada con otra clave no podrá actualizarla directamente. En ese caso habrá que resolver una transición controlada antes de la primera instalación release.

## Próxima secuencia

1. Recuperar/inspeccionar el APK que está instalado actualmente y anotar su certificado.
2. Añadir a Godot el preset Android y fijar el identificador de paquete compatible.
3. Preparar la firma release con la misma clave verificada y secretos protegidos.
4. Probar la actualización sobre una instalación anterior de prueba, comprobando que los datos permanecen.
5. Solo después habilitar el workflow manual de distribución.
