#!/bin/bash
#
# listar_usuarios.sh
# ---------------------------------------------------------------
# Lista las cuentas de usuario "humanas" del servidor (UID >= 1000,
# excluyendo la cuenta nobody), mostrando nombre, UID, grupos y si
# están activas o bloqueadas. Es de solo lectura: no crea, borra ni
# modifica nada, por lo que no exige ejecutarse como root.
#
# Uso: ./listar_usuarios.sh
# ---------------------------------------------------------------

# función: listar_usuarios
# Recorre /etc/passwd línea por línea. Cada línea trae los datos
# de un usuario separados por ":"; solo se usan el nombre (campo 1)
# y el UID (campo 3), el resto se descarta con "_".
listar_usuarios() {
    printf "%-20s %-8s %-25s %-10s\n" "USUARIO" "UID" "GRUPOS" "ESTADO"

    while IFS=: read -r usuario _ uid _ _ _ _; do
        # Se filtran solo cuentas de personas: UID 1000 o mayor,
        # y se descarta la cuenta especial "nobody" (UID 65534).
        if [ "$uid" -ge 1000 ] && [ "$uid" -ne 65534 ]; then
            grupos=$(id -nG "$usuario" | tr ' ' ',')

            # passwd -S muestra el estado de la cuenta; si la
            # salida contiene " L " (locked), está bloqueada.
            estado="activo"
            if passwd -S "$usuario" 2>/dev/null | grep -q " L "; then
                estado="bloqueado"
            fi

            printf "%-20s %-8s %-25s %-10s\n" "$usuario" "$uid" "$grupos" "$estado"
        fi
    done < /etc/passwd
}

listar_usuarios
