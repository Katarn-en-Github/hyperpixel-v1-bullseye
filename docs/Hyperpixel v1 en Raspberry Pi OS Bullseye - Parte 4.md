
# HyperPixel v1 en Raspberry Pi OS Bullseye
## Parte 4 – Arquitectura interna y referencia técnica
### Respuesta 1

**Versión del documento:** 1.0

**Estado:** Validado en hardware real

---

# Índice

1. Introducción
2. Arquitectura general
3. Secuencia completa de arranque
4. Componentes del proyecto
5. Device Tree Overlays
6. hyperpixel-init
7. Systemd
8. config.txt
9. Mantenimiento del sistema
10. Compatibilidad con Raspberry Pi OS
11. El controlador táctil
12. Posibles mejoras futuras
13. Lecciones aprendidas
14. Créditos
15. Licencia del documento
16. Historial de cambios
17. Conclusiones finales

---

# 1. Introducción

Las tres partes anteriores mostraron cómo recuperar el funcionamiento de la HyperPixel v1 en Raspberry Pi OS Bullseye.

Esta última parte describe cómo funciona internamente el proyecto.

El objetivo es comprender la interacción entre todos los componentes involucrados para facilitar futuras tareas de mantenimiento, depuración o adaptación a versiones posteriores del sistema operativo.

---

# 2. Arquitectura general

Durante el arranque intervienen varios componentes diferentes.

Cada uno cumple una función específica.

La arquitectura completa puede representarse mediante el siguiente diagrama.

```text
                  Raspberry Pi Boot ROM
                           │
                           ▼
                     bootcode.bin
                           │
                           ▼
                      start*.elf
                           │
                           ▼
                    /boot/config.txt
                           │
           ┌───────────────┴───────────────┐
           ▼                               ▼
   vc4-fkms-v3d                     hyperpixel.dtbo
                                           │
                                           ▼
                                hyperpixel-gpio-backlight.dtbo
                                           │
                                           ▼
                                Inicialización del hardware
                                           │
                                           ▼
                               Kernel Linux + Framebuffer
                                           │
                                           ▼
                         systemd inicia hyperpixel-init
                                           │
                                           ▼
                             Configuración final del LCD
                                           │
                                           ▼
                                 Escritorio Raspberry Pi
```

Como puede observarse, la pantalla no depende de un único componente.

El correcto funcionamiento requiere que todos ellos trabajen de forma coordinada.

---

# 3. Secuencia completa de arranque

La siguiente cronología resume todo el proceso observado durante las pruebas realizadas.

## Paso 1

El firmware de Raspberry Pi lee:

```text
/boot/config.txt
```

---

## Paso 2

Se cargan los overlays especificados.

Entre ellos:

```text
dtoverlay=hyperpixel
```

y

```text
dtoverlay=hyperpixel-gpio-backlight
```

---

## Paso 3

El firmware configura:

- GPIO
- interfaz DPI
- framebuffer
- reloj de vídeo
- líneas I²C

---

## Paso 4

El kernel continúa el proceso de arranque.

---

## Paso 5

systemd comienza la inicialización de los servicios.

Entre ellos:

```text
hyperpixel-init.service
```

---

## Paso 6

Se ejecuta:

```text
/usr/bin/hyperpixel-init
```

Este programa realiza la inicialización específica del controlador de la pantalla.

---

## Paso 7

El programa finaliza.

Como el servicio utiliza:

```text
Type=oneshot
```

permanece marcado como:

```text
inactive (dead)
```

Esto es completamente normal.

---

## Paso 8

El entorno gráfico utiliza el framebuffer ya configurado.

El usuario obtiene una pantalla completamente funcional.

---

# 4. Componentes del proyecto

La instalación final está compuesta por muy pocos archivos.

Sin embargo, todos son esenciales.

| Archivo | Función |
|----------|---------|
| `/usr/bin/hyperpixel-init` | Inicialización del LCD |
| `/boot/overlays/hyperpixel.dtbo` | Configuración DPI |
| `/boot/overlays/hyperpixel-gpio-backlight.dtbo` | Retroiluminación |
| `/usr/lib/systemd/system/hyperpixel-init.service` | Ejecución automática |
| `/boot/config.txt` | Configuración del firmware |

No existe ningún componente redundante.

Eliminar cualquiera de ellos impedirá el funcionamiento correcto de la pantalla.

---

# 5. Device Tree Overlays

Los Device Tree Overlays permiten modificar la descripción del hardware sin recompilar el kernel.

En este proyecto cumplen varias funciones simultáneamente.

Entre ellas:

- habilitar la interfaz DPI;

- reservar los GPIO necesarios;

- crear el bus I²C utilizado por el controlador táctil;

- configurar la retroiluminación;

- establecer la comunicación con el controlador LCD.

---

## ¿Por qué no fue necesario recompilarlos?

Durante las pruebas se comprobó que los overlays oficiales continúan siendo compatibles con Bullseye.

Las verificaciones realizadas mediante:

