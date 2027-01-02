# Atlas geográfico maestro R50 — NIGHTLINE: STREET PURSUIT

**Fecha:** 2 de enero de 2027  
**Rama:** `main`  
**Motor de destino:** Godot 4.8 / Mobile-Vulkan  
**Autoridad narrativa:** `docs/Biblia del juego.txt` (sin modificar)

## Relación con el atlas aprobado

Este documento desarrolla el Atlas Maestro existente; no lo sustituye ni cambia la topología. Se conservan Metrópolis central, Costa Azul al oeste, Distrito Industrial al suroeste, Sierra Norte al norte, Valle del Desierto al este y Ciudad Antigua al sureste. Se conservan exactamente las ocho conexiones RTE-01..RTE-08 y los nombres de ruta principal/alternativa del Volumen 6.

## Escala de trabajo

Se define un marco rectangular de **13,5 × 11,5 km = 155,25 km²**, dentro del objetivo aprobado de 120–180 km². Es una envolvente de diseño, no una medición topográfica ni una promesa de que toda la superficie tendrá densidad urbana uniforme. La distribución debe validarse con streaming, contenido, tiempos de viaje y rendimiento en Android.

## Archivos de mapa

- `docs/ATLAS_GEOGRAFICO_R50.svg`: mapa regional con las seis ciudades, los ocho corredores principales y trazas alternativas.
- `docs/ATLAS_CIUDADES_R50.svg`: seis mapas urbanos esquemáticos con POI documentados.
- `game/data/world/world_geography_layout.json`: marco global, anclas de ciudad, rutas principales/alternativas y regiones de bioma.
- `game/data/world/city_district_layouts.json`: posiciones relativas de los POI de cada ciudad en su lienzo local.

## Registro de ciudad

Las coordenadas globales están en kilómetros, origen suroeste, X hacia el este e Y hacia el norte. Son anclas de layout para integrar los ocho perfiles locales; no deben interpretarse como coordenadas del mundo real.

| Ciudad | Ancla global (km) | Región |
|---|---:|---|
| Metrópolis | (6,7; 6,0) | Centro |
| Costa Azul | (2,8; 5,0) | Oeste / costa |
| Distrito Industrial | (4,2; 8,2) | Suroeste |
| Sierra Norte | (5,4; 3,4) | Norte |
| Valle del Desierto | (11,0; 4,7) | Este |
| Ciudad Antigua | (9,8; 8,8) | Sureste |

## Red de carreteras

Las rutas primarias y alternativas se han colocado en el mismo marco para que el mapa deje de ser solo un grafo abstracto. Se conservan los IDs y nombres canónicos/propuestos del atlas. Los puntos de control del mapa son alineaciones de diseño: la geometría de carretera 3D sigue residiendo en los perfiles Godot y debe transformarse y revisarse contra este marco.

| ID | Conexión | Elemento geográfico |
|---|---|---|
| RTE-01 | Metrópolis–Costa Azul | Autopista Costera y túnel marítimo Este |
| RTE-02 | Metrópolis–Distrito Industrial | Viaducto de Carga Sur / Puerto Interior |
| RTE-03 | Metrópolis–Ciudad Antigua | Corredor Sur / túnel periférico de piedra |
| RTE-04 | Metrópolis–Sierra Norte | Ascenso Norte, viaducto y segundo subtramo de túnel de roca |
| RTE-05 | Costa Azul–Distrito Industrial | Puente de la Bahía Industrial |
| RTE-06 | Distrito Industrial–Sierra Norte | Paso natural entre cantera y bosque |
| RTE-07 | Sierra Norte–Valle del Desierto | Descenso de meseta y garganta rocosa |
| RTE-08 | Valle del Desierto–Ciudad Antigua | Autopista del Cañón Sur y túnel fronterizo |

## Mapas urbanos

El atlas de ciudades ubica los POI que ya aparecen en el Atlas Maestro. Las posiciones son relativas y sirven para organizar barrios, servicios, accesos y futuras calles. No se han inventado nuevos nombres de barrios ni se han cerrado dimensiones internas. Las vías secundarias, intersecciones, aparcamientos y fachadas requieren desarrollo de geometría urbana por ciudad.

## Biomas y continuidad

Se distinguen seis familias de paisaje: urbano-neón, costa/acantilado, puerto industrial, montaña/bosque, meseta/cañón desértico y valle histórico de piedra. Las transiciones de los ocho corredores se mantienen como mezclas suaves; la distancia final de cada transición se medirá tras registrar los perfiles locales en el marco mundial.

## Estado técnico honesto

**Diseñado/documentado:** marco global de 155,25 km², anclas de seis ciudades, ocho alineaciones principales y alternativas, seis mapas urbanos esquemáticos y catálogo de POI.

**Implementado previamente en Godot:** ocho perfiles locales de carretera, terreno por perfiles, blending de biomas, generadores de carretera, puentes/túneles y colisiones parciales.

**Pendiente de integrar/probar:** transformación de perfiles locales al marco global, conexión física de extremos con los centros urbanos, segundo túnel de RTE-04, red de calles de cada ciudad, pruebas con vehículos reales, gálibos por clase de vehículo, streaming de la superficie completa y validación Android física.

No se declara todavía que el mundo abierto esté construido ni que todas las carreteras sean recorribles de extremo a extremo.

## Siguiente puerta de aceptación

1. Corregir el error de parseo R49 en `corridor_structure.gd`.
2. Añadir QA del JSON global: seis ciudades únicas, ocho enlaces coincidentes con el grafo, área dentro del rango aprobado y puntos de ruta válidos.
3. Transformar los ocho perfiles locales al marco global y validar que cada extremo coincide con su ciudad.
4. Completar RTE-04 (viaducto + túnel de roca) y comprobar gálibos/colisiones.
5. Generar sectores de terreno y calles locales, medir continuidad y validar en Godot 4.8.
6. Realizar prueba física Android antes de llamar al mapa jugable o validado.

**Biblia intacta.** No se ha iniciado build de APK.

## Anclas de relieve compartidas

Se han definido cotas de trabajo para que los extremos de corredores que llegan a una misma ciudad no queden con alturas incompatibles:

| Ciudad | Cota de diseño |
|---|---:|
| Metrópolis | 120 m |
| Costa Azul | 8 m |
| Distrito Industrial | 25 m |
| Sierra Norte | 500 m |
| Valle del Desierto | 180 m |
| Ciudad Antigua | 70 m |

Estas cotas son parámetros de relieve propuestos para el layout; no son elevaciones geográficas reales. El registro runtime de los perfiles conserva la forma local y corrige suavemente la elevación para alcanzar las cotas compartidas.
