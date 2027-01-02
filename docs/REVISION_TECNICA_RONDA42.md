# Revisión técnica Ronda 42 — pipeline GDExtension Android ARM64

Fecha: 2 de enero de 2027  
Rama: main  
Motor: Godot 4.8  
Objetivo: preparar compilación cruzada Android ARM64 de la extensión nativa, sin generar APK.

## Auditoría previa

- La versión de godot-cpp ya fijada por el repositorio es 7d69bf214ce5f4bd2a75ce9047f606bdd536e679 y declara API Godot 4.8.
- En ese commit, tools/android.py soporta arm64, usa NDK 28.1.13356709 por defecto y Android API mínima 24.
- core/godot_extension/SConstruct enlaza las bibliotecas estáticas en build/core/{interop,police,traffic}; por eso la compilación CMake Android debe usar build/core como directorio de salida.
- El CMake del core declara bibliotecas position-independent, requisito importante para enlazarlas en una shared library.
- El descriptor game/nightline.gdextension solo contenía entradas Linux antes de esta ronda.
- El workflow de APK existente es un wrapper Android/Gradle y no compila ni demuestra por sí mismo la GDExtension Android.

## Cambios publicados

- .github/workflows/gdextension-validation.yml: nuevo job android-arm64-gdextension, independiente del job Linux.
- Instala NDK 28.1.13356709 y SCons.
- Compila nightline_interop y sus dependencias para arm64-v8a / android-24 con el CMake toolchain del NDK.
- Construye variantes template_debug y template_release mediante SCons platform=android arch=arm64.
- Comprueba que ambos artefactos ELF declaren arquitectura AArch64 y sube las bibliotecas como artefacto CI.
- game/nightline.gdextension: añadidas las claves android.debug.arm64 y android.release.arm64 que apuntan a los nombres generados por SCons.

## Commits

- 7f6013f44b1818ec55e89f4fcbca1a9a696f6576 — job CI Android ARM64.
- 345b30a7db143984055b37511730bdaa09547ea7 — entradas Android ARM64 en el descriptor.

## CI

- Run 53299363359, workflow NIGHTLINE Godot GDExtension validation, run_number 79.
- Jobs android-arm64-gdextension (165061461014) y linux-gdextension (165061461189) estaban IN_PROGRESS al último chequeo; ambos aún en el paso Set up job.
- No declarar compilación Android aprobada hasta que el job Android termine SUCCESS y se inspeccionen los pasos y el artefacto.
- Incluso si el build y el chequeo ELF pasan, eso valida compilación/arquitectura, no carga en Godot Android ni ejecución en el Xiaomi.

## Riesgos y pendientes

- Confirmar que sdkmanager instala el NDK fijado y que SCons encuentra ANDROID_HOME/ndk/28.1.13356709.
- Confirmar que CMake genera las tres bibliotecas estáticas en los directorios que SConstruct espera.
- Confirmar nombres de salida debug/release y claves del descriptor.
- Después del build: integrar la extensión en una exportación de prueba Godot Android, instalarla y ejecutar smoke test en dispositivo físico. No crear APK de distribución sin autorización.
- No modificar Biblia del juego.txt.

## Primer intento y corrección del entorno SDK

- Run 53299363359: el job Android falló en el paso Set up Android SDK, antes de instalar el NDK o compilar código.
- Logs muestran que la acción intentó instalar el paquete antiguo "tools", que el sdkmanager actual ya no encuentra. No fue un error de código C++ ni de SCons.
- Corrección publicada en fca444229b8b81b369adf88a0d5f0d366aef18a1: la acción setup-android recibe packages: '' para omitir el paquete obsoleto; la instalación explícita del NDK fijado permanece en el siguiente paso.
- La ejecución posterior que valide esta corrección todavía no se ha confirmado. El build Android continúa PENDIENTE.
- El run de GDExtension del commit descriptor 345b30a7 aún tenía los jobs Linux en curso; consultar las ejecuciones más recientes.


## Segunda corrección del SDK en runner

- La ejecución asociada al commit 345b30a7 también falló en Set up Android SDK por el mismo intento de instalar `tools`; no alcanzó el build.
- Se simplificó el job para no usar setup-android: localiza el SDK preinstalado en el runner, encuentra sdkmanager dentro de cmdline-tools y exporta ANDROID_HOME/ANDROID_SDK_ROOT. Después instala explícitamente el NDK fijado.
- Commit de corrección actual: 901b9e420324fa588429eb68d2e2d64fe2e99379.
- Al último chequeo no había aparecido una nueva ejecución de gdextension-validation.yml para este commit. El job Android permanece sin validar; no interpretar las ejecuciones anteriores como pruebas del código de compilación.


## Tercera corrección — aceptación de licencias SDK

- Run 53299523379: el paso de instalación del NDK falló después de que sdkmanager mostrara `All SDK package licenses accepted`.
- Causa del paso: el shell usa `set -o pipefail`; el proceso `yes` puede terminar con SIGPIPE cuando sdkmanager cierra stdin tras aceptar licencias, y la tubería devuelve estado no cero aunque la aceptación haya finalizado.
- Corrección en ad9aed17fb8684be285fd3cabca049fa0263b13a: desactivar pipefail solo durante `yes | sdkmanager --licenses`, restaurarlo inmediatamente y luego instalar el NDK fijado.
- Pendiente: nueva ejecución que confirme instalación NDK, build CMake/SCons y verificación ELF. Android ARM64 sigue sin validar.


## Ejecución con la tercera corrección

- Run 53299623752, commit ad9aed17fb8684be285fd3cabca049fa0263b13a.
- Jobs linux-gdextension 165062294593 y android-arm64-gdextension 165062294956 iniciados correctamente.
- Al último chequeo ambos seguían IN_PROGRESS; el job Android estaba instalando NDK/SCons. Todavía no se había iniciado la compilación CMake ni SCons.

## Incidencia C++ detectada en compilación Android y corrección

- Run 53299623752 superó localización SDK, instalación del NDK 28.1.13356709 y checkout de godot-cpp fijado. Falló al compilar `nightline_interop` para Android.
- Clang/NDK emitió `-Wreturn-type-c-linkage` como error (por `-Werror`): dos helpers internos `toPlayerFrame` y `toSpawnCandidate` devolvían structs C++ pero estaban definidos dentro del bloque `extern "C"`.
- Corrección en `core/interop/src/NightlineInterop.cpp`, commit 4992ec711a93b81f75a536a8011de29bf7b737ad: los helpers de conversión y validación de tráfico se movieron al namespace anónimo previo al bloque de ABI C. Las funciones públicas C mantienen su linkage y firmas; no se cambia el ABI.
- La siguiente ejecución de CI para ese commit debe confirmar compilación Android CMake, enlace SCons debug/release y chequeo ELF AArch64. Aún no existe validación Android aprobada.


## CI posterior a la corrección C++ — estado al 2 de enero de 2027

- Run 53299753831, Core C++ tests: SUCCESS en Debug y Release; configuración, build y pruebas de todos los módulos completadas.
- Run 53299753909, GDExtension validation: IN_PROGRESS al último chequeo. Linux job 165062708404 seguía en build portable; Android job 165062708718 seguía instalando NDK/SCons.
- La corrección C++ está integrada en el SHA 4992ec711a93b81f75a536a8011de29bf7b737ad y sus pruebas nativas portables han pasado. Aún no se ha confirmado el build Android ni el ELF AArch64.