```bash
file
```

y

```bash
strings
```

confirmaron que los blobs eran válidos.

No fue necesario modificar absolutamente ninguna línea de su contenido.

---

# 6. hyperpixel-init

El ejecutable:

```text
hyperpixel-init
```

constituye el corazón del proyecto.

Fue desarrollado originalmente por Pimoroni en lenguaje C.

Su responsabilidad consiste en completar la inicialización del hardware una vez que Linux ya ha arrancado.

Entre otras tareas:

- configuración del controlador LCD;

- acceso directo a registros Broadcom;

- sincronización de la interfaz DPI.

---

## ¿Por qué está escrito en C?

El programa necesita acceder directamente a registros del SoC Broadcom.

Para ello utiliza la biblioteca:

```text
libbcm2835
```

Una implementación en Python habría introducido una dependencia innecesaria y un mayor tiempo de inicialización.

---

## Compilación

El programa puede recompilarse mediante:

```bash
gcc hyperpixel-init.c \
-I/usr/local/include \
-L/usr/local/lib \
-lbcm2835 \
-o hyperpixel-init
```

No fueron necesarias modificaciones adicionales en el código fuente.

---

# 7. systemd

El servicio utilizado por HyperPixel es extremadamente sencillo.

Su contenido es similar al siguiente.

```ini
[Unit]
Description=Hyperpixel LCD Display Initialization

[Service]
Type=oneshot
ExecStart=/usr/bin/hyperpixel-init

[Install]
WantedBy=multi-user.target
```

Su única función consiste en ejecutar `hyperpixel-init` durante el arranque.

Una vez completada la inicialización, finaliza inmediatamente.

---

# 8. config.txt

El archivo:

```text
/boot/config.txt
```

es probablemente el elemento más importante de toda la instalación.

Contiene tanto la configuración del firmware como los parámetros específicos del hardware.

Durante este proyecto se determinó que los elementos imprescindibles son:

```text
dtoverlay=vc4-fkms-v3d

dtoverlay=hyperpixel

dtoverlay=hyperpixel-gpio-backlight

framebuffer_width=800
framebuffer_height=480

display_default_lcd=1

enable_dpi_lcd=1

dpi_group=2
dpi_mode=87

hdmi_timings=...
```

La ausencia de cualquiera de ellos puede impedir el funcionamiento correcto del sistema.

---

# 9. Mantenimiento del sistema

Una vez completada la instalación, el sistema requiere muy poco mantenimiento.

No obstante, existen algunas recomendaciones que ayudarán a conservar la compatibilidad con futuras actualizaciones.

---

## Evitar reinstalar HyperPixel mediante setup.sh

El script oficial de Pimoroni fue diseñado para versiones antiguas de Raspberry Pi OS.

Aunque continúa siendo útil como referencia, no se recomienda ejecutarlo directamente en Bullseye.

Durante este proyecto se comprobó que resulta más seguro instalar manualmente únicamente los componentes necesarios.

---

## Conservar una copia de seguridad

Una vez verificado el correcto funcionamiento de la pantalla es recomendable guardar una copia de:

```text
/boot/config.txt
```

y de los siguientes archivos:

```text
/usr/bin/hyperpixel-init

/usr/lib/systemd/system/hyperpixel-init.service

/boot/overlays/hyperpixel.dtbo

/boot/overlays/hyperpixel-gpio-backlight.dtbo
```

En caso de una reinstalación del sistema bastará con restaurarlos sin repetir todo el proceso de compilación.

---

## Actualizaciones del sistema

Las actualizaciones normales mediante:

```bash
sudo apt update
sudo apt upgrade
```

no deberían afectar el funcionamiento de HyperPixel.

Sin embargo, si una actualización modifica el controlador gráfico (`vc4`) o el firmware de Raspberry Pi, conviene comprobar nuevamente el funcionamiento de la pantalla.

---

# 10. Compatibilidad con Raspberry Pi OS

Durante este proyecto se analizaron distintas versiones del sistema operativo.

Los resultados se resumen en la siguiente tabla.

| Sistema operativo | Estado |
|-------------------|--------|
| Raspberry Pi OS Buster | Compatible (oficial) |
| Raspberry Pi OS Bullseye | Compatible (validado en esta guía) |
| Raspberry Pi OS Bookworm | No validado |
| Raspberry Pi OS Trixie | No validado |

---

## Bullseye

Bullseye fue probado exhaustivamente durante este proyecto.

Se verificó:

- inicialización automática;
- funcionamiento del framebuffer;
- estabilidad de imagen;
- resolución nativa;
- coexistencia con otras salidas de vídeo.

Puede considerarse completamente funcional para el uso de la pantalla.

---

## Bookworm

No se realizaron pruebas completas sobre Bookworm.

Es posible que parte del procedimiento continúe siendo válido.

Sin embargo, Bookworm introduce cambios adicionales en el controlador gráfico y en el entorno Wayland, por lo que no puede garantizarse su funcionamiento sin realizar nuevas pruebas.

