#!/bin/bash
#
# backup_sistema.sh
# ---------------------------------------------------------------
# Genera un backup comprimido (.tar.gz) de los datos críticos del
# sistema del SGDM: cuentas/grupos (/etc/passwd, /etc/group,
# /etc/shadow, /etc/gshadow), carpetas home de los usuarios y el
# log de auditoría de sgdm_usuarios. Guarda cada backup con fecha
# y hora en su nombre y elimina automáticamente los backups más
# viejos, dejando solo los últimos N (configurable). Solo puede
# ejecutarse como root.
#
# Uso: sudo ./backup_sistema.sh
# ---------------------------------------------------------------

LOG="/var/log/sgdm_usuarios.log"

# ---------------------------------------------------------------------------
# CONFIGURACIÓN: ajustá estas rutas/valores según tu servidor
# ---------------------------------------------------------------------------
DESTINO_BACKUPS="/var/backups/sgdm"     # dónde se guardan los .tar.gz
ORIGENES=(                              # qué se incluye en el backup
    "/etc/passwd"
    "/etc/group"
    "/etc/shadow"
    "/etc/gshadow"
    "/home"
    "$LOG"
)
BACKUPS_A_CONSERVAR=7                   # cuántos backups recientes se guardan

# función: verificar_root
# Corta el script si quien lo ejecuta no es root (UID 0).
verificar_root() {
    if [ "$(id -u)" -ne 0 ]; then
        echo "ERROR: debe ejecutar este script como root (sudo)." >&2
        exit 1
    fi
}

# función: hacer_backup
# Crea el directorio de destino si no existe, arma un .tar.gz con
# fecha y hora en el nombre a partir de ORIGENES, y luego rota los
# backups viejos dejando solo los BACKUPS_A_CONSERVAR más recientes.
hacer_backup() {
    verificar_root

    mkdir -p "$DESTINO_BACKUPS"

    local fecha
    fecha=$(date '+%Y-%m-%d_%H-%M-%S')
    local archivo="$DESTINO_BACKUPS/backup_sgdm_$fecha.tar.gz"

    echo "Iniciando backup..."

    # Se ignoran advertencias de tar sobre archivos que cambian
    # mientras se leen (por ejemplo el propio log).
    tar -czf "$archivo" "${ORIGENES[@]}" 2>/dev/null

    if [ $? -eq 0 ] || [ -f "$archivo" ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') - $SUDO_USER generó el backup $archivo" >> "$LOG"
        echo "Backup creado correctamente en: $archivo"
    else
        echo "ERROR: no se pudo crear el backup." >&2
        exit 1
    fi

    rotar_backups
}

# función: rotar_backups
# Borra los backups más viejos del directorio de destino, dejando
# solo los BACKUPS_A_CONSERVAR más recientes.
rotar_backups() {
    local total
    total=$(ls -1 "$DESTINO_BACKUPS"/backup_sgdm_*.tar.gz 2>/dev/null | wc -l)

    if [ "$total" -gt "$BACKUPS_A_CONSERVAR" ]; then
        ls -1t "$DESTINO_BACKUPS"/backup_sgdm_*.tar.gz | tail -n +$((BACKUPS_A_CONSERVAR + 1)) | xargs -r rm --
        echo "Backups antiguos eliminados. Se conservan los últimos $BACKUPS_A_CONSERVAR."
    fi
}

hacer_backup
