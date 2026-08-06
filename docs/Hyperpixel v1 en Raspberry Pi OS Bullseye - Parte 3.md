
# HyperPixel v1 en Raspberry Pi OS Bullseye
## Parte 3 – Diagnóstico y validación del funcionamiento
### Respuesta 1

**Versión del documento:** 1.0

**Estado:** Validado en hardware real

---

# Índice

1. Introducción
2. Objetivos de la validación
3. ¿Qué significa que la HyperPixel funcione?
4. Verificación del arranque
5. Verificación del servicio hyperpixel-init
6. Verificación de la resolución
7. Verificación mediante xrandr
8. Interpretación de los resultados
9. El hallazgo más importante del proyecto
10. El controlador gráfico de Bullseye
11. KMS vs FKMS
12. ¿Por qué funciona FKMS?
13. Validación de los overlays
14. Validación del ejecutable
15. Comprobación del framebuffer
16. Verificación del escritorio
17. Problemas encontrados durante el proyecto
18. Conclusiones


---

# 1. Introducción

Hasta este punto de la guía ya se ha conseguido que la pantalla HyperPixel v1 muestre correctamente el escritorio de Raspberry Pi OS Bullseye.

Sin embargo, obtener imagen no significa necesariamente que toda la configuración sea correcta.

Antes de continuar con el controlador táctil es recomendable verificar cuidadosamente cada componente involucrado en la inicialización de la pantalla.

Esta sección documenta todas las comprobaciones realizadas durante el desarrollo de esta guía y explica cómo interpretar sus resultados.

---

# 2. Objetivos de la validación

Durante esta etapa se pretende confirmar que:

- el firmware carga correctamente los Device Tree Overlays;
- `hyperpixel-init` se ejecuta durante el arranque;
- el framebuffer tiene la resolución adecuada;
- la imagen ocupa toda la pantalla;
- no existen problemas de sincronismo;
- el controlador gráfico utilizado es compatible;
- el sistema puede seguir utilizando otras salidas de vídeo.

---

# 3. ¿Qué significa que la HyperPixel funcione?

Puede parecer una pregunta trivial, pero resulta importante definir qué se considera un funcionamiento correcto.

Para esta guía se establecieron los siguientes criterios de aceptación.

La pantalla debe:

- mostrar imagen desde el arranque;
- presentar una resolución nativa de 800×480;
- ocupar toda la superficie visible;
- no mostrar bandas negras;
- no presentar desplazamientos;
- mantener una imagen estable;
- conservar la retroiluminación activa;
- inicializar automáticamente en cada reinicio.

Si alguno de estos requisitos falla, conviene detenerse y revisar la configuración antes de continuar.

---

# 4. Verificación del arranque

Una vez reiniciado el sistema, la primera comprobación consiste simplemente en observar el comportamiento de la pantalla.

Durante las pruebas realizadas se obtuvo la siguiente secuencia:

1. Encendido de Raspberry Pi.
2. Inicio del firmware.
3. Ejecución del servicio `hyperpixel-init`.
4. Inicialización del hardware DPI.
5. Aparición del escritorio de Raspberry Pi OS.

La transición fue completamente automática.

No fue necesario ejecutar manualmente ningún programa después del arranque.

Esto confirma que el servicio `systemd` quedó correctamente instalado y habilitado.

---

## ¿Qué ocurriría si no apareciera imagen?

En ese caso conviene comprobar, en este orden:

1. Que `hyperpixel-init` exista en `/usr/bin`.
2. Que el servicio esté habilitado.
3. Que los overlays se encuentren en `/boot/overlays`.
4. Que `config.txt` contenga los parámetros correctos.
5. Que el sistema esté utilizando FKMS y no KMS.

Seguir este orden facilita localizar el origen del problema.

---

# 5. Verificación del servicio hyperpixel-init

Comprobar el estado del servicio mediante:

```bash
systemctl status hyperpixel-init
```

Una salida similar a la siguiente es completamente normal:

```text
Loaded: loaded
Enabled: yes

Active: inactive (dead)
```

---

## ¿Por qué aparece como "inactive"?

Muchas personas interpretan este estado como un fallo.

En realidad ocurre exactamente lo contrario.

El archivo de servicio utiliza:

```ini
Type=oneshot
```

Esto significa que el programa:

- se ejecuta una única vez;
- inicializa el hardware;
- termina inmediatamente.

Por ese motivo, cuando el sistema ya terminó de arrancar, el servicio aparece como inactivo.

No permanece residente en memoria.

Este comportamiento es totalmente esperado.

---

## ¿Cómo comprobar que realmente se ejecutó?

Puede consultarse el registro de systemd.

```bash
journalctl -u hyperpixel-init
```

Si no aparecen errores, el servicio realizó correctamente su trabajo.

