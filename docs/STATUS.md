# LYRO OS — estado real del proyecto

**Revisado:** 12 de diciembre de 2026  
**Primer dispositivo:** Samsung Galaxy Grand Prime **SM-G530MU**  
**Codename:** `gprimeltezt`  
**Producto configurado:** `lyro_gprimeltezt-userdebug`  
**Base prevista:** LineageOS 14.1 / Android 7.1.2, ARMv7 de 32 bits.

## Estado de cada parte

| Parte | Estado comprobado |
|---|---|
| Identificación exacta SM-G530MU | **Confirmada** |
| Plataforma Qualcomm MSM8916 / ARMv7 / armeabi-v7a | **Perfil configurado y validado estáticamente** |
| Árbol de dispositivo, kernel y manifiesto | **Referenciados en el manifiesto local; falta validación con compilación completa** |
| LYRO Home, Setup y Settings | **Código integrado y compilado para Android actual y API 25** |
| Compatibilidad del código del launcher con Android 7.1 | **Compilación API 25 superada** |
| Primer arranque de LYRO | **Flujo de tres pasos implementado; navegación documentada para botones físicos** |
| Setup como APK independiente | **Guardado local de finalización implementado** |
| Ajustes de Wi-Fi, Bluetooth, pantalla, sonido, apps, batería, ubicación y accesibilidad | **Accesos a paneles reales de Android integrados** |
| Integración de overlays, colores, permisos y SystemUI | **Configuración presente y validada estáticamente** |
| Fondos y animación de arranque | **Generación y validación automáticas superadas** |
| Validación de configuración SM-G530MU | **Superada; solo valida configuración, no compila Android** |
| Archivos propietarios específicos del teléfono | **Pendientes** |
| Compilación completa de LineageOS 14.1 / Android 7.1.2 | **No realizada** |
| ROM ZIP del SM-G530MU | **No existe todavía** |
| Arranque físico y pruebas de hardware | **No realizadas** |
| Publicación en GitHub Releases | **No hay ninguna versión publicada** |

## Mejoras incorporadas

### Launcher y uso diario

- La primera configuración puede finalizar también cuando LYRO Home se instala como APK normal. Guarda el estado de LYRO en preferencias privadas y, cuando se ejecuta como aplicación privilegiada del sistema, también intenta actualizar los indicadores de provisión de Android.
- El tutorial del Grand Prime ya no promete gestos de navegación modernos que Android 7.1 no proporciona de serie. Explica los botones físicos y capacitivos del teléfono.
- La búsqueda conserva etiquetas normalizadas de las aplicaciones para no pedir a PackageManager que vuelva a resolver cada nombre al escribir cada letra.
- Los iconos de Ajustes dejan de forzar una capa de dibujo por software.
- La lista de Ajustes incorpora accesos de Accesibilidad y Ubicación.
- El launcher muestra un aviso cuando una aplicación desaparece o no puede abrirse.

### Validaciones automatizadas

- Se corrigió el bloque de validación de la animación de arranque que mezclaba shell y Python.
- Se añadió `tools/validate-bootanimation.py` para comprobar los encabezados de `desc.txt`, la secuencia de fotogramas, la integridad ZIP, las dimensiones PNG y la compresión requerida.
- Se valida la animación general de 240×533 y la del Grand Prime de 270×480.
- Se añadieron controles estáticos para las instrucciones con botones físicos, el almacenamiento local de Setup y los accesos de Accesibilidad y Ubicación.

## Validación CI observada

| Workflow | Ejecución | Resultado |
|---|---:|---|
| LYRO AOSP validation | #164 | **Correcto** |
| LYRO Grand Prime — validación de configuración | #17 | **Correcto** |
| Validate LYRO Android layer | #174 | **Correcto** |
| Publish LYRO preview workflow | #334 | **Correcto: vista previa validada; despliegue omitido porque Pages no está habilitado** |

La validación de la capa Android comprueba compilación del launcher compartido, compilación heredada contra Android 7.1 / API 25, recursos, overlays y configuración. La validación AOSP comprueba scripts, recursos, animaciones, fondos y registro del producto. **Ninguna de estas ejecuciones descarga y compila todo LineageOS ni produce una ROM instalable.**

El workflow **Build LYRO native launcher** compila un APK de prueba por separado y contiene una prueba de emulador para completar Setup, abrir Home y entrar en Ajustes. En la ejecución #47, Gradle compiló el APK y el emulador confirmó que Setup se abre, los tres pasos terminan, el estado local sobrevive al reinicio del proceso y el botón de Ajustes abre Settings. La ejecución falló después, al copiar una captura porque faltaba la carpeta de artefactos; esa carpeta ya se crea en el workflow. La repetición #48 está en marcha. El APK de depuración de #47 quedó guardado como artefacto de Actions, pero no es una ROM y requiere Android 7.1/API 25 o posterior. El teléfono de origen figura con Android 4.4.4, por lo que ese APK independiente no se puede instalar en el sistema original; solo tiene sentido para una prueba sobre Android 7.1 o posterior.

## Qué impide crear la ROM

### 1. Archivos propietarios

Faltan las tres capas de firmware propietario que exige la compilación:

- `vendor/samsung/gprimeltezt/gprimeltezt-vendor.mk`
- `vendor/samsung/gprimelte-common/gprimelte-common-vendor.mk`
- `vendor/samsung/msm8916-common/msm8916-common-vendor.mk`

Deben extraerse de un SM-G530MU o de un firmware de origen cuya compatibilidad exacta esté verificada. Las referencias upstream a otros firmwares Samsung no demuestran compatibilidad con el MU. El proyecto no inventa binarios ni mezcla variantes.

### 2. Constructor Android 7

El workflow manual necesita un servidor Linux x86_64 propio con la etiqueta `lyro-g530mu-builder`, JDK 8, `repo` y un árbol LineageOS persistente. El control de configuración puede pasar sin ese servidor; la compilación real no.

### 3. Arranque físico

Aunque una futura compilación terminase, aún faltaría probar pantalla, táctil, Wi-Fi, Bluetooth, red móvil, llamadas, audio, cámaras, sensores, carga y suspensión en el SM-G530MU exacto. No se debe publicar una imagen como compatible o probada antes de ello.

## Conclusión

LYRO tiene una capa Android personalizada con launcher, configuración inicial, hub de Ajustes, recursos, overlays y herramientas de compilación. **Todavía no existe un sistema completo compilado ni una ROM ZIP descargable.**

Android 7.1.2 es una plataforma antigua y sin el nivel de actualizaciones de seguridad de Android moderno. Esta portabilidad debe seguir considerándose experimental, no un sistema seguro para uso diario.
