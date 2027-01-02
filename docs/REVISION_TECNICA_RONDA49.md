# Revisión técnica Ronda 49 — trazados espaciales, pendientes, peraltes y estructuras

Fecha: 2 de enero de 2027  
Rama: `main`  
Motor objetivo: Godot 4.8 / Mobile-Vulkan

## 1. Geometría espacial de los ocho corredores

- Añadido `game/scripts/world/corridor_spatial_profiles.gd`.
- Cada ruta RTE-01..RTE-08 tiene una secuencia de puntos 3D en un marco local propio, con elevación, curvas horizontales y longitudes geométricas locales.
- Los perfiles son independientes y todavía no están registrados en un marco mundial compartido. No representan coordenadas definitivas de Metrópolis, Costa Azul, Distrito Industrial, Sierra Norte, Valle del Desierto o Ciudad Antigua.
- Los trazados se conectan al generador `regional_corridor.gd` por ID. Si una escena no proporciona puntos explícitos, se cargan los puntos del perfil.

## 2. Estructuras y subtramos

- RTE-01: túnel costero, fracción local 0.34–0.46.
- RTE-02: viaducto de carga, 0.25–0.72.
- RTE-03: túnel periférico de piedra, 0.58–0.72.
- RTE-04: viaducto de ascenso, 0.48–0.61. El túnel secundario de roca sigue pendiente.
- RTE-05: puente de la bahía, 0.18–0.82.
- RTE-06: paso natural sin estructura artificial.
- RTE-07: garganta rocosa natural sin estructura artificial.
- RTE-08: túnel del cañón, 0.43–0.57.
- Los constructores reciben solo los puntos del subtramo estructural, no la ruta completa.

## 3. Colisiones y gálibo

- Puentes: tablero/parapetos y colisiones de apoyos; la superficie de carretera conserva la colisión principal.
- Túneles: paredes y cubierta con colisión. Los portales se modelan como dos jambas y un dintel, dejando libre la abertura de circulación.
- QA automatizado usa una envolvente de gálibo de 4.5 m y exige altura de túnel de al menos 4.5 m; los perfiles configurados usan 6 m.
- Este es un control geométrico de diseño, no una prueba de contacto con los modelos finales de coches ni con suspensión/colisiones en gameplay.

## 4. Pendiente y peralte

- El constructor calcula la pendiente longitudinal máxima por segmento y rechaza rutas por encima del umbral de diseño del 12%.
- El generador de carretera expone el ángulo máximo de peralte que resulta de la curvatura y del parámetro de banking.
- QA exige que el peralte calculado no exceda 20°. Estos límites son guardas técnicas provisionales y no sustituyen una revisión de conducción/ingeniería de pista.

## 5. QA y estado

- `world_stream_smoke.gd` recorre los ocho IDs, instancia el constructor regional y comprueba colisión, longitud, pendiente, peralte, tipo de estructura, subtramo y gálibo.
- La ejecución CI posterior a estos commits todavía debe inspeccionarse. Hasta ver Godot 4.8 SUCCESS, los cambios están implementados pero no validados por CI.
- No se ha hecho prueba en Android físico ni validación de vehículos finales.
- No se ha terminado el mapa mundial: las rutas son geometría local provisional, no posiciones geográficas definitivas.
- `docs/Biblia del juego.txt` permanece intacta. Sin ramas adicionales ni APK de distribución.

## Siguientes pasos

1. Verificar y corregir los resultados de CI R49.
2. Completar el subtrazado secundario del túnel de roca RTE-04.
3. Añadir pruebas de gálibo con las dimensiones reales de cada clase de vehículo y detección de contacto en el motor.
4. Añadir transición de relieve/bioma ligada a distancias acumuladas de cada perfil, no solo a fracciones metadata.
5. Resolver el marco global tras aprobación de la disposición de las seis ciudades y luego transformar los ocho trazados locales a coordenadas mundiales.
6. Revisar drenaje, radios mínimos, visibilidad y continuidad de rasante en curvas verticales.


### Addendum R49 — mediciones sobre carretera horneada y ventanas de bioma

- La pendiente máxima se mide ahora sobre las muestras horneadas de la carretera (no solo entre puntos de control). La prueba compara la longitud geométrica local con la banda provisional de cada corredor.
- Los ocho perfiles incorporan fracciones de transición de bioma; `regional_corridor.gd` las expone también como distancias acumuladas locales para enlazarlas con el streaming de terreno. La aplicación final a sectores del mundo sigue pendiente de la transformación al marco global.
- El generador expone el ángulo máximo de peralte calculado por curvatura; el QA exige <=20°. La pendiente máxima permitida por el smoke test es 12%.
- Últimos runs R49 sobre commit `2afc2df321e8d7445e0227d197e257f7206555f5`: Godot `53303066262`, GDExtension `53303066280`, captura visual `53303066261`. En la consulta, los tres estaban `queued`; no declarar validación hasta revisar los resultados.
