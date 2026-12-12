# LYRO OS — estado real del proyecto

**Fecha de revisión:** 12 de diciembre de 2026  
**Dispositivo objetivo:** Samsung Galaxy Grand Prime **SM-G530MU**  
**Producto configurado:** `lyro_gprimeltezt-userdebug`  
**Base prevista:** LineageOS 14.1 / Android 7.1.2, ARMv7 de 32 bits.

## Matriz de estado

| Parte | Estado comprobado |
|---|---|
| Identificación del teléfono SM-G530MU | **Confirmada** |
| Perfil ARMv7 / armeabi-v7a y plataforma MSM8916 | **Configurado en el árbol de producto y comprobaciones** |
| Kernel y árbol de dispositivo | **Referenciados mediante el manifiesto; falta validación dentro de una compilación completa** |
| LYRO Home, Setup y Settings | **Código fuente integrado; compilación en una ROM todavía no demostrada** |
| Integración de SystemUI, overlays, colores y permisos | **Configuración presente y validada estáticamente** |
| Generadores de fondos y animación de arranque | **Funcionan y pasan las pruebas automáticas** |
| Comprobaciones automáticas del repositorio | **Correctas** en las ejecuciones #156 y #157 del 12-12-2026 |
| Archivos propietarios específicos del teléfono | **Pendientes: no están en el repositorio** |
| Compilación completa de Android 7.1.2 | **No realizada** |
| ROM ZIP del SM-G530MU | **No existe todavía** |
| Prueba de arranque y hardware en el teléfono | **No realizada** |
| Publicación en GitHub Releases | **No hay versiones publicadas** |

## Qué se ha corregido

La validación de la animación de arranque estaba fallando porque el workflow mezclaba bloques de shell y Python. Se ha añadido `tools/validate-bootanimation.py` y se ha simplificado el paso de CI para validar por separado:

- La animación estándar de 240×533.
- La animación específica del Grand Prime de 270×480.
- El encabezado `desc.txt`, la secuencia completa de 24 fotogramas, la integridad ZIP, las dimensiones PNG y la compresión sin pérdida de los fotogramas.

Las ejecuciones #156 y #157 de **LYRO AOSP validation** finalizaron correctamente. Comprueban scripts, recursos XML, fondos, animación y registro de los componentes. **No descargan ni compilan el código completo de Android.**

## Bloqueos reales para obtener la ROM

### 1. Firmware propietario compatible

El árbol de compilación exige estas tres capas, que no están presentes en este repositorio:

- `vendor/samsung/gprimeltezt/gprimeltezt-vendor.mk`
- `vendor/samsung/gprimelte-common/gprimelte-common-vendor.mk`
- `vendor/samsung/msm8916-common/msm8916-common-vendor.mk`

Deben proceder del SM-G530MU exacto o de un firmware de origen cuya compatibilidad con ese modelo se haya verificado. El proyecto no inventa ni mezcla archivos de otros Grand Prime. Sin esas capas, el script de compilación se detiene intencionadamente.

### 2. Constructor Android disponible

El workflow manual de la ROM necesita un runner Linux x86_64 propio con la etiqueta `lyro-g530mu-builder`, JDK 8, `repo` y una copia persistente del árbol LineageOS. En la última ejecución disponible, el trabajo de compilación quedó **omitido porque no había un runner asignado con esa etiqueta**. El trabajo automático que sí terminó solo validó la configuración.

### 3. Arranque físico

Aunque una futura compilación terminase, aún habría que arrancarla y probar pantalla, táctil, Wi-Fi, Bluetooth, red móvil, llamadas, audio, cámaras, sensores, carga y suspensión en el SM-G530MU real. Hasta entonces no se debe presentar la ROM como probada ni como compatible para instalar.

## Conclusión

LYRO tiene una base de sistema Android personalizada en código: producto, launcher, configuración, overlays, recursos y herramientas de compilación. **Todavía no es una ROM completa descargable.** Los dos bloqueos materiales son los archivos propietarios correctos y un constructor Android compatible; después de compilar seguirá pendiente la prueba física.

Android 7.1.2 es una plataforma antigua y sin el nivel de actualizaciones de seguridad de Android moderno. Esta portabilidad debe considerarse experimental, no un sistema seguro para uso diario.
