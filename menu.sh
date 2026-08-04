#!/bin/bash
#
# menu.sh
# ---------------------------------------------------------------
# Menú principal del SGDM. Muestra el logo de Supernova Tech y
# permite ejecutar el resto de los scripts de gestión de usuarios,
# grupos y backups sin tener que recordar sus nombres.
#
# Requisitos:
#   - Todos los scripts .sh deben estar en la misma carpeta que
#     este menú (o ajustar DIR_SCRIPTS más abajo).
#   - El logo "supernova_logo.jpg" debe estar en esa misma carpeta.
#   - Para ver el logo como imagen real (a color, no ASCII) se
#     necesita tener instalado "chafa" (sudo apt install chafa).
#     Si no está instalado, el menú muestra automáticamente un
#     banner de bloques a color como reemplazo.
#
# Uso: ./menu.sh   (cada opción pedirá sudo si hace falta)
# ---------------------------------------------------------------

DIR_SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOGO="$DIR_SCRIPTS/supernova_logo.jpg"

# ---------------------------------------------------------------------------
# COLORES (magenta/rosa tomado del logo de Supernova Tech)
# ---------------------------------------------------------------------------
ROSA='\033[38;2;230;110;240m'
ROSA_OSCURO='\033[38;2;180;70;190m'
CYAN='\033[38;2;90;210;220m'
BLANCO='\033[97m'
GRIS='\033[90m'
VERDE='\033[92m'
AMARILLO='\033[93m'
NEGRITA='\033[1m'
RESET='\033[0m'

# función: mostrar_logo
# Muestra el logo como imagen real a color con "chafa" si está
# disponible; si no, cae en un banner de bloques a color hecho a
# mano, para que el menú se vea prolijo en cualquier terminal.
mostrar_logo() {
    if command -v chafa &> /dev/null && [ -f "$LOGO" ]; then
        chafa --size=70x15 "$LOGO"
        return
    fi

    echo -e "${ROSA}"
    cat << "BANNER"
█████ █   █ █████ █████ █████ █   █  ███  █   █  ███ 
█     █   █ █   █ █     █   █ ██  █ █   █ █   █ █   █
█████ █   █ █████ ████  █████ █ █ █ █   █ █   █ █   █
    █ █   █ █     █     █  █  █  ██ █   █ █   █ █████
    █ █   █ █     █     █   █ █   █ █   █  █ █  █   █
█████  ███  █     █████ █   █ █   █  ███    █   █   █

               █████ █████  ███  █   █
                 █   █     █   █ █   █
                 █   ████  █     █████
                 █   █     █     █   █
                 █   █     █   █ █   █
                 █   █████  ███  █   █
BANNER
    echo -e "${RESET}"
}

# función: pausar
# Espera un Enter para que el usuario pueda leer la salida antes
# de volver a mostrar el menú.
pausar() {
    echo ""
    read -rp "$(echo -e "${GRIS}Presioná Enter para volver al menú...${RESET}")" _
}

# función: ejecutar
# Corre el script indicado por parámetro dentro de DIR_SCRIPTS,
# usando sudo (los scripts administrativos lo requieren de todas
# formas y cortan solos si no se ejecutan como root).
ejecutar() {
    local script="$1"
    local ruta="$DIR_SCRIPTS/$script"

    if [ ! -f "$ruta" ]; then
        echo -e "${AMARILLO}ERROR: no se encontró '$script' en $DIR_SCRIPTS${RESET}" >&2
        return 1
    fi

    sudo bash "$ruta"
}

# función: mostrar_menu
# Bucle principal: muestra el logo y las opciones a color, y llama
# al script correspondiente según lo que elija el usuario.
mostrar_menu() {
    while true; do
        clear
        mostrar_logo
        echo ""
        echo -e "${ROSA}${NEGRITA}===================================================${RESET}"
        echo -e "${BLANCO}${NEGRITA}        SGDM - Sistema de Gestión de Usuarios${RESET}"
        echo -e "${ROSA}${NEGRITA}===================================================${RESET}"
        echo -e "${CYAN}${NEGRITA} -- Usuarios --${RESET}"
        echo -e "  ${VERDE}1)${RESET} Listar usuarios"
        echo -e "  ${VERDE}2)${RESET} Crear usuario"
        echo -e "  ${VERDE}3)${RESET} Bloquear usuario"
        echo -e "  ${VERDE}4)${RESET} Desbloquear usuario"
        echo -e "  ${VERDE}5)${RESET} Eliminar usuario"
        echo -e "${CYAN}${NEGRITA} -- Grupos --${RESET}"
        echo -e "  ${VERDE}6)${RESET} Crear grupo(s)"
        echo -e "  ${VERDE}7)${RESET} Borrar grupo(s)"
        echo -e "${CYAN}${NEGRITA} -- Sistema --${RESET}"
        echo -e "  ${VERDE}8)${RESET} Hacer backup"
        echo -e "  ${AMARILLO}0)${RESET} Salir"
        echo -e "${ROSA}${NEGRITA}===================================================${RESET}"
        read -rp "$(echo -e "${ROSA_OSCURO}${NEGRITA}Elegí una opción: ${RESET}")" opcion

        case "$opcion" in
            1) ejecutar "listar_usuarios.sh" ;;
            2) ejecutar "crear_usuario.sh" ;;
            3) ejecutar "bloquear_usuario.sh" ;;
            4) ejecutar "desbloquear_usuario.sh" ;;
            5) ejecutar "eliminar_usuario.sh" ;;
            6) ejecutar "crear_grupos.sh" ;;
            7) ejecutar "borrar_grupos.sh" ;;
            8) ejecutar "backup_sistema.sh" ;;
            0) echo -e "${CYAN}Saliendo...${RESET}"; exit 0 ;;
            *) echo -e "${AMARILLO}Opción inválida.${RESET}" ;;
        esac

        pausar
    done
}

mostrar_menu
