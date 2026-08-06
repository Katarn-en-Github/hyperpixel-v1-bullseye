
# HyperPixel v1 en Raspberry Pi OS Bullseye
## Parte 2 – Compilación de hyperpixel-init e instalación de los componentes del sistema

**Versión del documento:** 1.0

**Estado:** Validado en hardware real

---

# Índice

1. Introducción
2. Obtener el repositorio oficial
3. Estructura del proyecto
4. Compilación de hyperpixel-init
5. Verificación del ejecutable
6. Instalación del binario
7. Instalación del servicio systemd
8. Próximos pasos
9. Verificación de los overlays
10. Copia de seguridad de la configuración
11. Configuración del sistema gráfico
12. Configuración de HyperPixel
13. Reiniciar el sistema
14. Primera verificación
15. Verificación mediante xrandr
16. Resultado esperado

---

# 1. Introducción

En la Parte 1 se instaló correctamente la biblioteca **libbcm2835**, requisito indispensable para poder compilar el programa encargado de inicializar la pantalla.

En esta segunda parte se utilizará el repositorio oficial de Pimoroni para obtener los archivos originales del proyecto y compilar manualmente el ejecutable **hyperpixel-init**, evitando depender del instalador automático, el cual ya no funciona correctamente en Raspberry Pi OS Bullseye.

---

# 2. Obtener el repositorio oficial

Comenzar situándose en el directorio personal del usuario.

```bash
cd ~
```

Clonar el repositorio oficial.

```bash
git clone https://github.com/pimoroni/hyperpixel.git
```

Entrar al directorio creado.

```bash
cd hyperpixel
```

---

## Verificar la descarga

Comprobar que el repositorio fue descargado correctamente.

```bash
ls
```

Deberían aparecer, entre otros, los siguientes elementos:

```text
LICENSE
README.md
requirements
setup.sh
sources
```

---

# 3. Estructura del proyecto

Antes de compilar conviene conocer cómo está organizado el repositorio.

La carpeta más importante es:

```text
sources/
```

Allí se encuentran los archivos fuente utilizados por el instalador oficial.

Comprobar su contenido.

```bash
cd ~/hyperpixel/sources
```

```bash
ls
```

Deberían observarse archivos similares a los siguientes:

```text
hyperpixel-init.c
hyperpixel.dts
```

---

## hyperpixel-init.c

Este programa realiza la inicialización de la pantalla durante el arranque del sistema.

Entre sus funciones se encuentran:

- inicialización del controlador DPI;
- configuración de registros Broadcom;
- preparación del hardware antes de que Linux utilice el framebuffer.

Sin este programa la pantalla permanece completamente negra.

---

## hyperpixel.dts

Corresponde al código fuente del Device Tree Overlay.

Su función es configurar automáticamente:

- interfaz DPI;
- asignación de pines;
- bus I²C por GPIO;
- retroiluminación;
- otros parámetros específicos del hardware.

Durante esta guía no será necesario recompilar este archivo, ya que el repositorio incluye los overlays ya compilados.

---

# 4. Compilación de hyperpixel-init

Entrar al directorio donde se encuentra el código fuente.

```bash
cd ~/hyperpixel/sources
```

Compilar utilizando GCC.

```bash
gcc hyperpixel-init.c \
-I/usr/local/include \
-L/usr/local/lib \
-lbcm2835 \
-o hyperpixel-init
```

---

## ¿Por qué son necesarias esas opciones?

### -I/usr/local/include

Indica al compilador dónde se encuentra el archivo:

```text
bcm2835.h
```

instalado durante la Parte 1.

---

### -L/usr/local/lib

Indica al enlazador dónde buscar la biblioteca:

```text
libbcm2835.a
```

---

### -lbcm2835

Enlaza el ejecutable contra la biblioteca Broadcom.

---

### -o hyperpixel-init

Define el nombre del ejecutable generado.

---

## Compilación correcta

Si la compilación finaliza sin mensajes de error, el ejecutable habrá sido generado correctamente.

Verificar su existencia.

```bash
ls -l hyperpixel-init
```

Resultado esperado:

```text
-rwxr-xr-x
```

Esto indica que el archivo posee permisos de ejecución.

---

# 5. Verificación del ejecutable

Antes de instalarlo conviene comprobar que realmente fue compilado para la arquitectura correcta.

Ejecutar:

```bash
file hyperpixel-init
```

Resultado esperado:

```text
ELF 32-bit LSB executable
ARM
```

Esto confirma que el programa fue compilado para Raspberry Pi.

---

## Comprobar dependencias

Ejecutar:

```bash
ldd hyperpixel-init
```

