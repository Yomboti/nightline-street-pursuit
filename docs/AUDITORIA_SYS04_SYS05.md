# Auditoría de continuidad — SYS-04 y SYS-05

**Fecha:** 1 de enero de 2027  
**Rama:** main  
**Fuente examinada:** `docs/Biblia del juego.txt`, SHA `6fb2845be8a4db648c48ff0fc9c78dcb6dbcb368`  
**Estado:** auditoría documental; no se modifica el canon ni se implementa lógica de tuning/garaje.

## 1. SYS-04 — Tuning mecánico y visual

La Biblia define diez categorías mecánicas: Motor, Admisión/Turbo, Escape, Transmisión, Suspensión, Frenos, Neumáticos, Diferencial, Reducción de peso y Sistema de Nitro. El tuning tiene niveles 1–4 según el techo IC del coche; los ajustes finos se desbloquean desde nivel 2. Las piezas son reversibles y las configuraciones guardadas se llaman:

- Calle
- Drift
- Agarre
- Recta

La sección visual incluye pintura, vinilos originales, carrocería, alerones, capós, altura visual ligada a suspensión, llantas, faros/tintado, cristales, matrículas ficticias editables, interior y efectos discretos. Se establecen límites artísticos para CAR-08 Belluno Corsa y CAR-09 Blackline Vector.

## 2. SYS-05 — Garaje

La Biblia exige comprar, vender al 55 % del valor invertido total, comparar IC/barras 1–100/tracción, prueba libre de 60 segundos antes de comprar, cambiar vehículo activo, inspección exterior/interior con cámara orbital táctil y reparación. Cada coche admite hasta tres configuraciones guardadas llamadas:

- Carrera
- Drift
- Persecución

La reparación es gratuita automáticamente al entrar en taller seguro tras eventos de historia; en mundo abierto tiene coste cosmético mínimo de 0–350 CR. El garaje admite 27+ plazas sin gemas por espacio.

## 3. Incompatibilidad que debe permanecer abierta

SYS-04 y SYS-05 describen dos vocabularios diferentes para los perfiles/configuraciones guardadas:

| Fuente | Nombres |
|---|---|
| SYS-04 — Tuning | Calle / Drift / Agarre / Recta (4) |
| SYS-05 — Garaje | Carrera / Drift / Persecución (3) |

No son equivalentes por inferencia: tienen diferente cantidad y semántica. No fusionarlos, renombrarlos, convertir uno en otro ni decidir si son presets, slots o categorías hasta que el responsable aclare el diseño. El comportamiento de persistencia y la relación entre ambos sistemas queda sin implementar.

## 4. Propuesta técnica segura mientras se aclara

- Mantener separados los datos de piezas instaladas, ajustes finos desbloqueados y configuraciones guardadas.
- No codificar un número fijo común de presets en SYS-04/SYS-05.
- Preparar interfaces que no impongan nombres ni cantidades hasta resolver la relación.
- Conservar las categorías y nombres literales de la Biblia en cualquier UI o documentación.
- Registrar la aclaración como una decisión explícita; no alterar la Biblia por iniciativa técnica.

## 5. Próximo paso

Continuar en paralelo con infraestructura que no dependa de esta ambigüedad (diagnóstico, almacenamiento, arquitectura de escena y validación). Antes de implementar el guardado de presets o la UI final del tuning/garaje, obtener una decisión expresa sobre la relación entre los cuatro ajustes SYS-04 y las tres configuraciones SYS-05.
