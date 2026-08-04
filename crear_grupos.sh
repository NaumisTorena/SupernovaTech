#!/bin/bash
#
# crear_grupos.sh
# ---------------------------------------------------------------
# Crea uno o varios grupos nuevos en el servidor Ubuntu Server del
# SGDM. Si un grupo ya existe, se lo omite y se avisa por pantalla.
# Solo puede ejecutarse como root.
#
# Uso: sudo ./crear_grupos.sh
# ---------------------------------------------------------------

LOG="/var/log/sgdm_usuarios.log"

# función: verificar_root
# Corta el script si quien lo ejecuta no es root (UID 0).
verificar_root() {
    if [ "$(id -u)" -ne 0 ]; then
        echo "ERROR: debe ejecutar este script como root (sudo)." >&2
        exit 1
    fi
}

# función: crear_grupos
# Pide uno o varios nombres de grupo (separados por espacio),
# valida que cada uno no exista todavía y los crea con groupadd.
crear_grupos() {
    verificar_root

    read -rp "Nombre del/los grupo(s) a crear (separados por espacio): " -a grupos

    if [ "${#grupos[@]}" -eq 0 ]; then
        echo "ERROR: no se ingresó ningún nombre de grupo." >&2
        exit 1
    fi

    for grupo in "${grupos[@]}"; do
        if getent group "$grupo" > /dev/null; then
            echo "El grupo '$grupo' ya existe, se omite."
            continue
        fi

        groupadd "$grupo"

        if [ $? -eq 0 ]; then
            echo "$(date '+%Y-%m-%d %H:%M:%S') - $SUDO_USER creó el grupo $grupo" >> "$LOG"
            echo "Grupo '$grupo' creado correctamente."
        else
            echo "ERROR: no se pudo crear el grupo '$grupo'." >&2
        fi
    done
}

crear_grupos
