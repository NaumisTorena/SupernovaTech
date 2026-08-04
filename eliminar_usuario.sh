#!/bin/bash
#
# eliminar_usuario.sh
# ---------------------------------------------------------------
# Elimina una cuenta de usuario del servidor. Protege al usuario
# root y a quien está ejecutando el script para que nadie los
# borre por error. Solo puede ejecutarse como root.
#
# Uso: sudo ./eliminar_usuario.sh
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

# función: eliminar_usuario
# Pide el nombre de un usuario, confirma que exista, evita borrar
# a root o a quien ejecuta el script, y pregunta si además hay que
# borrar su carpeta home antes de eliminarlo con userdel.
eliminar_usuario() {
    verificar_root

    read -rp "Nombre del usuario a eliminar: " usuario

    if ! id "$usuario" &> /dev/null; then
        echo "ERROR: el usuario '$usuario' no existe." >&2
        exit 1
    fi

    if [ "$usuario" == "root" ] || [ "$usuario" == "$SUDO_USER" ]; then
        echo "ERROR: no se puede eliminar este usuario por seguridad." >&2
        exit 1
    fi

    read -rp "¿Eliminar también su carpeta home? (s/n): " respuesta

    if [ "$respuesta" == "s" ] || [ "$respuesta" == "S" ]; then
        userdel -r "$usuario"
    else
        userdel "$usuario"
    fi

    if [ $? -eq 0 ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') - $SUDO_USER eliminó al usuario $usuario" >> "$LOG"
        echo "Usuario '$usuario' eliminado correctamente."
    else
        echo "ERROR: no se pudo eliminar al usuario." >&2
        exit 1
    fi
}

eliminar_usuario
