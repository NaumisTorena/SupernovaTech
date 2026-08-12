#!/bin/bash
#
# borrar_grupos.sh
# ---------------------------------------------------------------
# Elimina uno o varios grupos existentes del servidor. Protege a
# los grupos "primarios" del sistema que estén en uso, y pregunta
# confirmación antes de borrar. Solo puede ejecutarse como root.
#
# Uso: sudo ./borrar_grupos.sh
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

# función: borrar_grupos
# Pide uno o varios nombres de grupo (separados por espacio),
# confirma la acción, valida que cada uno exista y que no sea el
# grupo primario de ningún usuario, y los elimina con groupdel.
borrar_grupos() {
    verificar_root

    read -rp "Nombre del/los grupo(s) a borrar (separados por espacio): " -a grupos

    if [ "${#grupos[@]}" -eq 0 ]; then
        echo "ERROR: no se ingresó ningún nombre de grupo." >&2
        exit 1
    fi

    read -rp "¿Confirmás que querés borrar estos grupos? (s/n): " respuesta
    if [ "$respuesta" != "s" ] && [ "$respuesta" != "S" ]; then
        echo "Operación cancelada."
        exit 0
    fi

    for grupo in "${grupos[@]}"; do
        if ! getent group "$grupo" > /dev/null; then
            echo "El grupo '$grupo' no existe, se omite."
            continue
        fi

        # Evita borrar un grupo que es el grupo primario de algún
        # usuario, porque groupdel fallaría igualmente pero así
        # damos un mensaje más claro.
        if getent passwd | awk -F: -v g="$(getent group "$grupo" | cut -d: -f3)" '$4==g {print $1}' | grep -q .; then
            echo "ERROR: el grupo '$grupo' es el grupo primario de al menos un usuario, no se puede borrar." >&2
            continue
        fi

        groupdel "$grupo"

        if [ $? -eq 0 ]; then
            echo "$(date '+%Y-%m-%d %H:%M:%S') - $SUDO_USER eliminó el grupo $grupo" >> "$LOG"
            echo "Grupo '$grupo' eliminado correctamente."
        else
            echo "ERROR: no se pudo eliminar el grupo '$grupo'." >&2
        fi
    done
}

borrar_grupos
