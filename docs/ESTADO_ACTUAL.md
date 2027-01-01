# NIGHTLINE: STREET PURSUIT — Estado actual

**Corte:** 2027-01-01  
**Rama de trabajo:** `main`  
**Fuente canónica:** [Biblia del juego.txt](Biblia%20del%20juego.txt)  
**Blob SHA de la Biblia verificado en este corte:** `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`

## Dirección del proyecto

- Juego de carreras arcade nocturno, mundo abierto de seis ciudades conectadas.
- Plataforma prioritaria: Android.
- Motor objetivo: Unreal Engine 5.
- Campaña y mundo abierto diseñados para funcionar 100 % offline.
- Núcleo portable C++ como base de ingeniería, con integración posterior en UE5.
- La implementación Canvas/WebView anterior es legado/prototipo; no es el producto final.

## Estado documental

- Biblia maestra y Entregables A–J: documentados como completos en el propio documento.
- 16 decisiones de la sección 21: pendientes de aprobación; no cerrar por inferencia.
- README y registro de continuidad presentes.
- Documentos de reanudación, estado, decisiones e historial creados en esta ronda.

## Estado técnico verificable en el repositorio

**Importante:** en la inspección de `main` de este corte no se encontraron los fuentes C++ del paquete de las rondas 01/02 (`CMakeLists.txt`, `include/nightline/*`, `src/*`, `tests/*`). El registro anterior describe trabajo y pruebas comunicados en paquetes locales, pero esos paquetes no están disponibles en el entorno actual para recuperar sus fuentes. Por tanto:

- SYS-01/02/03/07/08: avances de rondas 01/02 registrados históricamente, pero fuentes no sincronizados/verificados en el árbol GitHub inspeccionado.
- No declarar esos módulos como integrados en `main` hasta importar los archivos originales y comprobarlos.
- No reconstruir ni sobrescribir código ausente basándose únicamente en resúmenes.
- No hay en este corte una compilación nueva ni pruebas ejecutadas contra `main`.

## Próximo trabajo técnico

1. Recuperar los ZIP originales de las rondas 01/02 o sus fuentes exactos.
2. Comparar cada archivo con el árbol actual y sincronizar en `main` sin perder contenido existente.
3. Repetir compilación C++20 y pruebas Debug/Release desde el contenido sincronizado.
4. Continuar SYS-07 con el modelo de progreso exacto de la Biblia y persistencia/migración.
5. Completar SYS-02/03 según sus reglas canónicas.
6. Después abrir SYS-04/05/06, extrayendo contratos exactos de la Biblia.

## Criterios de estado

- **Documentado:** aparece en la Biblia o documentos del proyecto.
- **Implementado:** existe código correspondiente en el repositorio.
- **Probado:** existe resultado reproducible de pruebas sobre ese código.
- **Integrado:** está conectado al flujo del juego/motor.
- **Pendiente:** no existe todavía o depende de decisión/prueba externa.

Nunca convertir “documentado” en “implementado” ni “compila” en “terminado”.
