#!/bin/bash
#
# crear_usuario.sh
# ---------------------------------------------------------------
# Crea un usuario nuevo en el servidor Ubuntu Server del SGDM.
# Si el grupo indicado no existe todavía, lo crea primero y luego
# asigna el usuario nuevo a ese grupo. Solo puede ejecutarse como
# root.
#
# Uso: sudo ./crear_usuario.sh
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

# función: crear_grupo_si_no_existe
# Recibe el nombre de un grupo. Si getent no lo encuentra, lo crea
# con groupadd. Si ya existe, no hace nada y avisa por pantalla.
crear_grupo_si_no_existe() {
    local grupo="$1"
    if getent group "$grupo" > /dev/null; then
        echo "El grupo '$grupo' ya existe, se usará ese."
    else
        groupadd "$grupo"
        echo "Grupo '$grupo' creado."
    fi
}

# función: crear_usuario
# Pide nombre de usuario y grupo, valida que el usuario no exista,
# crea el grupo si hace falta, crea el usuario asignado a ese grupo
# y le pide definir la contraseña.
crear_usuario() {
    verificar_root

    read -rp "Nombre del nuevo usuario: " usuario
    read -rp "Nombre del grupo a asignar: " grupo

    if id "$usuario" &> /dev/null; then
        echo "ERROR: el usuario '$usuario' ya existe." >&2
        exit 1
    fi

    crear_grupo_si_no_existe "$grupo"

    # -m crea la carpeta home, -s define la terminal, -g asigna
    # el grupo principal del usuario nuevo.
    useradd -m -s /bin/bash -g "$grupo" "$usuario"

    if [ $? -eq 0 ]; then
        passwd "$usuario"
        echo "$(date '+%Y-%m-%d %H:%M:%S') - $SUDO_USER creó el usuario $usuario en el grupo $grupo" >> "$LOG"
        echo "Usuario '$usuario' creado correctamente en el grupo '$grupo'."
    else
        echo "ERROR: no se pudo crear el usuario." >&2
        exit 1
    fi
}

crear_usuario
