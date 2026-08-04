#!/bin/bash
#
# bloquear_usuario.sh
# ---------------------------------------------------------------
# Bloquea una cuenta de usuario existente, impidiendo que pueda
# iniciar sesión, sin borrar al usuario ni sus datos. Solo puede
# ejecutarse como root.
#
# Uso: sudo ./bloquear_usuario.sh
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

# función: bloquear_usuario
# Pide el nombre de un usuario, confirma que exista y lo bloquea
# con usermod -L, que deshabilita su contraseña sin eliminarlo.
bloquear_usuario() {
    verificar_root

    read -rp "Nombre del usuario a bloquear: " usuario

    if ! id "$usuario" &> /dev/null; then
        echo "ERROR: el usuario '$usuario' no existe." >&2
        exit 1
    fi

    usermod -L "$usuario"

    if [ $? -eq 0 ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') - $SUDO_USER bloqueó al usuario $usuario" >> "$LOG"
        echo "Usuario '$usuario' bloqueado correctamente."
    else
        echo "ERROR: no se pudo bloquear al usuario." >&2
        exit 1
    fi
}

bloquear_usuario
