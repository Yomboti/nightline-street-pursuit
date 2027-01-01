# NIGHTLINE — Arquitectura portable del núcleo

## Objetivo

Mantener reglas críticas en C++20 portable y separar los adaptadores de Unreal Engine 5. El núcleo no depende de UObjects, actores, widgets, audio, renderizado, red ni APIs Android.

## Módulos

| Módulo | Responsabilidad | Entrada principal | Salida |
|---|---|---|---|
| SYS-02 core/traffic | Reglas civiles de tráfico y seguridad de aparición | Estado del jugador, vía, candidatos y directivas | Decisión de spawn, señalización y cues |
| SYS-03 core/police | Heat, fase policial, enfriamiento y arresto | Visibilidad, escondite, velocidad y patrullas | Fase, permiso de taller y resultado de arresto |
| SYS-07 core/save | Serialización, validación, respaldo y migración | Estado persistente y ranura | Resultado de guardado/carga |

## Build unificado

El target raíz core/CMakeLists.txt añade los tres submódulos y registra sus pruebas en un solo árbol CMake. La CI configura el directorio core una vez por configuración Debug/Release, compila los tres módulos y ejecuta todos los tests con CTest.

## Flujo de integración previsto

1. El adaptador UE5 recoge el estado del mundo y lo convierte en estructuras de datos simples.
2. Invoca el módulo portable con datos explícitos y delta de simulación.
3. El módulo devuelve decisiones; el adaptador las traduce a actores, animaciones, HUD, audio y eventos.
4. Progresión y eventos coordinan cambios persistentes y solicitan SYS-07 guardar mediante una interfaz de aplicación.
5. El adaptador de plataforma de SYS-07 implementa sincronización durable y rutas de almacenamiento Android.

## Reglas de dependencia

- traffic y police no se llaman mutuamente.
- save no conoce actores ni lógica de misión; recibe y devuelve estado serializable.
- IDs y parámetros canónicos proceden de la Biblia.
- Parámetros no definidos se inyectan desde adaptadores o quedan pendientes.
- El build unificado verifica compilación y tests; no representa integración UE5.

## Estado de integración

Los tres módulos tienen pruebas C++20 independientes y también compilan bajo el target raíz. Esto no prueba coordinación en tiempo real, presupuesto CPU/GPU, streaming del mundo abierto ni estabilidad en Android físico. Esas pruebas pertenecen a la fase de integración y perfilado en dispositivo.