---

## Trixie

Durante la elaboración de esta guía no se llegó a completar una validación sobre Raspberry Pi OS Trixie.

No obstante, varios componentes continúan siendo compatibles:

- `hyperpixel-init`;
- overlays;
- servicio systemd.

La principal incógnita continúa siendo la interacción con el controlador gráfico y el soporte de FKMS en versiones futuras.

Será necesario realizar una investigación específica antes de poder afirmar que la pantalla funciona correctamente en dicha versión.

---

# 11. El controlador táctil

La pantalla HyperPixel v1 incorpora un controlador táctil independiente del sistema de vídeo.

Durante este proyecto se comprobó que:

- el hardware responde correctamente;
- el controlador I²C continúa siendo accesible;
- el controlador original fue desarrollado para Python 2;
- requiere una adaptación para sistemas actuales.

Por este motivo se decidió separar completamente ambos desarrollos.

De esta forma:

- este documento queda dedicado exclusivamente al funcionamiento de la pantalla;

- el desarrollo del controlador táctil se documentará en una guía independiente.

Esta separación facilita el mantenimiento futuro del proyecto.

---

# 12. Posibles mejoras futuras

El proyecto puede evolucionar considerablemente.

Algunas mejoras posibles son:

- reescribir completamente el controlador táctil en Python 3;

- desarrollar un controlador basado en `libinput`;

- crear un paquete `.deb` para automatizar la instalación;

- integrar el proyecto con `raspi-config`;

- validar la compatibilidad con Bookworm;

- validar la compatibilidad con Trixie;

- sustituir `hyperpixel-init` por un controlador moderno si en el futuro el kernel incorpora soporte nativo.

---

# 13. Lecciones aprendidas

Durante el desarrollo de esta guía se obtuvieron varias conclusiones importantes.

---

## La documentación antigua sigue siendo útil

Aunque el instalador oficial ya no funciona correctamente, el código fuente continúa siendo perfectamente válido.

Fue posible reutilizar prácticamente todos los componentes originales.

---

## No siempre es necesario reescribir un proyecto

En muchas ocasiones basta con comprender cómo funciona internamente.

En este caso fue suficiente con:

- recompilar un único ejecutable;

- reinstalar los overlays;

- utilizar el controlador gráfico adecuado.

---

## El diagnóstico es tan importante como la instalación

Gran parte del tiempo invertido no consistió en ejecutar comandos.

Se dedicó a comprobar hipótesis y descartar posibles causas mediante pruebas controladas.

Ese proceso permitió identificar con precisión el origen del problema.

---

## La compatibilidad puede recuperarse

Aunque HyperPixel v1 dejó de recibir mantenimiento hace varios años, fue posible devolverle funcionalidad completa en un sistema operativo moderno sin modificar el hardware.

---

# 14. Créditos

Este procedimiento se desarrolló utilizando como base el trabajo original de:

**Pimoroni Ltd.**

Repositorio oficial:

https://github.com/pimoroni/hyperpixel

El presente documento amplía dicha información con pruebas, validaciones y procedimientos específicos realizados sobre Raspberry Pi OS Bullseye.

---

# 15. Licencia del documento

Se recomienda distribuir esta guía bajo licencia:

```text
Creative Commons Attribution 4.0 International (CC BY 4.0)
```

De este modo otros usuarios podrán mejorarla y adaptarla a futuras versiones de Raspberry Pi OS.

---

# 16. Historial de cambios

## Versión 1.0

- Documentación completa de instalación.
- Compilación de `hyperpixel-init`.
- Instalación manual del servicio `systemd`.
- Instalación manual de los Device Tree Overlays.
- Validación del funcionamiento en Raspberry Pi OS Bullseye.
- Diagnóstico del controlador gráfico.
- Identificación de `vc4-fkms-v3d` como solución para HyperPixel v1.
- Separación del desarrollo del controlador táctil en un proyecto independiente.

---

# 17. Conclusiones finales

La recuperación de la HyperPixel v1 demuestra que el abandono de un proyecto no implica necesariamente que el hardware haya quedado obsoleto.

A pesar de haber sido diseñada para versiones antiguas de Raspberry Pi OS, la pantalla continúa siendo plenamente funcional cuando se comprende la interacción entre el firmware, los Device Tree Overlays, el controlador gráfico y el proceso de inicialización del sistema.

Las pruebas realizadas durante este proyecto permitieron demostrar que:

- los Device Tree Overlays originales siguen siendo válidos;

- `hyperpixel-init` continúa funcionando tras recompilarse con una versión moderna de `libbcm2835`;

- el servicio `systemd` original no requiere modificaciones;

- el cambio del controlador gráfico de KMS a FKMS constituye el elemento clave para restaurar la imagen.

Con ello se consiguió recuperar completamente el funcionamiento del vídeo de la HyperPixel v1 en Raspberry Pi OS Bullseye, dejando como único trabajo pendiente la modernización del controlador táctil.

---

**Fin del documento**