Es posible observar únicamente dependencias del sistema, como por ejemplo:

```text
libc.so.6
```

Esto es completamente normal.

La biblioteca **libbcm2835** fue enlazada de forma estática durante la compilación y, por tanto, no aparecerá listada mediante `ldd`.

---

## Tamaño del ejecutable

Puede comprobarse mediante:

```bash
ls -lh hyperpixel-init
```

El tamaño aproximado será de unos cientos de kilobytes.

Una diferencia pequeña respecto al tamaño mostrado en esta guía no representa ningún problema.

---

# 6. Instalación del binario

Copiar el ejecutable al directorio utilizado por el sistema.

```bash
sudo cp ~/hyperpixel/sources/hyperpixel-init /usr/bin/
```

Asignar permisos de ejecución.

```bash
sudo chmod 755 /usr/bin/hyperpixel-init
```

---

## Verificar la instalación

Comprobar que el ejecutable quedó instalado correctamente.

```bash
ls -l /usr/bin/hyperpixel-init
```

Resultado esperado:

```text
-rwxr-xr-x
```

El propietario debe ser:

```text
root root
```

Esto garantiza que el servicio de systemd podrá ejecutarlo durante el proceso de arranque.

---

# 7. Instalación del servicio systemd

El repositorio incluye un servicio listo para utilizar.

Copiar el archivo correspondiente.

```bash
sudo cp \
~/hyperpixel/requirements/usr/lib/systemd/system/hyperpixel-init.service \
/usr/lib/systemd/system/
```

Recargar la configuración de systemd.

```bash
sudo systemctl daemon-reload
```

Habilitar el servicio.

```bash
sudo systemctl enable hyperpixel-init
```

La salida esperada será similar a:

```text
Created symlink ...
```

---

## Verificar el servicio

Comprobar su estado.

```bash
systemctl status hyperpixel-init
```

Es normal obtener un resultado similar a:

```text
Active: inactive (dead)
```

Esto **no indica un error**.

El servicio está configurado como:

```text
Type=oneshot
```

Es decir, se ejecuta una única vez durante el arranque, realiza la inicialización del hardware y finaliza inmediatamente.

Por ello, después del arranque siempre aparecerá como inactivo.

Este comportamiento es completamente esperado.

---

# 8. Instalación de los Device Tree Overlays

Además del programa `hyperpixel-init`, el funcionamiento de la pantalla depende de dos Device Tree Overlays incluidos en el repositorio oficial.

Los archivos son:

```text
hyperpixel.dtbo
hyperpixel-gpio-backlight.dtbo
```

Estos overlays describen al kernel cómo configurar el hardware necesario para la pantalla.

---

## Verificar su existencia

Ejecutar:

```bash
ls -l ~/hyperpixel/requirements/boot/overlays
```

Resultado esperado:

```text
hyperpixel.dtbo
hyperpixel-gpio-backlight.dtbo
```

---

## Copiar los overlays

Instalarlos en el directorio utilizado por el firmware de Raspberry Pi.

```bash
sudo cp \
~/hyperpixel/requirements/boot/overlays/*.dtbo \
/boot/overlays/
```

---

## Verificar la instalación

```bash
ls /boot/overlays | grep hyperpixel
```

Resultado esperado:

```text
hyperpixel.dtbo
hyperpixel-gpio-backlight.dtbo
```

Es posible que también aparezcan otros overlays correspondientes a modelos recientes de HyperPixel, como:

```text
vc4-kms-dpi-hyperpixel2r.dtbo
vc4-kms-dpi-hyperpixel4.dtbo
vc4-kms-dpi-hyperpixel4sq.dtbo
```

Estos pertenecen a pantallas más modernas y **no deben utilizarse con la HyperPixel v1**.

---

# 9. Verificación de los overlays

Antes de modificar el sistema es recomendable comprobar que los archivos copiados no están dañados.

Ejecutar:

```bash
file /boot/overlays/hyperpixel.dtbo
```

Resultado esperado:

```text
Device Tree Blob version 17
```

---

## Comprobar el contenido

Puede inspeccionarse mediante:

```bash
strings /boot/overlays/hyperpixel.dtbo
```

Entre otros elementos deberían aparecer referencias similares a:

```text
brcm,bcm2835
brcm,bcm2836
dpi18_pins
i2c@0
i2c-gpio
```

Esto confirma que el overlay contiene la configuración específica para la interfaz DPI y el bus I²C utilizado por la HyperPixel.

---

# 10. Copia de seguridad de la configuración

Antes de modificar cualquier parámetro del sistema es recomendable conservar una copia del archivo original.

Crear el respaldo mediante:

