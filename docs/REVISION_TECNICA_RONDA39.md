# Revisión técnica Ronda 39 — banqueo vial, chevrones y detalle vehicular

Fecha: 1 de enero de 2027
Repo: Yomboti/nightline-street-pursuit
Rama: main
Godot: 4.8

## Diagnóstico GDExtension (arrastre R38)

Los runs 53239356011, 53239430833 y 53239599091 terminan en FAILURE en el paso 9, "Register restored native extension with Godot". El log muestra que el editor completa el escaneo e inicialización y luego aborta (exit 134, core dumped) sin imprimir errores de script GDScript; el smoke test de runtime nunca se ejecuta. Sí compilan la C ABI portable y la librería Linux GDExtension, y el enlace pasa sin símbolos sin resolver.

Hipótesis de trabajo (sin confirmar): la extensión se carga en un proceso editorheadless distinto al flujo de importación sin extensión, y el binario template_debug registrado puede abortar al inicializar en nivel SCENE. Esta ronda no cambia el binario C++: añade diagnóstico [NIGHTLINE][GDEXTENSION-DIAG] con status explícito para cerrar la causa en el siguiente run. No se declara la extensión validada.

## Trabajo R39

### Mapa — peralte y chevrones
- game/scripts/world/physical_corridor.gd: nuevo banking_per_meter (-0.12..0.12) que levanta el ribbon según la curvatura local firmada, con pendiente limitada a ±0.35; nuevos chevrons_enabled, chevron_color y chevron_spacing que generan RoadChevrons_CurveWarning. get_build_stats() expone banking_per_meter, max_abs_curvature, banked_max_curvature y chevrons_enabled.
- game/scripts/world/city_sector.gd: Sierra Norte y Valle del Desierto con peralte 0.045 y chevrones; Distrito Industrial con chevrones; demás ciudades peralte 0.02 sin chevrones. Perfiles locales por sector; no hay coordenadas ni distancias globales nuevas ni corredores regionales continuos todavía.

### Vehículos
- game/scripts/content/vehicle_visual_factory.gd: 5 spokes por rueda (Spokes_*) en CAR-01..CAR-04, escapes dobles ExhaustTip_*, placa trasera ficticia sin marcas (Plate_Rear_Fictional), marcadores laterales ámbar, y correa de remolque roja en CAR-03. Se conservan nombres ficticios, proporciones y wheel_radius de R38.

### QA
- game/tests/world_stream_smoke.gd: exige ≥32 detalles por vehículo e incluye QA-BANKED (curva con peralte 0.08: chevrones presentes y curvatura > 0.001) y QA-FLAT (recta sin peralte ni chevrones ni curvatura).
- Godot validation 53241198573: SUCCESS tras corregir el nombre de spokes (Spokes_R_F) y la asercion de WheelSet. Visual capture 53241198503: SUCCESS con PNG inspeccionado (artefacto 18443135977). GDExtension 53241198576: FAILURE paso 9, aborto exit 134 con marcador DIAG de inicio presente; no validada.

## Límites
- Los ocho corredores regionales como geometría continua siguen pendientes; el peralte/chevrones se prueban en corredores locales QA y en sectores urbanos.
- GDExtension sigue sin validar. Sin prueba física en Xiaomi Mi 10T Pro; los tiempos Linux no son rendimiento Android.
- No se modificó docs/Biblia del juego.txt; no se generó APK de distribución.
