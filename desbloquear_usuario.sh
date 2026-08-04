#!/bin/bash
#
# desbloquear_usuario.sh
# ---------------------------------------------------------------
# Desbloquea una cuenta de usuario que había sido bloqueada,
# permitiendo nuevamente que inicie sesión. Solo puede ejecutarse
# como root.
#
# Uso: sudo ./desbloquear_usuario.sh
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

# función: desbloquear_usuario
# Pide el nombre de un usuario, confirma que exista y lo
# desbloquea con usermod -U, habilitando de nuevo su contraseña.
desbloquear_usuario() {
    verificar_root

    read -rp "Nombre del usuario a desbloquear: " usuario

    if ! id "$usuario" &> /dev/null; then
        echo "ERROR: el usuario '$usuario' no existe." >&2
        exit 1
    fi

    usermod -U "$usuario"

    if [ $? -eq 0 ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') - $SUDO_USER desbloqueó al usuario $usuario" >> "$LOG"
        echo "Usuario '$usuario' desbloqueado correctamente."
    else
        echo "ERROR: no se pudo desbloquear al usuario." >&2
        exit 1
    fi
}

desbloquear_usuario
