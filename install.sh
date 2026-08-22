#!/bin/bash

# ==============================================================================
# HyperPixel v1 Bullseye Installer
#
# Project : hyperpixel-v1-bullseye
# Version : 1.0.0
# License : MIT
# ==============================================================================

set -e

################################################################################
# Variables globales
################################################################################

PROJECT="hyperpixel-v1-bullseye"
VERSION="1.0.0"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

CONFIG_FILE="/boot/config.txt"
BACKUP_FILE="/boot/config.txt.hyperpixel-v1-bullseye.bak"

BIN_DIR="/usr/local/bin"
SYSTEMD_DIR="/etc/systemd/system"
OVERLAY_DIR="/boot/overlays"

################################################################################
# Archivos a instalar
################################################################################

INSTALL_SOURCES=(
    "bin/hyperpixel-init"
    "systemd/hyperpixel-init.service"
    "overlays/hyperpixel.dtbo"
    "overlays/hyperpixel-gpio-backlight.dtbo"
)

INSTALL_DESTINATIONS=(
    "$BIN_DIR/hyperpixel-init"
    "$SYSTEMD_DIR/hyperpixel-init.service"
    "$OVERLAY_DIR/hyperpixel.dtbo"
    "$OVERLAY_DIR/hyperpixel-gpio-backlight.dtbo"
)

INSTALL_MODES=(
    "755"
    "644"
    "644"
    "644"
)

################################################################################
# Configuración de config.txt
################################################################################

CONFIG_LINES=(
    "dtoverlay=hyperpixel"
    "dtoverlay=hyperpixel-gpio-backlight"
    "framebuffer_width=800"
    "framebuffer_height=480"
    "enable_dpi_lcd=1"
    "display_default_lcd=1"
    "dpi_group=2"
    "dpi_mode=87"
    "dpi_output_format=0x6f016"
    "hdmi_timings=800 0 50 20 50 480 1 3 2 3 0 0 0 60 0 32000000 6"
)

################################################################################
# Utilidades
################################################################################

log() {
    echo "[ OK ] $1"
}

error() {
    echo "[ERROR] $1"
    exit 1
}

################################################################################
# Comprobaciones
################################################################################

check_root() {

    log "Comprobando permisos de administrador..."

    [[ "$EUID" -eq 0 ]] || error "Este instalador debe ejecutarse con sudo."

}

check_os() {

    log "Comprobando sistema operativo..."

    [[ -f /etc/os-release ]] || error "No se pudo identificar el sistema operativo."

    source /etc/os-release

    [[ "$ID" == "raspbian" ]] || \
        error "Este instalador solo funciona en Raspberry Pi OS."

    [[ "$VERSION_ID" == "11" ]] || \
        error "Este instalador solo es compatible con Bullseye."

}

check_hardware() {

    log "Comprobando hardware..."

    [[ -f /proc/device-tree/model ]] || \
        error "No se pudo identificar la Raspberry Pi."

    local model
    model=$(tr -d '\0' < /proc/device-tree/model)

    [[ "$model" == Raspberry\ Pi* ]] || \
        error "Hardware no compatible."

}

