# NIGHTLINE — Arquitectura portable del núcleo

## Objetivo

Mantener reglas críticas en C++20 portable y separar el núcleo de cualquier motor. El núcleo no depende de UObjects, GameObjects, actores, componentes, widgets, audio, renderizado, red ni APIs Android.

**Motor principal aprobado:** Unity 6.7 LTS + URP para Android.  
**Alternativa en pausa:** Unreal Engine 5.  
**Estado:** el núcleo portable existe; los adaptadores de motor todavía no están implementados.

## Módulos

| Módulo | Responsabilidad | Entrada principal | Salida |
|---|---|---|---|
| SYS-02 core/traffic | Reglas civiles de tráfico y seguridad de aparición | Estado del jugador, vía, candidatos y directivas | Decisión de spawn, señalización y cues |
| SYS-03 core/police | Heat, fase policial, enfriamiento y arresto | Visibilidad, escondite, velocidad y patrullas | Fase, permiso de taller y resultado de arresto |
| SYS-07 core/save | Serialización, validación, respaldo y migración | Estado persistente y ranura | Resultado de guardado/carga |

## Build unificado

El target raíz `core/CMakeLists.txt` añade los tres submódulos y registra sus pruebas en un solo árbol CMake. La CI configura el directorio core una vez por configuración Debug/Release, compila los tres módulos y ejecuta todos los tests con CTest.

## Adaptación prevista a Unity

1. Los componentes C# de Unity recogen el estado de la escena y lo convierten en estructuras explícitas.
2. Una capa de interoperabilidad conecta C# con el núcleo C++20. En Android se evaluará empaquetar el núcleo como plugin nativo; en Editor/otras plataformas se definirán las variantes correspondientes.
3. El núcleo devuelve decisiones y resultados sin conocer escenas, GameObjects ni APIs Unity.
4. Los adaptadores C# traducen resultados a tráfico visual, IA, HUD, audio, eventos y objetos de escena.
5. El servicio de progresión coordina los eventos persistentes y solicita SYS-07 guardar.
6. La capa de almacenamiento Unity/Android proporciona rutas y operaciones durables que el núcleo portable no puede garantizar por sí solo.

No se debe introducir dependencia de Unity en `core/` ni convertir los módulos C++ en código de gameplay acoplado al motor.

## Reglas de dependencia

- traffic y police no se llaman mutuamente.
- save no conoce escenas ni lógica de misión; recibe y devuelve estado serializable.
- IDs y parámetros canónicos proceden de la Biblia.
- Parámetros no definidos se inyectan desde adaptadores o quedan pendientes.
- El build unificado verifica compilación y tests; no representa integración Unity ni rendimiento Android.

## Estado de integración

Los tres módulos tienen pruebas C++20 independientes y también compilan bajo el target raíz. Esto no prueba coordinación en tiempo real, interoperabilidad C#/C++, presupuesto CPU/GPU, streaming del mundo abierto ni estabilidad en Android físico. Esas pruebas pertenecen a la fase de integración y perfilado en dispositivo.

La documentación anterior que nombraba adaptadores UE5 queda como historial del diseño previo; esta arquitectura engine-agnostic es la referencia vigente para nuevas integraciones.


## Contrato de interoperabilidad Unity

El diseño de la frontera C ABI, los contratos preliminares por SYS-02/03/07, reglas de memoria/errores y plan de validación están registrados en docs/CONTRATO_INTEROP_UNITY_CPP.md. Es un diseño propuesto, no un bridge implementado. No exponer STL ni excepciones C++ por P/Invoke.
