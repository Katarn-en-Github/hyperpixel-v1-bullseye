# HyperPixel v1 en Raspberry Pi OS Bullseye
## Parte 1 – Preparación del sistema e instalación de libbcm2835

**Versión del documento:** 1.0

**Estado:** Validado en hardware real

**Última actualización:** Agosto 2026

---

# Índice

1. Introducción
2. Hardware utilizado
3. Software utilizado
4. El problema
5. ¿Por qué ya no funciona el instalador oficial?
6. Preparación del sistema
7. Instalación de dependencias
8. Compilación de libbcm2835
9. Verificación de la instalación
10. Solución de problemas de esta etapa

---

# 1. Introducción

La primera versión de la pantalla **Pimoroni HyperPixel Touch (800×480)** fue diseñada originalmente para Raspberry Pi utilizando la interfaz **DPI (Display Parallel Interface)**.

Durante varios años Pimoroni distribuyó un instalador automático que configuraba todos los componentes necesarios, mediante el siguiente enlace:
https://github.com/pimoroni/hyperpixel

Sin embargo, con la llegada de nuevas versiones de Raspberry Pi OS comenzaron a aparecer diversos problemas:

- repositorios eliminados;
- cambios en el sistema gráfico;
- eliminación de bibliotecas antiguas;
- incompatibilidades con Python 3;
- cambios en Device Tree;
- cambios en los controladores KMS.

Como consecuencia, el instalador oficial dejó de funcionar correctamente en Raspberry Pi OS Bullseye y versiones posteriores.

El objetivo de este documento es recuperar completamente el funcionamiento de la pantalla HyperPixel v1 utilizando únicamente componentes compatibles con Bullseye.

> **Importante**
>
> Esta guía está orientada exclusivamente a la **primera versión** de HyperPixel.
>
> No aplica para HyperPixel 2 Round, HyperPixel 4 Square ni HyperPixel 4.0 IPS recientes.

---

# 2. Hardware utilizado

Durante la validación de esta guía se utilizó el siguiente hardware.

## Raspberry Pi

- Raspberry Pi 3 Model B

## Pantalla

- Pimoroni HyperPixel v1
- Resolución: 800 × 480
- Pantalla táctil capacitiva
- Interfaz DPI de 18 bits

## Sistema operativo

- Raspberry Pi OS Bullseye
- Instalación Desktop

---

# 3. Software utilizado

La guía fue validada utilizando las siguientes versiones.

| Componente | Versión |
|------------|---------|
| Raspberry Pi OS | Bullseye |
| Kernel | 6.1.x |
| GCC | versión incluida en Bullseye |
| bcm2835 | 1.75 |
| HyperPixel | repositorio oficial Pimoroni |

---

# 4. El problema

Al ejecutar el instalador oficial de Pimoroni normalmente ocurre alguno de estos escenarios:

- el script termina con errores;
- no instala correctamente libbcm2835;
- no compila hyperpixel-init;
- no copia correctamente los overlays;
- el sistema inicia únicamente por HDMI;
- la pantalla permanece completamente negra.

La causa no es un único problema.

En realidad existen varias incompatibilidades acumuladas desde que la pantalla fue diseñada.

A lo largo de esta guía iremos solucionándolas una por una.

---

# 5. ¿Por qué ya no funciona el instalador oficial?

Existen varios motivos.

## 5.1 Repositorios antiguos

El instalador fue escrito para versiones antiguas de Raspbian.

Muchas dependencias ya no existen o fueron renombradas.

---

## 5.2 Cambios en el controlador gráfico

Bullseye utiliza por defecto:

```text
dtoverlay=vc4-kms-v3d
```

Este controlador utiliza el sistema DRM/KMS moderno.

La HyperPixel v1 fue diseñada antes de KMS y utiliza una configuración DPI completamente distinta.

Como resultado:

- la pantalla no inicializa;
- el framebuffer nunca llega a crearse correctamente.

Más adelante veremos cómo resolver este problema.

---

## 5.3 Eliminación de libbcm2835

El programa **hyperpixel-init** depende de la biblioteca:

```
libbcm2835
```

Actualmente esta biblioteca ya no se instala mediante los repositorios habituales.

Debe compilarse manualmente.

---

## 5.4 Cambios en Python

El controlador táctil original fue escrito para Python 2.

Bullseye utiliza Python 3.

Aunque la pantalla funciona, el controlador táctil necesita modificaciones para ejecutarse.

Ese proceso se documentará en un segundo documento independiente.

---

# 6. Preparación del sistema

Antes de comenzar es recomendable actualizar completamente Bullseye.

Actualizar la lista de paquetes:

```bash
sudo apt update
```

Actualizar el sistema:

```bash
sudo apt full-upgrade -y
```

Reiniciar:

```bash
sudo reboot
```

Una vez reiniciado continuar con la instalación.

---

# 7. Instalación de dependencias

Instalar Git.

```bash
sudo apt install git -y
```

Instalar herramientas de compilación.

```bash
sudo apt install build-essential -y
```

Instalar utilidades necesarias.

```bash
sudo apt install automake autoconf libtool -y
```

Instalar Device Tree Compiler.

```bash
sudo apt install device-tree-compiler -y
```

Instalar herramientas I²C.

```bash
sudo apt install i2c-tools -y
```

Instalar soporte para GPIO.

```bash
sudo apt install python3-rpi.gpio -y
```

Estas herramientas serán utilizadas durante las siguientes etapas.

---

# 8. Compilación de libbcm2835

## ¿Qué es libbcm2835?

