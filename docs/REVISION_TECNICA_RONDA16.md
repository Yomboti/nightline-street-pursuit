# NIGHTLINE: STREET PURSUIT — Auditoría técnica Ronda 16

**Fecha:** 1 de enero de 2027  
**Rama de documentación:** `main`  
**HEAD verificado al iniciar la auditoría:** `c71b390923dae92943cf9cba010ce3ce5777f9c1`  
**Biblia maestra:** `docs/Biblia del juego.txt` — SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368` (sin cambios)  
**Alcance:** árbol completo de `main`, ramas presentes, workflows, pruebas C++ y experimento Godot.

## 1. Estado real del repositorio

- Repositorio: `Yomboti/nightline-street-pursuit`.
- Rama predeterminada y de producción documental: `main`.
- HEAD: `c71b390923dae92943cf9cba010ce3ce5777f9c1`, mensaje `Reconcile Ronda 15 report after SYS-02 extension`.
- El commit `c71b390` solo reconcilia el informe Ronda 15: refleja correctamente que la fachada C experimental ya cubre operaciones iniciales de SYS-02 y SYS-03. No modifica el código ni la Biblia.
- Árbol recursivo de `main`: 105 entradas; no está truncado.
- Ramas observadas: `main`, `godot-proof` y `ci-diag`. No se creó ninguna rama durante esta auditoría.
- La rama `main` no tiene protección de rama habilitada en la respuesta de GitHub; los permisos del repositorio permiten push. Mantener la disciplina de revisión antes de cada escritura.

## 2. Canon y dirección técnica

- La Biblia conserva el SHA indicado arriba; no se editó.
- Siguen vigentes las seis ciudades, campaña offline, 40 eventos, 8 capítulos, 5 actos e IDs estables.
- Las 16 decisiones de §21 permanecen pendientes.
- Motor de producción aprobado: **Unity 6.7 LTS + URP**.
- Unreal Engine 5 permanece pausado, conservando sus documentos y avances.
- El núcleo C++20 continúa separado del motor.
- La prueba Godot se mantiene estrictamente experimental. Sus resultados no cambian por sí solos la decisión aprobada de Unity.

## 3. Inventario verificado de `main`

### Código presente

- `core/save/`: SaveSystem C++20, tres ranuras, CRC32, temporales, respaldos, migración y pruebas.
- `core/traffic/`: reglas portables iniciales de tráfico y pruebas.
- `core/police/`: reglas portables iniciales Heat 1–5 y pruebas.
- `core/interop/`: fachada C experimental, cabecera pública, adaptadores iniciales de SYS-02/SYS-03 y pruebas; también smoke test C11.
- `Unity/Assets/Scripts/Diagnostics/`: `NightlineLogBootstrap.cs` y `NightlineLogCatalog.cs`.
- `app/`, `index.html`: prototipo Android heredado basado en WebView/HTML.

### Ausencias confirmadas

- No existe todavía un proyecto Unity ejecutable completo: faltan, entre otros, `Packages/manifest.json`, `ProjectSettings/ProjectVersion.txt`, escenas y configuración de proyecto.
- Los dos scripts de diagnóstico Unity son fuentes añadidas, no compiladas ni probadas en Unity Editor o Android.
- No hay adaptador C# / P/Invoke, plugin Android arm64 ni integración Unity de SYS-02/03/07.
- No están presentes las fuentes históricas originales de SYS-01 VehicleCore ni SYS-08/09. Los documentos de trazabilidad/QA no las sustituyen.
- SYS-07 aún no tiene fachada C; falta diseñar transferencia completa sin truncar el estado y backend Android durable.
- SYS-02 aún necesita definir consulta/snapshots de vehículos en la frontera C sin exponer contenedores C++.
- Se mantiene la contradicción documental SYS-04/SYS-05: cuatro ajustes mecánicos frente a tres configuraciones de garaje. No se fusionan ni resuelven por suposición.

## 4. Pruebas C++ de `main`

- GitHub Actions `Core C++ tests`, run `53176928250`, workflow run #31, commit de código `1ae72483bbe9799cd57f44d31c025c1aa74bcd62`: Debug SUCCESS y Release SUCCESS.
- Ambos jobs terminaron correctamente en configuración, compilación y CTest.
- La cobertura integrada incluye SYS-02, SYS-03, SYS-07, fachada C experimental y comprobación de cabecera pública como C11.
- Esta CI acredita el núcleo portable en el runner. No acredita Unity, P/Invoke, Android NDK, APK ni ejecución en un dispositivo.
- El HEAD actual `c71b390` es posterior y documental; su diff corrige el informe de Ronda 15 sin alterar el código probado.

## 5. Auditoría de la rama experimental `godot-proof`

### Estado de rama y contenido

- HEAD: `f7300323b9a1fc8aef6e4d11536b54e2e8c0d3c6`.
- Está 12 commits por delante de `main`, sin commits exclusivos de `main` ausentes en ella en la comparación consultada.
- Añade `game/project.godot`, `game/scenes/main.tscn`, `game/scripts/main.gd`, `game/export_presets.cfg`, `GODOT_PROOF.md` y `.github/workflows/godot-android.yml`.
- Usa Godot 4.8 estable, renderer GL Compatibility, Java 17 y Android SDK.
- El workflow compila en GitHub Actions y exporta APK Android Debug sin requerir PC local ni tarjeta de pago para el runner público de GitHub Actions (sujeto a límites/cuotas de GitHub).

### Resultado de ejecuciones

- Ejecuciones Godot #1–#9: FAILURE.
- Ejecuciones #10, #11 y #12: SUCCESS.
- La #9 dejó registrados dos problemas: referencias a recursos/subrecursos en `main.tscn` y ruta de salida del APK inexistente.
- Los commits posteriores corrigieron la ruta de salida y el orden de las sub-recursos.
- Run #12: `53190116279`, commit `f730032`, todos los pasos completados: importación del proyecto, exportación APK, verificación de firma/contenido y subida de artefacto.
- APK Debug exportado: aproximadamente 53 MiB.
- El APK contiene bibliotecas `arm64-v8a` y `armeabi-v7a`; se verificó la firma Debug mediante `apksigner`.
- Artefacto `nightline-godot-proof`, ID `18420379617`, ZIP de 55,036,280 bytes, no expirado al auditar; vencimiento indicado por GitHub: 1 de abril de 2027.
- Ejecución: https://github.com/Yomboti/nightline-street-pursuit/actions/runs/53190116279
- Artefacto: https://github.com/Yomboti/nightline-street-pursuit/actions/runs/53190116279/artifacts/18420379617

### Qué demuestra y qué no

**Demostrado:** Godot 4.8 puede importar este proyecto mínimo y producir en GitHub Actions un APK Android Debug firmado y estructuralmente verificable.

**No demostrado:** instalación, arranque, estabilidad, controles táctiles, rendimiento, temperatura, memoria o jugabilidad en un teléfono real. Los logs contienen `cannot connect to daemon at tcp:5037`, consistente con que no hubo dispositivo/emulador ADB conectado al runner.

**Estado jugable del prototipo:** la escena crea una calle nocturna básica, edificios/ventanas emisivas, farolas, coche geométrico, cámara chase y HUD. El script desplaza el escenario/coche automáticamente con velocidad constante; todavía no implementa conducción del jugador, controles, tráfico, Heat, guardado, tuning, historia ni sistemas conectados a C++.

Por tanto, el resultado es una **prueba positiva de exportación en nube**, no una versión jugable del producto ni una validación de Godot como motor final.

## 6. Rama `ci-diag` y conservación de evidencias

- La rama contiene `RESULT.txt`, `diagnostico.txt`, `import.log` y `export.log` de la ejecución más reciente.
- El workflow Godot publica esos archivos con `git push -f` a `ci-diag`; cada ejecución reemplaza la evidencia anterior. Esto reduce la trazabilidad histórica y debe corregirse en el propio workflow experimental antes de depender de esa rama como archivo permanente.
- Los artefactos de Actions son la evidencia más sólida por ejecución mientras no expiren.

## 7. Próximos trabajos seguros

1. Mantener Unity 6.7 LTS + URP como dirección de producción mientras no exista aprobación expresa de cambio de motor.
2. Conservar `godot-proof` como benchmark experimental; no mezclarlo ni fusionarlo con `main` por el solo hecho de que exporte un APK.
3. Si se decide evaluar Godot en serio, la siguiente prueba debe ser instalación y arranque en Android físico, luego controles de conducción y mediciones sostenidas; distinguir siempre exportación de runtime.
4. En la ruta Unity, conseguir/crear un proyecto Unity real antes de afirmar compilación del logger o integración C#.
5. Completar el diseño de snapshots SYS-02 y DTO/transferencia SYS-07; implementar almacenamiento Android durable y pruebas de interrupción.
6. Recuperar fuentes originales SYS-01 y SYS-08/09 antes de reconstruirlos.
7. Mantener abiertas las 16 decisiones de §21 y la auditoría SYS-04/SYS-05.

## 8. Cambios de esta ronda

- Auditoría documental y verificación de ramas, árboles, workflows, commits, artefactos y fuentes.
- No se modificó la Biblia.
- No se fusionó ninguna rama.
- No se generó APK en esta sesión; se verificó el artefacto que GitHub Actions ya había generado.
- No se afirmó ninguna prueba de dispositivo que no exista.