---

# 6. Verificación de la resolución

Una comprobación visual suele ser suficiente.

La imagen debe:

- ocupar toda la pantalla;
- no mostrar márgenes negros;
- no estar desplazada;
- no presentar deformaciones.

Durante las pruebas realizadas se confirmó que:

✔ toda la superficie útil de la pantalla fue utilizada;

✔ no existieron bandas negras;

✔ no fue necesario aplicar ajustes manuales de overscan.

Esto demuestra que los parámetros del framebuffer son correctos.

---

## Resolución nativa

La HyperPixel v1 trabaja con una resolución física de:

```text
800 × 480 píxeles
```

Esta resolución debe mantenerse tanto durante el arranque como en el escritorio gráfico.

Si el sistema utiliza una resolución diferente aparecerán diversos problemas, por ejemplo:

- imagen recortada;
- escalado incorrecto;
- pérdida de nitidez;
- bordes negros.

---

# 7. Verificación mediante xrandr

Una de las herramientas más útiles para validar el entorno gráfico es `xrandr`.

Ejecutar:

```bash
DISPLAY=:0 xrandr
```

Durante el desarrollo de esta guía se obtuvo una salida equivalente a la siguiente:

```text
Screen 0:
current 1520 x 480

DSI-1 connected primary 800x480

Composite-1 connected 720x480
```

---

# 8. Interpretación de los resultados

Analicemos cada uno de estos datos.

---

## Screen 0

```text
current 1520 x 480
```

A primera vista podría parecer un error.

Sin embargo, este valor representa el tamaño total del escritorio virtual.

No corresponde únicamente a la HyperPixel.

---

## DSI-1

```text
DSI-1 connected primary 800x480
```

Aunque la HyperPixel utiliza físicamente una interfaz DPI, el controlador gráfico de Bullseye la presenta como un dispositivo DSI.

Esto es completamente normal.

Lo importante es observar dos aspectos:

- aparece como **primary**;
- utiliza exactamente **800×480**.

Eso confirma que Linux reconoce la pantalla como monitor principal.

---

## Composite-1

También aparece:

```text
Composite-1 connected
```

Este dispositivo representa una segunda salida de vídeo.

Durante nuestras pruebas quedó demostrado que era posible acceder mediante VNC y observar un escritorio extendido.

Cada pantalla podía incluso mostrar un fondo distinto.

Esto confirma que la HyperPixel puede coexistir con otra salida gráfica sin interferencias.

No es un fallo del sistema.

Es una característica del controlador gráfico utilizado por Bullseye.

---

# 9. El hallazgo más importante del proyecto

Durante las primeras pruebas se siguió el procedimiento oficial del repositorio de Pimoroni.

Todos los componentes parecían estar correctamente instalados:

- `hyperpixel-init` compilaba sin errores;
- los Device Tree Overlays estaban presentes;
- el servicio de systemd se encontraba habilitado;
- `config.txt` contenía la configuración recomendada.

A pesar de ello, la pantalla permanecía completamente negra.

Esto indicaba que el problema no se encontraba en la compilación ni en la instalación de los archivos, sino en algún componente del sistema operativo.

---

# 10. El controlador gráfico de Bullseye

Bullseye introdujo un cambio importante respecto a versiones anteriores de Raspberry Pi OS.

Desde esta versión, el controlador gráfico por defecto pasó a ser:

```text
dtoverlay=vc4-kms-v3d
```

Este controlador implementa el sistema **Kernel Mode Setting (KMS)**.

KMS traslada al kernel gran parte de la inicialización del hardware gráfico y proporciona una arquitectura más moderna.

Sin embargo, también modifica la forma en que se gestionan interfaces como:

- HDMI;
- DSI;
- DPI;
- Framebuffer.

La HyperPixel v1 fue diseñada muchos años antes de esta transición.

---

# 11. KMS vs FKMS

Durante las pruebas se compararon ambos modos de funcionamiento.

## KMS

```text
dtoverlay=vc4-kms-v3d
```

Resultado obtenido:

- sistema inicia correctamente;
- servicio hyperpixel-init se ejecuta;
- pantalla completamente negra.

No se observaron mensajes de error.

---

## FKMS

```text
dtoverlay=vc4-fkms-v3d
```

Resultado obtenido:

- imagen inmediata;
- framebuffer correcto;
- resolución 800×480;
- escritorio completamente funcional.

Este fue el cambio decisivo que permitió recuperar la pantalla.

---

# ¿Qué diferencia existe?

FKMS significa:

```text
Fake Kernel Mode Setting
```

A diferencia de KMS, mantiene parte de la inicialización del hardware en el firmware propietario de Raspberry Pi.

Precisamente esa diferencia permite que proyectos antiguos, como HyperPixel v1, continúen funcionando.