check_repository() {

    log "Comprobando archivos del repositorio..."

    local total=${#INSTALL_SOURCES[@]}

    for (( i=0; i<total; i++ ))
    do

        [[ -f "$SCRIPT_DIR/${INSTALL_SOURCES[$i]}" ]] || \
            error "Falta ${INSTALL_SOURCES[$i]}"

    done

}

################################################################################
# Backup
################################################################################

backup_config() {

    log "Comprobando copia de seguridad..."

    [[ -f "$CONFIG_FILE" ]] || \
        error "No existe $CONFIG_FILE"

    if [[ -f "$BACKUP_FILE" ]]; then

        log "La copia ya existe."

        return

    fi

    install -m 644 "$CONFIG_FILE" "$BACKUP_FILE"

    log "Copia creada."

}

################################################################################
# Instalación de archivos
################################################################################

install_files() {

    log "Instalando archivos..."

    local total=${#INSTALL_SOURCES[@]}

    for (( i=0; i<total; i++ ))
    do

        local source="$SCRIPT_DIR/${INSTALL_SOURCES[$i]}"
        local destination="${INSTALL_DESTINATIONS[$i]}"
        local mode="${INSTALL_MODES[$i]}"

        log " -> $(basename "$source")"

        install -m "$mode" "$source" "$destination"

    done

    sync

    log "Archivos instalados."

}

################################################################################
# Configuración de config.txt
################################################################################

update_config() {

    log "Actualizando config.txt..."

    if grep -qE '^[[:space:]]*dtoverlay=vc4-kms-v3d([[:space:]]|$)' "$CONFIG_FILE"; then
        sed -i 's/^[[:space:]]*dtoverlay=vc4-kms-v3d/#dtoverlay=vc4-kms-v3d/' "$CONFIG_FILE"
        log "Desactivando vc4-kms-v3d para compatibilidad con HyperPixel v1."
    fi

    if ! grep -qE '^[[:space:]]*dtoverlay=hyperpixel([[:space:]]|$)' "$CONFIG_FILE"; then
        echo "dtoverlay=hyperpixel" >> "$CONFIG_FILE"
    fi

    if ! grep -qE '^[[:space:]]*dtoverlay=hyperpixel-gpio-backlight([[:space:]]|$)' "$CONFIG_FILE"; then
        echo "dtoverlay=hyperpixel-gpio-backlight" >> "$CONFIG_FILE"
    fi

    if ! grep -qE '^[[:space:]]*framebuffer_width=800([[:space:]]|$)' "$CONFIG_FILE"; then
        echo "framebuffer_width=800" >> "$CONFIG_FILE"
    fi

    if ! grep -qE '^[[:space:]]*framebuffer_height=480([[:space:]]|$)' "$CONFIG_FILE"; then
        echo "framebuffer_height=480" >> "$CONFIG_FILE"
    fi

    if ! grep -qE '^[[:space:]]*enable_dpi_lcd=1([[:space:]]|$)' "$CONFIG_FILE"; then
        echo "enable_dpi_lcd=1" >> "$CONFIG_FILE"
    fi

    if ! grep -qE '^[[:space:]]*display_default_lcd=1([[:space:]]|$)' "$CONFIG_FILE"; then
        echo "display_default_lcd=1" >> "$CONFIG_FILE"
    fi

    if ! grep -qE '^[[:space:]]*dpi_group=2([[:space:]]|$)' "$CONFIG_FILE"; then
        echo "dpi_group=2" >> "$CONFIG_FILE"
    fi

    if ! grep -qE '^[[:space:]]*dpi_mode=87([[:space:]]|$)' "$CONFIG_FILE"; then
        echo "dpi_mode=87" >> "$CONFIG_FILE"
    fi

    if ! grep -qE '^[[:space:]]*dpi_output_format=0x6f016([[:space:]]|$)' "$CONFIG_FILE"; then
        echo "dpi_output_format=0x6f016" >> "$CONFIG_FILE"
    fi

    if grep -qE '^[[:space:]]*hdmi_timings=' "$CONFIG_FILE"; then
        sed -i '/^[[:space:]]*hdmi_timings=/d' "$CONFIG_FILE"
    fi

    echo "hdmi_timings=800 0 50 20 50 480 1 3 2 3 0 0 0 60 0 32000000 6" >> "$CONFIG_FILE"

    log "config.txt actualizado."
}

################################################################################
# Servicio systemd
################################################################################

install_service() {

    log "Instalando servicio..."

    systemctl daemon-reload

    systemctl enable hyperpixel-init.service

    log "Servicio habilitado."

}

################################################################################
# Touch (reservado para proyecto futuro)
################################################################################

ask_touch_install() {

    echo
    read -rp "¿Desea instalar el soporte táctil de HyperPixel v1? [s/N]: " answer

    case "$answer" in
    ""|s|S|si|Si|SI)

        echo
        echo "------------------------------------------------------------"
        echo "El soporte táctil estará disponible en el repositorio:"
        echo
        echo "    hyperpixel-v1-touch-bullseye"
        echo
        echo "Una vez publicado podrá ejecutarse su instalador."
        echo "------------------------------------------------------------"
        ;;

    *)

        log "Instalación del soporte táctil omitida."
        ;;

esac

}

################################################################################
# Comprobación final
################################################################################

check_installation() {

    log "Verificando instalación..."

    [[ -f "$BIN_DIR/hyperpixel-init" ]] \
        || error "hyperpixel-init no fue instalado."

    [[ -f "$SYSTEMD_DIR/hyperpixel-init.service" ]] \
        || error "hyperpixel-init.service no fue instalado."

    [[ -f "$OVERLAY_DIR/hyperpixel.dtbo" ]] \
        || error "hyperpixel.dtbo no fue instalado."

    [[ -f "$OVERLAY_DIR/hyperpixel-gpio-backlight.dtbo" ]] \
        || error "hyperpixel-gpio-backlight.dtbo no fue instalado."

    grep -qxF "dtoverlay=hyperpixel" "$CONFIG_FILE" \
        || error "config.txt no fue actualizado."

    systemctl is-enabled hyperpixel-init.service >/dev/null \
        || error "El servicio no quedó habilitado."

    log "Instalación verificada."

}

################################################################################
# Limpieza
################################################################################

cleanup_installation_files() {

    log "Limpiando archivos de instalación que ya no son necesarios..."

    if [[ "$SCRIPT_DIR" == "/" || "$SCRIPT_DIR" == "/home" || "$SCRIPT_DIR" == "/root" ]]; then
        error "Ruta de instalación no válida para realizar la limpieza."
    fi

    if [[ -d "$SCRIPT_DIR" ]]; then
        rm -rf "$SCRIPT_DIR"
        log "Archivos de instalación eliminados."
    else
        log "No se encontraron archivos de instalación para eliminar."
    fi

}

################################################################################
# Finalización
################################################################################

finish() {

    echo
    echo "============================================================"
    echo " HyperPixel v1 para Raspberry Pi OS Bullseye"
    echo " Instalación completada correctamente."
    echo "============================================================"
    echo

    read -rp "¿Desea reiniciar ahora? [S/n]: " answer

    case "$answer" in
    ""|s|S|si|Si|SI)

        echo
        echo "Reiniciando..."
        reboot
        ;;

    *)

        echo
        echo "Reinicie manualmente cuando lo considere conveniente."
        ;;

esac

}

################################################################################
# Programa principal
################################################################################

main() {

    check_root
    check_os
    check_hardware
    check_repository

    backup_config
    install_files
    update_config
    install_service

    ask_touch_install

    check_installation
    cleanup_installation_files

    finish

}

main "$@"