Es una biblioteca desarrollada por Mike McCauley que permite acceder directamente al hardware Broadcom.

El programa **hyperpixel-init** utiliza esta biblioteca para inicializar diversos registros del controlador gráfico durante el arranque.

Sin ella, la pantalla nunca llega a encender correctamente.

---

## Descargar la biblioteca

Ir al directorio personal.

```bash
cd ~
```

Descargar la última versión estable utilizada durante esta guía.

```bash
wget http://www.airspayce.com/mikem/bcm2835/bcm2835-1.75.tar.gz
```

Descomprimir.

```bash
tar -xzf bcm2835-1.75.tar.gz
```

Entrar al directorio.

```bash
cd bcm2835-1.75
```

Configurar la compilación.

```bash
./configure
```

Durante este proceso puede aparecer el mensaje:

```
WARNING: Doxygen not found
```

Este mensaje puede ignorarse.

No afecta al funcionamiento de la biblioteca.

---

## Compilar

Ejecutar:

```bash
make
```

La compilación correcta finaliza con un resultado similar a:

```text
Making all in src
...
ar cru libbcm2835.a
ranlib libbcm2835.a
```

Es normal que aparezca el aviso:

```
ar: 'u' modifier ignored
```

No representa ningún problema.

La biblioteca fue compilada correctamente.

---

## Instalar la biblioteca

Una vez compilada correctamente, instalarla en el sistema.

```bash
sudo make install
```

El resultado esperado será similar al siguiente:

```text
/usr/local/lib/libbcm2835.a
/usr/local/include/bcm2835.h
```

Esto indica que la biblioteca y su archivo de cabecera fueron copiados correctamente.

---

## Actualizar la caché de bibliotecas

Ejecutar:

```bash
sudo ldconfig
```

Este comando actualiza la caché de bibliotecas compartidas del sistema.

Aunque `libbcm2835` es una biblioteca estática (`.a`), es recomendable ejecutar este paso para mantener la configuración del enlazador actualizada.

---

# 9. Verificación de la instalación

Antes de continuar con la instalación de HyperPixel conviene comprobar que la biblioteca realmente quedó instalada.

## Verificar el archivo de cabecera

Ejecutar:

```bash
find /usr/local -name bcm2835.h
```

Resultado esperado:

```text
/usr/local/include/bcm2835.h
```

---

## Verificar la biblioteca

Ejecutar:

```bash
find /usr/local -name "libbcm2835*"
```

Resultado esperado:

```text
/usr/local/lib/libbcm2835.a
```

---

## ¿Por qué `ldconfig -p` no muestra la biblioteca?

Muchos usuarios esperan encontrar algo como:

```text
libbcm2835.so
```

utilizando:

```bash
ldconfig -p | grep bcm2835
```

Sin embargo, **no aparecerá ningún resultado**.

Esto es completamente normal.

La razón es que el proyecto distribuye únicamente una **biblioteca estática** (`libbcm2835.a`) y no una biblioteca compartida (`libbcm2835.so`).

El comando `ldconfig` solamente indexa bibliotecas compartidas.

Por tanto, un resultado vacío **no indica ningún error**.

---

## Compilación de prueba

Antes de continuar con HyperPixel resulta conveniente comprobar que el compilador puede enlazar correctamente contra la biblioteca recién instalada.

Crear un pequeño programa de prueba.

Por ejemplo:

```c
#include <bcm2835.h>

int main(void)
{
    return 0;
}
```

Compilarlo mediante:

```bash
gcc prueba.c \
-I/usr/local/include \
-L/usr/local/lib \
-lbcm2835
```

Si el compilador finaliza sin errores, la biblioteca está correctamente instalada.

---

## Verificación adicional

Puede comprobarse el ejecutable generado mediante:

```bash
file prueba
```

y también:

```bash
ldd prueba
```

Es normal que **libbcm2835 no aparezca** en la salida de `ldd`.

Al tratarse de una biblioteca estática, su contenido queda incorporado directamente dentro del ejecutable durante la compilación.

---

# 10. Solución de problemas

## Error

```
fatal error: bcm2835.h: No such file or directory
```

### Causa

El compilador no encuentra los archivos de cabecera.

### Solución

Compilar utilizando:

```bash
-I/usr/local/include
```

---

## Error

```
cannot find -lbcm2835
```

### Causa

El enlazador no encuentra la biblioteca.

### Solución

Añadir:

```bash
-L/usr/local/lib
```

durante la compilación.

---

## Error

```
Permission denied
```

durante `make install`.

### Solución

Instalar utilizando privilegios de administrador.

```bash
sudo make install
```

---

## Error

```
configure: error
```

### Posible causa

Faltan herramientas de compilación.

Instalar nuevamente:

```bash
sudo apt install build-essential automake autoconf libtool
```

---

## Error

```
WARNING: Doxygen not found
```

No requiere ninguna acción.

La documentación HTML no será generada, pero la biblioteca funcionará normalmente.

---

# Resumen de esta etapa

Al finalizar correctamente esta primera parte se habrá conseguido:

- Actualizar Raspberry Pi OS Bullseye.
- Instalar todas las herramientas necesarias para compilar software.
- Descargar la versión oficial de `libbcm2835`.
- Compilar correctamente la biblioteca.
- Instalar la biblioteca en `/usr/local`.
- Verificar que el compilador puede utilizarla.
- Dejar preparado el sistema para compilar `hyperpixel-init`.

En este punto **todavía no se ha instalado HyperPixel**, pero ya se ha completado uno de los requisitos fundamentales para que el controlador pueda compilarse correctamente.

---