---

# 12. ¿Por qué funciona FKMS?

No existe documentación oficial de Pimoroni que explique este comportamiento.

Sin embargo, durante el desarrollo de esta guía se comprobó experimentalmente que:

- KMS no inicializa correctamente la HyperPixel v1.

- FKMS sí inicializa correctamente la HyperPixel v1.

No se modificó ningún otro parámetro entre ambas pruebas.

Por tanto, puede concluirse que el problema reside en la interacción entre el controlador KMS moderno y el hardware diseñado para versiones anteriores del sistema.

Esta conclusión está respaldada por todas las pruebas realizadas durante este proyecto.

---

# 13. Validación de los overlays

También se verificó que los overlays oficiales no estuvieran dañados.

Mediante:

```bash
file hyperpixel.dtbo
```

se confirmó que eran Device Tree Blobs válidos.

Posteriormente:

```bash
strings hyperpixel.dtbo
```

permitió comprobar la presencia de elementos como:

```text
dpi18_pins

i2c-gpio

i2c@0

brcm,bcm2835
```

Esto demuestra que los overlays incluidos en el repositorio oficial siguen siendo compatibles con Bullseye.

No fue necesario recompilarlos.

---

# 14. Validación del ejecutable

El programa:

```text
hyperpixel-init
```

también fue verificado.

Se comprobó mediante:

```bash
file
```

que fue compilado correctamente para ARM.

Además,

```bash
ldd
```

confirmó que únicamente dependía de las bibliotecas estándar del sistema.

Esto permitió descartar problemas de compilación.

---

# 15. Comprobación del framebuffer

La imagen obtenida presentó las siguientes características.

✔ Resolución correcta.

✔ Sin bandas negras.

✔ Sin desplazamientos.

✔ Sin escalado.

✔ Sin parpadeos.

✔ Retroiluminación estable.

Estos resultados indican que los parámetros incluidos en:

```text
hdmi_timings
```

y

```text
framebuffer_width

framebuffer_height
```

son correctos.

---

# 16. Verificación del escritorio

También se comprobó el funcionamiento del entorno gráfico.

Durante las pruebas:

- el escritorio apareció correctamente;

- fue posible iniciar aplicaciones;

- VNC funcionó normalmente;

- la pantalla respondió de forma estable durante sesiones prolongadas.

Todo ello confirma que la HyperPixel puede utilizarse como pantalla principal del sistema.

---

# 17. Problemas encontrados durante el proyecto

A lo largo del desarrollo de esta guía aparecieron diversos problemas.

A continuación se resumen los más importantes.

---

## Pantalla completamente negra

Posibles causas:

- uso de KMS;
- overlay no instalado;
- servicio no instalado;
- `hyperpixel-init` ausente.

Solución:

Verificar cada uno de estos elementos antes de continuar.

---

## hyperpixel-init no compila

Causa:

Biblioteca BCM2835 ausente.

Solución:

Instalar previamente `libbcm2835`.

---

## Error al enlazar con bcm2835

Causa:

Biblioteca instalada en una ubicación distinta.

Solución:

Compilar indicando explícitamente:

```bash
-I/usr/local/include

-L/usr/local/lib
```

---

## Servicio aparece como "inactive"

No es un error.

El servicio utiliza:

```text
Type=oneshot
```

y finaliza inmediatamente después de inicializar la pantalla.

---

## La pantalla muestra imagen pero no ocupa toda el área

Comprobar:

```text
framebuffer_width

framebuffer_height

hdmi_timings
```

---

## La pantalla no responde después del reinicio

Verificar:

```bash
systemctl status hyperpixel-init
```

y

```bash
journalctl -u hyperpixel-init
```

---

# 18. Conclusiones

Después de completar todas las pruebas puede afirmarse que:

- HyperPixel v1 funciona correctamente en Raspberry Pi OS Bullseye.

- No fue necesario modificar el hardware.

- Los Device Tree Overlays originales continúan siendo válidos.

- El programa `hyperpixel-init` continúa siendo funcional tras recompilarlo.

- El cambio de KMS a FKMS constituye el elemento clave para recuperar la pantalla.

- La única funcionalidad pendiente corresponde al controlador táctil, cuyo código original fue desarrollado para Python 2 y requiere una adaptación específica para sistemas modernos.

---

# Fin de la Parte 3

En este punto la pantalla HyperPixel v1 puede considerarse completamente funcional desde el punto de vista del vídeo.

La Parte 4 estará dedicada a aspectos técnicos avanzados, incluyendo la arquitectura interna del proyecto, el análisis del código fuente, recomendaciones de mantenimiento, compatibilidad con versiones futuras de Raspberry Pi OS y un apéndice con referencias técnicas y documentación adicional.