```bash
sudo cp /boot/config.txt /boot/config.txt.original
```

Comprobar que la copia fue creada correctamente.

```bash
ls -l /boot/config.txt*
```

---

# 11. Configuración del sistema gráfico

Bullseye utiliza por defecto el controlador:

```text
dtoverlay=vc4-kms-v3d
```

Este controlador implementa el modo gráfico KMS (Kernel Mode Setting).

Durante las pruebas realizadas se comprobó que la HyperPixel v1 **no inicializa correctamente utilizando KMS**.

En consecuencia, la pantalla permanece completamente negra.

La solución consiste en utilizar el controlador FKMS (Fake KMS), que mantiene compatibilidad con hardware anterior.

---

## Sustituir KMS por FKMS

Editar el archivo de configuración.

```bash
sudo nano /boot/config.txt
```

Localizar la línea:

```text
dtoverlay=vc4-kms-v3d
```

y reemplazarla por:

```text
dtoverlay=vc4-fkms-v3d
```

No deben coexistir ambas líneas.

---

# 12. Configuración de HyperPixel

Añadir al final del archivo `/boot/config.txt` el siguiente bloque.

```text
# HyperPixel LCD Settings

dtoverlay=hyperpixel

overscan_left=0
overscan_right=0
overscan_top=0
overscan_bottom=0

framebuffer_width=800
framebuffer_height=480

enable_dpi_lcd=1
display_default_lcd=1

dpi_group=2
dpi_mode=87

dpi_output_format=0x6f016

display_rotate=2

hdmi_timings=800 0 50 20 50 480 1 3 2 3 0 0 0 60 0 32000000 6

dtoverlay=hyperpixel-gpio-backlight
```

Este bloque configura completamente la interfaz DPI utilizada por la pantalla.

---

## ¿Qué hace esta configuración?

Los parámetros anteriores realizan las siguientes funciones:

- habilitan la interfaz DPI;
- establecen la resolución nativa de 800×480;
- configuran los tiempos de sincronismo;
- activan la retroiluminación mediante GPIO;
- indican que la pantalla será el framebuffer principal.

No es recomendable modificar estos valores salvo que se conozca exactamente su función.

---

# 13. Reiniciar el sistema

Una vez completada la configuración reiniciar Raspberry Pi.

```bash
sudo reboot
```

Durante el arranque el servicio `hyperpixel-init` será ejecutado automáticamente y la pantalla debería inicializarse.

---

# 14. Primera verificación

Tras reiniciar pueden comprobarse varios aspectos.

## Resolución

La imagen debe ocupar toda la pantalla.

No deben existir:

- bordes negros;
- desplazamientos;
- zonas fuera de la pantalla.

---

## Estabilidad

La imagen debe permanecer completamente estable.

No debe observarse:

- parpadeo;
- pérdida de sincronismo;
- líneas horizontales.

---

## Orientación

En esta guía se utiliza:

```text
display_rotate=2
```

que corresponde a una rotación de 180 grados.

Esta orientación coincide con la utilizada durante las pruebas realizadas y permite montar la pantalla en la posición habitual.

---

# 15. Verificación mediante xrandr

Con el entorno gráfico iniciado ejecutar:

```bash
DISPLAY=:0 xrandr
```

Durante las pruebas se obtuvo una salida similar a:

```text
DSI-1 connected primary 800x480

Composite-1 connected 720x480
```

Conectado mediante VNC, la resolución total del escritorio fue:

```text
1520 x 480
```

Esto indica que Raspberry Pi está utilizando la HyperPixel como pantalla principal y mantiene simultáneamente una segunda salida de vídeo compuesta.

---

# 16. Resultado esperado

Si todos los pasos anteriores se realizaron correctamente, la HyperPixel debería mostrar:

- escritorio completo;
- resolución 800×480;
- imagen estable;
- retroiluminación funcionando;
- inicialización automática en cada arranque.

En este punto puede considerarse recuperado el funcionamiento de la pantalla en Raspberry Pi OS Bullseye.

---

# Conclusión de la Parte 2

Al finalizar esta segunda etapa se habrá conseguido:

- Compilar correctamente `hyperpixel-init`.
- Instalar el ejecutable en el sistema.
- Configurar el servicio `systemd`.
- Instalar los Device Tree Overlays oficiales.
- Configurar `config.txt`.
- Sustituir KMS por FKMS.
- Obtener imagen estable en la HyperPixel v1.

La pantalla queda completamente operativa desde el punto de vista del vídeo.

El único componente pendiente es el controlador táctil, desarrollado originalmente para Python 2, cuya adaptación y reescritura se documentará en un documento independiente.
