# Revisión técnica Ronda 40 — diagnóstico nativo de GDExtension

Fecha: 2 de enero de 2027
Rama: main
Motor: Godot 4.8

## Auditoría inicial

Se verificó el estado real de R39 y sus documentos antes de continuar. La GDExtension Linux compila y enlaza, pero Godot 4.8 aborta al abrir el editor con el descriptor restaurado. El run 53237644896 terminó FAILURE en el paso de registro, con código 134; el smoke test de ciclo de vida quedó omitido.

Los logs muestran que:
- La compilación C ABI pasó.
- La compilación de GDExtension Linux pasó.
- La comprobación de símbolos pasó.
- La importación del proyecto sin descriptor pasó.
- La segunda importación/editor con la extensión presente llegó a cargar el layout y luego el proceso fue abortado por el sistema (Aborted, core dumped).
- El log de Godot no contiene una explicación de alto nivel ni un backtrace nativo; no se puede atribuir aún la causa al código de registro, al binario, a la configuración del editor o a una incompatibilidad.

## Cambio R40

Se modificó únicamente .github/workflows/gdextension-validation.yml:
- Se añade GDB a las herramientas de diagnóstico.
- El registro de la extensión se ejecuta bajo GDB en modo batch.
- Se solicita un backtrace de todos los hilos tras la ejecución.
- El log se conserva como artefacto aunque el registro falle.
- El workflow distingue el aborto SIGABRT del fallo del propio diagnóstico.

Commit: f6a8f3120706496727b74c68319812689287bdef

## Estado de validación

El cambio R40 es diagnóstico, no una corrección funcional de la extensión. No se declara GDExtension aprobada. La siguiente ejecución debe aportar un backtrace que permita localizar el origen del aborto. El smoke test solo podrá considerarse aprobado después de completar registro y ciclo de vida.

## Límites preservados

- No se modificó docs/Biblia del juego.txt.
- No se crearon ramas; el cambio se publicó en main.
- No se generó APK.
- No se declararon pruebas Android.
- No se inventaron coordenadas ni distancias regionales.
- La geometría regional continua de los ocho corredores sigue pendiente.