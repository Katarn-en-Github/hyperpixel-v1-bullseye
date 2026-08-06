# HyperPixel v1 Bullseye

Instalador sencillo para la pantalla original Pimoroni HyperPixel v1 en
Raspberry Pi OS Bullseye.

## Descripción

HyperPixel v1 Bullseye es un instalador que permite habilitar el
funcionamiento de vídeo de la pantalla original **Pimoroni HyperPixel
v1** en **Raspberry Pi OS Bullseye**.

El proyecto recopila, valida y automatiza todos los archivos necesarios
para que la instalación sea reproducible y no requiera compilar código
ni modificar manualmente el sistema.

Su objetivo es preservar el funcionamiento de un hardware que ya no
recibe mantenimiento oficial y ofrecer una solución sencilla para
cualquier usuario.

## Características

-   Instalación mediante un único script.
-   No requiere compilación.
-   Utiliza binarios previamente validados.
-   Instalación idempotente.
-   Copia de seguridad automática de `config.txt`.
-   Verificación automática de la instalación.
-   Compatible con Raspberry Pi OS Bullseye (11).
-   Instalación del servicio systemd.
-   Instalación automática de los Device Tree Overlays.

## Hardware compatible

Actualmente validado con:

-   Pimoroni HyperPixel v1 Touch Display (800×480)
-   Raspberry Pi 3 Model B

Es posible que funcione en otros modelos compatibles con la interfaz
DPI, aunque todavía no han sido validados oficialmente.

## Sistema operativo compatible

Actualmente compatible con:

-   Raspberry Pi OS Bullseye (32 bits)

No se garantiza el funcionamiento en Bookworm o Trixie.

## Instalación

Clonar el repositorio:

``` bash
git clone https://github.com/Katarn-en-Github/hyperpixel-v1-bullseye.git
```

Entrar al directorio:

``` bash
cd hyperpixel-v1-bullseye
```

Ejecutar el instalador:

``` bash
sudo ./install.sh
```

Al finalizar se recomienda reiniciar el sistema.

## Verificación

Después del reinicio se recomienda comprobar:

-   La pantalla HyperPixel muestra imagen correctamente.
-   El servicio `hyperpixel-init.service` está instalado.
-   Los overlays fueron copiados a `/boot/overlays`.
-   `config.txt` contiene únicamente una copia de la configuración de
    HyperPixel.

## Estructura del repositorio

``` text
hyperpixel-v1-bullseye/
├── assets/
├── bin/
├── docs/
├── overlays/
├── systemd/
├── tools/
├── CHANGELOG.md
├── install.sh
├── LICENSE
├── README.md
└── README.en.md
```

## Archivos instalados

  Archivo                          Destino
  -------------------------------- ------------------------
  hyperpixel-init                  `/usr/local/bin/`
  hyperpixel-init.service          `/etc/systemd/system/`
  hyperpixel.dtbo                  `/boot/overlays/`
  hyperpixel-gpio-backlight.dtbo   `/boot/overlays/`

También crea una copia de seguridad de:

`/boot/config.txt.hyperpixel-v1-bullseye.bak`

## Solución de problemas

Si la pantalla no muestra imagen:

-   Verifique que está utilizando Raspberry Pi OS Bullseye.
-   Compruebe que el servicio `hyperpixel-init.service` está habilitado.
-   Revise el contenido de `/boot/config.txt`.
-   Reinicie la Raspberry Pi después de la instalación.

## Preguntas frecuentes

### ¿Es compatible con Bookworm?

No. Actualmente solo se soporta Bullseye.

### ¿Incluye el controlador táctil?

No.

El soporte táctil se desarrollará en un proyecto independiente:

`hyperpixel-v1-touch-bullseye`

### ¿Es necesario compilar código?

No.

Todos los binarios incluidos ya fueron compilados y validados.

## Licencia

Este proyecto se distribuye bajo licencia MIT.

Consulte el archivo LICENSE para más información.

## Créditos

Este proyecto está basado en el trabajo original desarrollado por
**Pimoroni** para HyperPixel v1.

Su propósito es preservar la compatibilidad de este hardware con
Raspberry Pi OS Bullseye mediante un proceso de instalación moderno,
reproducible y completamente documentado.

Todo el proceso de adaptación, validación, automatización y
documentación ha sido realizado de forma independiente para facilitar el
uso de este hardware en sistemas actuales.

## Historial de cambios

Consulte `CHANGELOG.md`.

## Idiomas

-   🇪🇸 Español: `README.md`
-   🇬🇧 English: `README.en.md`
