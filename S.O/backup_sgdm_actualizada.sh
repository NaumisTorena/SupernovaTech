#!/bin/bash
set -o pipefail
shopt -s nullglob
#
# backup_sgdm.sh
# ---------------------------------------------------------------
# Genera un respaldo completo del servidor del SGDM: cuentas del
# sistema operativo (usuarios, grupos, /home), base de datos MySQL,
# archivos de la aplicación web y volúmenes Docker. Aplica rotación
# de respaldos (7 diarios + 4 semanales). Requiere ejecutarse como
# root, ya que el respaldo de las cuentas del sistema necesita leer
# /etc/shadow y /etc/gshadow. Pensado para dispararse habitualmente
# por cron.
#
# Uso: sudo ./backup_sgdm.sh
# ---------------------------------------------------------------

FECHA=$(date '+%Y-%m-%d_%H%M')
DIA_SEMANA=$(date '+%u')   # 1=lunes ... 7=domingo
DESTINO="/srv/backups"
DESTINO_DIARIO="$DESTINO/diarios"
DESTINO_SEMANAL="$DESTINO/semanales"
APP_DIR="/var/www/sgdm"
DOCKER_VOL_DIR="/var/lib/docker/volumes"
DB_NAME="sgdm"
DB_USER="backup_sgdm"
DB_PASS_FILE="/etc/sgdm/backup_db.pass"
LOG="/var/log/sgdm_backups.log"
LOG_USUARIOS="/var/log/sgdm_usuarios.log"
RETENCION_DIARIOS=7
RETENCION_SEMANALES=4
ORIGENES_CUENTAS=(
    "/etc/passwd"
    "/etc/group"
    "/etc/shadow"
    "/etc/gshadow"
    "/home"
    "$LOG_USUARIOS"
)

# función: registrar
# Agrega una línea con fecha y hora al log de auditoría de respaldos.
registrar() {
echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG"
}

# función: verificar_privilegios
# Corta el script si no se ejecuta como root (UID 0), condición
# necesaria para poder leer /etc/shadow, /etc/gshadow y /home.
verificar_privilegios() {
if [ "$(id -u)" -ne 0 ]; then
echo "ERROR: este script debe ejecutarse como root (necesita leer /etc/shadow y /home)." >&2
exit 1
fi
}

# función: verificar_directorios
# Crea las carpetas de destino si todavía no existen.
verificar_directorios() {
mkdir -p "$DESTINO_DIARIO" "$DESTINO_SEMANAL"
}

# función: respaldar_cuentas_sistema
# Genera un .tar.gz con las cuentas y grupos del sistema operativo,
# los directorios /home y el log de auditoría de usuarios.
respaldar_cuentas_sistema() {
local archivo="$DESTINO_DIARIO/sgdm_os_accounts_$FECHA.tar.gz"
local origenes_presentes=()
local origen
for origen in "${ORIGENES_CUENTAS[@]}"; do
    if [ -e "$origen" ]; then
        origenes_presentes+=("$origen")
    else
        registrar "AVISO: $origen no existe, se omite del respaldo de cuentas"
    fi
done
if tar -czf "$archivo" "${origenes_presentes[@]}" 2>> "$LOG"; then
registrar "Respaldo de cuentas del sistema operativo generado: $archivo"
else
registrar "ERROR: fallo el respaldo de cuentas del sistema operativo"
return 1
fi
}

# función: respaldar_base_datos
# Vuelca la base de datos completa con mysqldump y la comprime.
respaldar_base_datos() {
local archivo="$DESTINO_DIARIO/sgdm_db_$FECHA.sql.gz"
if MYSQL_PWD="$(cat "$DB_PASS_FILE")" mysqldump -u "$DB_USER" "$DB_NAME" | gzip > "$archivo"; then
registrar "Respaldo de base de datos generado: $archivo"
else
registrar "ERROR: fallo el respaldo de la base de datos"
return 1
fi
}

# función: respaldar_archivos_web
# Comprime el directorio completo de la aplicación web.
respaldar_archivos_web() {
local archivo="$DESTINO_DIARIO/sgdm_web_$FECHA.tar.gz"
if tar -czf "$archivo" -C "$(dirname "$APP_DIR")" "$(basename "$APP_DIR")" 2>> "$LOG"; then
registrar "Respaldo de archivos web generado: $archivo"
else
registrar "ERROR: fallo el respaldo de archivos web"
return 1
fi
}

# función: respaldar_volumenes_docker
# Comprime los volúmenes Docker utilizados por el SGDM.
respaldar_volumenes_docker() {
local archivo="$DESTINO_DIARIO/sgdm_docker_$FECHA.tar.gz"
if tar -czf "$archivo" -C "$DOCKER_VOL_DIR" . 2>> "$LOG"; then
registrar "Respaldo de volúmenes Docker generado: $archivo"
else
registrar "ERROR: fallo el respaldo de volúmenes Docker"
return 1
fi
}

# función: copiar_a_semanal
# Los domingos, copia los respaldos del día a la carpeta semanal.
copiar_a_semanal() {
if [ "$DIA_SEMANA" -eq 7 ]; then
cp "$DESTINO_DIARIO"/*"$FECHA"* "$DESTINO_SEMANAL"/ 2>> "$LOG"
registrar "Copia semanal generada a partir del respaldo de hoy"
fi
}

# función: rotar_respaldos
# Elimina respaldos diarios y semanales que superan la retención.
rotar_respaldos() {
find "$DESTINO_DIARIO" -type f -mtime +"$RETENCION_DIARIOS" -delete
find "$DESTINO_SEMANAL" -type f -mtime +$((RETENCION_SEMANALES * 7)) -delete
registrar "Rotación aplicada (diarios: $RETENCION_DIARIOS días, semanales: $RETENCION_SEMANALES semanas)"
}

verificar_privilegios
verificar_directorios
respaldar_cuentas_sistema
respaldar_base_datos
respaldar_archivos_web
respaldar_volumenes_docker
copiar_a_semanal
rotar_respaldos

registrar "Proceso de respaldo finalizado"
