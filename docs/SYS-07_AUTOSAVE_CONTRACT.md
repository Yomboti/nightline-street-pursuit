# SYS-07 — Contrato de disparadores de guardado automático

**Estado:** mapa de integración documental; aún no conectado al proyecto Godot ni a la GDExtension.
**Fuente canónica:** Biblia, SYS-07.

## Disparadores exigidos por la Biblia

La Biblia requiere guardado automático tras cada evento, compra/venta, cambio de configuración, coleccionable y salida de un taller. También requiere guardado manual en cualquier garaje seguro o menú de pausa, siempre fuera de carrera/persecución.

## Mapeo técnico propuesto

| Cambio confirmado | Solicitud al servicio | Condición |
|---|---|---|
| Evento completado y progreso aplicado | RequestAutoSave(EventCompleted) | Después de confirmar resultado, recompensas y variables |
| Compra completada | RequestAutoSave(PurchaseCompleted) | Después de confirmar propiedad y débito |
| Venta completada | RequestAutoSave(SaleCompleted) | Después de confirmar venta, devolución y actualización del coche |
| Configuración guardada/cambiada | RequestAutoSave(ConfigurationChanged) | Después de persistir la configuración seleccionada |
| Coleccionable adquirido | RequestAutoSave(CollectibleAcquired) | Después de marcarlo y aplicar recompensa |
| Salida del taller | RequestAutoSave(WorkshopExited) | Al confirmar salida y estado final del coche |

Los nombres entre paréntesis son etiquetas técnicas propuestas, no IDs canónicos ni contenido narrativo.

## Reglas de integridad

- La solicitud debe tomar un snapshot coherente del estado persistente; no serializar estructuras mientras otro sistema las modifica.
- Agrupar solicitudes consecutivas solo si se garantiza que el snapshot final incluye todos los cambios anteriores. La agrupación no puede perder eventos ni recompensas.
- Un fallo de guardado debe quedar visible en logger y UI; no informar éxito ni borrar el estado pendiente.
- Mantener tres ranuras independientes y respaldo espejo de SYS-07.
- Los ajustes de accesibilidad siguen en UserSettings.sav global, separados del progreso.
- No guardar manualmente durante carrera/persecución; la UI debe bloquear esa acción y explicar la condición.
- No inventar frecuencia, debounce, reintentos ni política de cola hasta medir y probar.

## Estados que debe exponer el servicio

- Idle: no hay solicitud pendiente.
- Pending: existe al menos una solicitud.
- Writing: snapshot y escritura en curso.
- Saved: escritura validada y confirmada.
- Failed: error explícito; conserva la posibilidad de reintentar y no marca el progreso como guardado.

Los nombres son una propuesta de interfaz interna. No alteran el formato canónico del guardado.

## Pruebas de aceptación pendientes

1. Un guardado por cada clase de disparador.
2. Dos cambios consecutivos antes de escribir: el snapshot final contiene ambos.
3. Fallo de escritura: UI/log muestran fallo, sin falso éxito.
4. Cierre durante escritura: siguiente inicio recupera archivo válido o respaldo.
5. Cambio de ranura: no restaura progreso de otra ranura.
6. Migración: estado migrado se vuelve a cargar sin ejecutar migrador otra vez.
7. Guardado manual bloqueado durante carrera/persecución y permitido en garaje seguro/pausa fuera de esos estados.

No se debe declarar SYS-07 completo hasta integrar progresión/MissionDirector, storage Android durable y QA físico.
