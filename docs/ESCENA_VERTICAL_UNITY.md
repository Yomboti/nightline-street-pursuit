# NIGHTLINE — Especificación técnica de escena vertical Unity

**Estado:** especificación de preproducción; no es una escena implementada ni un cambio de canon.  
**Motor previsto:** Unity 6.7 LTS + URP.  
**Primera zona de referencia:** Vértice, Metrópolis (LOC-MET), según la Biblia.

## 1. Objetivo

Validar la dirección visual realista, la lectura de carretera, la iluminación nocturna, el vehículo, los efectos de lluvia y el coste de renderizado en Android antes de producir las seis ciudades completas.

La escena es una prueba técnica aislada. No incorpora misiones nuevas, personajes, diálogos, carreras, eventos ni cambios de historia.

## 2. Contenido mínimo

- Un tramo acotado de calle inspirado en el entorno de Vértice, sin fijar escala canónica.
- Un vehículo ficticio temporal de prueba. No asignarle identidad ni ficha CAR canónica hasta seleccionar un coche aprobado.
- Fachadas y elementos urbanos modulares de prueba, sin inventar puntos narrativos.
- Asfalto seco y mojado como materiales comparativos.
- Marcas viales, bordillos, aceras, cristales y superficies metálicas.
- Faros delanteros, pilotos traseros e iluminación urbana.
- Lluvia y partículas configurables, con alternativa de coste reducido.
- Cámara de conducción y controles táctiles provisionales para validar encuadre y lectura.

## 3. Materiales y renderizado

- URP con materiales PBR.
- Variantes de pintura, cristal, goma, plástico, metal y asfalto.
- Mapas normales y máscaras de rugosidad donde aporten detalle medible.
- Reflejos mediante técnicas compatibles con el dispositivo; fallback con probes/cubemaps o material simplificado.
- Sombras dinámicas limitadas a elementos importantes; iluminación estática para arquitectura cuando proceda.
- Evitar depender de transparencias, luces dinámicas o postprocesado costoso para que la escena se vea bien.
- Mantener la carretera y el vehículo legibles; los reflejos no deben ocultar marcas ni obstáculos.

## 4. Variantes de prueba

| Variante | Objetivo de comparación |
|---|---|
| Calle seca, sin lluvia | Línea base de CPU/GPU y materiales |
| Calle mojada, sin lluvia activa | Coste y legibilidad de superficies mojadas |
| Mojado con lluvia reducida | Coste de partículas y respuesta visual |
| Mojado con lluvia completa | Calidad máxima candidata, sujeta a GPU y temperatura |
| Reflejos reducidos | Fallback para perfiles modestos |
| Reflejos mejorados | Evaluación en hardware capaz, no requisito universal |

No se asignan FPS objetivo ni presupuestos de memoria antes de medir.

## 5. Perfiles gráficos a validar

Los cuatro nombres de perfil son categorías de calidad ya documentadas: Bajo, Medio, Alto y Ultra. Cada uno debe cambiar de forma coherente resolución interna, sombras, LOD, distancia visual, reflejos, partículas y postprocesado.

La escena debe poder degradar efectos de forma ordenada sin perder:
- silueta y lectura del vehículo;
- visibilidad de la calzada;
- lectura de marcas y bordes;
- contraste suficiente de faros y luces;
- estabilidad térmica sostenida.

## 6. Instrumentación obligatoria

Registrar por variante y dispositivo:
- FPS y estabilidad de frame time;
- CPU y GPU frame time;
- memoria usada y picos;
- temperatura/estado térmico disponible;
- tiempos de carga y descarga;
- resolución interna y perfil activo;
- API gráfica y modelo de GPU;
- errores, warnings y excepciones del logger local.

No inferir temperatura GPU si el dispositivo/API no la expone; registrar el dato como no disponible.

## 7. Criterios de salida

La escena pasa a expansión solo cuando:
1. se ejecuta en Unity Editor sin errores;
2. se instala y ejecuta en los dispositivos de prueba;
3. los cuatro perfiles se comportan como se espera;
4. no hay fallos visuales críticos ni pérdida de lectura de carretera;
5. se registran mediciones sostenidas, no solo una captura de FPS;
6. se documentan límites, fallos y dispositivos probados.

## 8. Límites

- Esta especificación no crea todavía el proyecto Unity ni assets finales.
- No fija tamaño de mapa, kilómetros, celdas de streaming, densidad de tráfico ni distancias de carga.
- No convierte el Xiaomi Mi 10T Pro en requisito mínimo oficial.
- No altera los 16 asuntos pendientes de la sección 21.
- La escena no sustituye el mundo abierto completo de seis ciudades.
