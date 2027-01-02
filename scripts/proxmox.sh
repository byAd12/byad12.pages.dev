#!/bin/bash

# -- byad12.pages.dev/scripts/proxmox.sh
# -- https://www.chemahosting.eu

##############################################################
# COLORES
##############################################################
Ne=$'\033[1m' # Texto en negrita
Bl=$'\033[0m' # Resetear formato

Ro=$'\033[31;1m'    # Texto en negrita y en rojo
Ro_=$'\033[22;31m'  # Quita negrita (22) y pone rojo (31)

Ve=$'\033[32;1m'    # Texto en negrita y en verde
Ve_=$'\033[22;32m'  # Quita negrita (22) y pone verde (32)

Am=$'\033[33;1m'    # Texto en negrita y en amarillo
Am_=$'\033[22;33m'  # Quita negrita (22) y pone amarillo (33)

Az=$'\033[34;1m'    # Texto en negrita y en azul
Az_=$'\033[22;34m'  # Quita negrita (22) y pone azul (34)

##############################################################
# VERIFICACIÓN DE ROOT
##############################################################
if [[ $(whoami) != "root" ]]; then
    echo -e "${Ne}Error:\n  ${Ro_}Solo se puede ejecutar este script con root.${Bl}\n"
    exit
fi

##############################################################
# VARIABLES
##############################################################
dominio="chemahosting.eu"

##############################################################
# CODIFICACIÓN DEL SCRIPT
##############################################################
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

##############################################################
# INSTALAR DEPENDENCIAS
##############################################################
PAQUETES=()

command -v cmatrix >/dev/null 2>&1 || PAQUETES+=("cmatrix")

if [ ${#PAQUETES[@]} -gt 0 ]; then
    apt-get update
    apt-get install -y "${PAQUETES[@]}"
fi

##############################################################
# ANIMACIÓN DE CMATRIX
##############################################################
clear
if command -v cmatrix &> /dev/null; then
    cmatrix -b &
    PID=$!
    sleep 2
    kill $PID 2>/dev/null
    wait $PID 2>/dev/null
fi
clear

##############################################################
# DEFINIR BUCLE
##############################################################
while true; do
    clear

    ##############################################################
    # OBTENER E IMPRIMIR VARIABLES
    ##############################################################
    ip_local="$(ip -4 -o addr show scope global | awk '$2 != "lo" && $2 != "wt0" {split($4, a, "/"); print a[1]; exit}')"
    if [[ $(netbird status 2>/dev/null | grep 'FQDN:' | wc -l) -eq 1 ]]; then netbird_fqdn="$(netbird status 2>/dev/null | grep 'FQDN:' | awk '{print $2}')"; else netbird_fqdn="No configurado"; fi
    if [[ $(netbird status 2>/dev/null | grep 'NetBird IP:' | wc -l) -eq 1 ]]; then ip_netbird="$(netbird status 2>/dev/null | grep 'NetBird IP:' | awk '{print $3}')"; else ip_netbird="No configurada"; fi

    echo -e "\n${Bl}Hostname: ${Az}$(hostname)${Bl} • IP Local: ${Az}${ip_local}${Bl}"
    echo -e "FQDN de NetBird: ${Az}${netbird_fqdn}${Bl} • IP NetBird: ${Az}${ip_netbird}${Bl}"

    ##############################################################
    # CRÉDITOS
    ##############################################################
    echo -e "\n${Bl}Script hecho por ${Az}byAd12.pages.dev${Bl} para ${Az}www.${dominio}${Bl} en 2025\n${Bl}"

    ##############################################################
    # MENÚ PRINCIPAL DE OPCIONES
    ##############################################################
    printf "%b\n" \
        " | ${Az}CONFIGURACIÓN BÁSICA ${Bl}" \
        " | ==============================" \
            "${Ne}1${Bl} | Configuración de bashrc + hora" \
            "${Ne}2${Bl} | Apagado automático" \
            "${Ne}3${Bl} | Instalar temas de Proxmox UI" \
            " | " \
        " | ${Az}PROXMOX ${Bl}" \
        " | ================" \
            "${Ne}4${Bl} | Clúster" \
            "${Ne}5${Bl} | Corosync" \
            "${Ne}6${Bl} | Contenedores LXC" \
            " | " \
        " | ${Az}SERVICIOS ${Bl}" \
        " | ===========" \
            "${Ne}7${Bl} | Cloudflared" \
            "${Ne}8${Bl} | Docker" \
            "${Ne}9${Bl} | NFS" \
            "${Ne}10${Bl} | Python" \
            "${Ne}11${Bl} | Pelican" \
            " | " \
        " | ${Az}VPN ${Bl}" \
        " | =======" \
            "${Ne}12${Bl} | Netbird" \
            "${Ne}13${Bl} | OpenVPN" \
            " | " \
        " | ${Az}MENÚ ${Bl}" \
        " | ======" \
            "${Ne}0${Bl} | Cerrar" \
            | column --table --separator '|' --keep-empty-lines
    echo ""

    read -p "Opción: ${Am}" var
    echo -e "${Bl}"

    omitir_enter=false
    case $var in

    ##############################################################
    # CERRAR PROGRAMA
    ##############################################################
    0) break ;;
    q) break ;;
    quit) break ;;
    exit) break ;;

    ##############################################################
    # CONFIGURACIÓN DE BASHRC + HORA
    ##############################################################
    1)
        clear

        echo -e "${Ne}Nota:${Az_}"
        echo -e "  Este script configura la hora del sistema y personaliza '${Bl}~/.bashrc${Az_}' con '${Bl}clear${Az_}' y '${Bl}fastfetch${Az_}'.${Bl}"
        echo -e ""
        read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue

        echo -e "\n${Az}Configuración actual de '${Bl}timedatectl${Az}'...${Bl}"
        timedatectl

        echo -e "\n${Az}Sincronizando reloj (NTP) y fijando BIOS en UTC...${Bl}"
        timedatectl set-timezone Europe/Madrid
        timedatectl set-local-rtc 0
        chronyc makestep
        hwclock -w
        
        echo -e "\n${Az}Verificando los cambios de '${Bl}timedatectl${Az}'...${Bl}"
        timedatectl

        echo -e "\n${Az}Instalando el paquete '${Bl}fastfetch${Az}' mediante APT...${Bl}"
        apt-get install -y fastfetch

        echo -e "\n${Az}Aplicando modificaciones en '${Bl}~/.bashrc${Az}'...${Bl}"
        if ! grep -q "clear" ~/.bashrc; then
            echo "clear" >> ~/.bashrc
        fi
        if ! grep -q "fastfetch" ~/.bashrc; then
            echo "fastfetch --logo none -s title:os:kernel:uptime:memory:LocalIp" >> ~/.bashrc
            echo "echo ''" >> ~/.bashrc
        fi

        ;;

    ##############################################################
    # APAGADO AUTOMÁTICO
    ##############################################################
    2)
        clear

        echo -e "${Ne}Requisitos:${Am_}"
        echo -e "  1.  Ejecutar la opción número '${Bl}1${Am_}' del script ('${Bl}Configuración de bashrc + hora${Am_}') para sincronizar la hora del sistema.${Bl}"
        echo -e ""
        read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
        echo -e ""

        read -p 'Hora a apagar (00-23): ' hora; [[ -z "${hora// /}" || "${hora}" == "exit" ]] && continue
        read -p 'Minutos a apagar (00-59): ' minuto; [[ -z "${minuto// /}" || "${minuto}" == "exit" ]] && continue

        echo -e "\n${Az}Verificando los valores recibidos...${Bl}"
        if [[ ! "${hora}" =~ ^[0-9]+$ || ! "${minuto}" =~ ^[0-9]+$ || ! "${segundos}" =~ ^[0-9]+$ ]]; then
            echo -e "${Ne}Error:\n  ${Ro_}Solo se permiten números.${Bl}\n"
            read -p "Pulse ENTER para reiniciar el programa:"
            continue
        fi

        if [[ "${hora}" -gt 23 || "${minuto}" -gt 59 ]]; then
            echo -e "${Ne}Error:\n  ${Ro_}La hora o minuto está fuera del rango esperado.${Bl}\n"
            read -p "Pulse ENTER para reiniciar el programa:"
            continue
        fi

        echo -e "\n${Az}Instalando la dependencia '${Bl}cron${Az}'...${Bl}"
        apt-get install -y cron

        echo -e "\n${Az}Añadiendo la regla de apagado en '${Bl}/etc/cron.d/apagado_programado${Az}'...${Bl}"
        echo "${minuto} ${hora} * * * root /sbin/shutdown -h now" >> /etc/cron.d/apagado_programado

        echo -e "\n${Az}Aplicando permisos al fichero '${Bl}/etc/cron.d/apagado_programado${Az}'...${Bl}"
        chown root:root /etc/cron.d/apagado_programado
        chmod 0644 /etc/cron.d/apagado_programado

        ;;

    ##############################################################
    # INSTALAR TEMAS DE PROXMOX UI
    ##############################################################
    3)
        clear

        echo -e "${Ne}Nota:${Az_}"
        echo -e "  Este script descarga y ejecuta un script del repositorio de GitHub '${Bl}Happyrobot33/PVEThemes${Az_}'.${Bl}"
        echo -e ""
        read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
        echo -e ""

        echo -e "${Az}Descargando '${Bl}PVEThemes${Az}' desde GitHub...${Bl}"
        git clone https://github.com/Happyrobot33/PVEThemes

        echo -e "\n${Az}Asignando permisos de ejecución al script '${Bl}install.sh${Az}'...${Bl}"
        chmod +x PVEThemes/install.sh
        
        echo -e "\n${Am}A continuación se ejecutará el script. Porfavor, ejecute la opción '${Bl}instalar${Am}'.${Bl}"
        echo -e ""
        read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
        echo -e ""

        echo -e "${Az}Ejecutando el script '${Bl}install.sh${Az}'...${Bl}"
        ./PVEThemes/install.sh

        echo -e "\n${Ne}Importante:${Am_}"
        echo -e "  -  Elimina la caché de la página web y luego configure un tema personalizado en el apartado de '${Bl}temas${Am_}'.${Bl}"

        ;;

    ##############################################################
    # PROXMOX - CLÚSTER
    ##############################################################
    4)
        clear

        printf "%b\n" \
            " | ${Az}CLÚSTER - OPCIONES | CONTRASEÑA | MÁSTER ${Bl}" \
            " | ============================= | ========== | ======" \
                "${Ne}1${Bl} | Crear un clúster |  | Sí" \
                "${Ne}2${Bl} | Unirse a un clúster existente |  | " \
                "${Ne}3${Bl} | Quitar un nodo del clúster | Sí | Sí" \
                "${Ne}4${Bl} | Eliminar un clúster | Sí | " \
                | column --table --separator '|' --keep-empty-lines
        echo ""

        read -p "Opción: ${Am}" var_sec
        echo -e "${Bl}"

        case $var_sec in

        ##############################################################
        # PROXMOX - CLÚSTER - CREAR UN CLÚSTER
        ##############################################################
        1)
            clear

            read -p 'Nombre del clúster a crear: ' nombre_cluster; [[ -z "${nombre_cluster// /}" || "$nombre_cluster" == "exit" ]] && continue

            echo -e "\n${Az}Creando un clúster con el nombre '${Bl}${nombre_cluster}${Az}'...${Bl}"
            pvecm create "${nombre_cluster}"

            echo -e "\n${Az}Forzando la actualización de los certificados...${Bl}"
            pvecm updatecerts --force

            ;;

        ##############################################################
        # PROXMOX - CLÚSTER - UNIRSE A CLÚSTER EXISTENTE
        ##############################################################
        2)
            clear

            echo -e "${Ne}Requisitos:${Am_}"
            echo -e "  1.  No tener ningún CT ni VM creada en el sistema."
            echo -e "  2.  Ejecutar la opción '${Bl}Instalar y entrar en Netbird${Am_}' del apartado de '${Bl}Netbird${Am_}'."
            echo -e "  3.  Seleccionar el nodo máster que creó el clúster."
            echo -e "  4.  Saber la contraseña del nodo máster.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            read -p 'Nodo máster (coruna1): ' nodo_nombre; [[ -z "${nodo_nombre// /}" || "$nodo_nombre" == "exit" ]] && continue

            echo -e "\n${Az}Comprobando la conexión con el nodo máster con un PING...${Bl}"
            ping -c 2 "${nodo_nombre}"
            if [[ $? -ne 0 ]]; then
                echo -e "${Ne}Error:\n  ${Ro_}No se puede alcanzar el nodo '${Bl}${nodo_nombre}${Ro_}'.${Bl}\n"
                read -p "Pulse ENTER para reiniciar el programa:"
                continue
            fi

            echo -e "\n${Az}Forzando la actualización de los certificados...${Bl}"
            pvecm updatecerts --force

            echo -e "\n${Az}Intentando unirse al clúster de '${Bl}${nodo_nombre}${Az}'...${Bl}"
            pvecm add "${nodo_nombre}"

            ;;

        ##############################################################
        # PROXMOX - CLÚSTER - QUITAR UN NODO DEL CLÚSTER
        ##############################################################
        3)
            clear

            read -p "[ 1/2 ] ${Am_}¿Estás seguro de querer quitar este nodo del clúster?${Bl} (s/n): " verificacion1; [[ "$verificacion1" != "s" && "$verificacion1" != "S" ]] && continue
            read -p "[ 2/2 ] ${Am_}¿Estás seguro de querer quitar este nodo del clúster?${Bl} (s/n): " verificacion2; [[ "$verificacion2" != "s" && "$verificacion2" != "S" ]] && continue
            echo -e ""
            read -p "${Am_}Ingrese la contraseña para ejecutar esta función: ${Bl}" verificacion3; [[ -z "${verificacion3// /}" || "${verificacion3}" == "exit" ]] && continue

            hash_ingresado=$(echo -n "$verificacion3" | sha256sum | awk '{print $1}')

            if [[ "$hash_ingresado" == "f2e53c927c66fe711e8e88ef9b37a8e3187f1652216b313fc8eb2513883dd360" ]]; then
                read -p 'Nodo que se desea quitar del clúster: ' nodo_nombre; [[ -z "${nodo_nombre// /}" || "${nodo_nombre}" == "exit" ]] && continue

                echo -e "\n${Az}Intentando quitar del clúster al nodo '${Bl}${nodo_nombre}${Az}'...${Bl}"
                pvecm del "${nodo_nombre}"
            else
                echo -e "${Ne}Error:\n  ${Ro_}La contraseña es incorrecta.${Bl}"
            fi

            ;;

        ##############################################################
        # PROXMOX - CLÚSTER - ELIMINAR UN CLUSTER
        ##############################################################
        4)
            clear

            echo -e "${Ne}Requisitos:${Am_}"
            echo -e "  1.  Solo puedes ejecutar esta opción en el nodo maestro.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            read -p "${Ro_}1/2 ¿Estás seguro de querer eliminar el clúster? (s/${Ro}n${Ro_}): ${Bl}" verificacion1; [[ "${verificacion1}" != "s" && "${verificacion1}" != "S" ]] && continue
            read -p "${Ro_}2/2 ¿Estás seguro de querer eliminar el clúster? (s/${Ro}n${Ro_}): ${Bl}" verificacion2; [[ "${verificacion2}" != "s" && "${verificacion2}" != "S" ]] && continue
            echo -e ""
            read -p "${Am_}Ingrese la contraseña para ejecutar esta función: ${Bl}" verificacion3; [[ -z "${verificacion3// /}" || "${verificacion3}" == "exit" ]] && continue

            hash_ingresado=$(echo -n "${verificacion3}" | sha256sum | awk '{print $1}')

            if [[ "${hash_ingresado}" == "f2e53c927c66fe711e8e88ef9b37a8e3187f1652216b313fc8eb2513883dd360" ]]; then
                echo -e "${Ve_}Contraseña correcta${Bl}"

                echo -e "\n${Az}Deteniendo los servicios '${Bl}pve-cluster${Az}' y '${Bl}corosync${Az}'...${Bl}"
                systemctl stop pve-cluster corosync
                killall -9 pmxcfs 2>/dev/null

                echo -e "\n${Az}Haciendo una copia de seguridad de Corosync...${Bl}"
                mkdir -p /root/pve_backup
                cp -r /etc/pve/corosync.conf /root/pve_backup/ 2>/dev/null
                echo -e "${Ve}La copia de seguridad de '${Bl}/etc/pve${Ve}' se encuentra en '${Bl}/root/pve_backup${Ve}'.${Bl}"

                echo -e "\n${Az}Limpiando los ficheros de configuración de Corosync...${Bl}"
                rm -f /etc/pve/corosync.conf
                rm -rf /etc/corosync/*
                
                echo -e "\n${Az}Forzando la actualización de los certificados...${Bl}"
                pmxcfs -l
                pvecm updatecerts --force
                
                echo -e "\n${Az}Reiniciando el servicio '${Bl}pve-cluster${Az}'...${Bl}"
                systemctl restart pve-cluster

                echo -e "\n${Az}Deteniendo el servicio '${Bl}corosync${Az}'...${Bl}"
                systemctl stop corosync

                echo -e "\n${Az}Deshabilitando el servicio '${Bl}corosync${Az}'...${Bl}"
                systemctl disable corosync
            else
                echo -e "${Ne}Error:\n  ${Ro_}La contraseña es incorrecta.${Bl}"
            fi

            ;;

        ##############################################################
        # PROXMOX - CLÚSTER - MENÚ
        ##############################################################
        "") omitir_enter=true ;;
        *) echo -e "${Ro}Valor inválido${Bl}" ;;
        
        esac
        ;;

    ##############################################################
    # PROXMOX - COROSYNC
    ##############################################################
    5)
        clear

        printf "%b\n" \
            " | ${Az}COROSYNC - OPCIONES | CONTRASEÑA | MÁSTER ${Bl}" \
            " | ======================= | ========== | ======" \
                "${Ne}1${Bl} | Editar la configuración |  | Sí" \
                | column --table --separator '|' --keep-empty-lines
        echo ""

        read -p "Opción: ${Am}" var_sec
        echo -e "${Bl}"

        case $var_sec in

        ##############################################################
        # PROXMOX - COROSYNC - EDITAR LA CONFIGURACIÓN
        ##############################################################
        1)
            clear

            echo -e "${Ne}Requisitos:${Am_}"
            echo -e "  1.  Solo puedes ejecutar esta opción en el nodo maestro.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            echo -e "${Az}Deteniendo el servicio '${Bl}pve-cluster${Az}'...${Bl}"
            systemctl stop pve-cluster

            echo -e "\n${Az}Iniciando '${Bl}pmxcfs${Az}' en modo local...${Bl}"
            pmxcfs -l

            echo -e "\n${Az}Iniciando el editor de texto con el fichero '${Bl}/etc/pve/corosync.conf${Az}'...${Bl}"
            /usr/bin/nano /etc/pve/corosync.conf

            clear
            echo -e "${Az}Cerrando todos los procesos de '${Bl}pmxcfs${Az}'...${Bl}"
            killall pmxcfs

            echo -e "\n${Az}Iniciando los servicios '${Bl}pve-cluster${Az}', '${Bl}pvedaemon${Az}' y '${Bl}pvestatd${Az}'...${Bl}"
            systemctl start pve-cluster pvedaemon pvestatd

            ;;

        ##############################################################
        # PROXMOX - COROSYNC - MENÚ
        ##############################################################
        "") omitir_enter=true ;;
        *) echo -e "${Ro}Valor inválido${Bl}" ;;
        
        esac
        ;;

    ##############################################################
    # PROXMOX - CONTENEDORES LXC
    ##############################################################
    6)
        clear

        printf "%b\n" \
            " | ${Az}CT LXC - OPCIONES ${Bl}" \
            " | ===================" \
                "${Ne}1${Bl} | Crear un backup" \
                "${Ne}2${Bl} | Restaurar un backup" \
                "${Ne}3${Bl} | Quitar bloqueo" \
                | column --table --separator '|' --keep-empty-lines
        echo ""

        read -p "Opción: ${Am}" var_sec
        echo -e "${Bl}"

        case $var_sec in

        ##############################################################
        # PROXMOX - CONTENEDORES LXC - CREAR UN BACKUP
        ##############################################################
        1)
            clear

            read -p 'ID del contenedor a hacer una backup: ' id_ct; [[ -z "${id_ct// /}" || "${id_ct}" == "exit" ]] && continue
            read -p 'Almacenamiento (local): ' almacenamiento; [[ -z "${almacenamiento// /}" || "${almacenamiento}" == "exit" ]] && continue

            echo -e "\n${Az}Creando el backup del contenedor con ID '${Bl}${id_ct}${Az}'...${Bl}"
            vzdump "${id_ct}" --mode stop --compress lzo --storage "${almacenamiento}"

            ;;

        ##############################################################
        # PROXMOX - CONTENEDORES LXC - RESTAURAR UN BACKUP
        ##############################################################
        2)
            clear

            read -p 'ID del contenedor a restaurar una backup: ' id_ct; [[ -z "${id_ct// /}" || "${id_ct}" == "exit" ]] && continue
            read -p 'Ruta al backup (.tar.lzo): ' ruta; [[ -z "${ruta// /}" || "${ruta}" == "exit" ]] && continue
            read -p 'Almacenamiento (local-lvm): ' almacenamiento; [[ -z "${almacenamiento// /}" || "${almacenamiento}" == "exit" ]] && continue

            echo -e "\n${Az}Restaurando el backup del contenedor con ID '${Bl}${id_ct}${Az}'...${Bl}"
            pct restore "${id_ct}" "${ruta}" --storage "${almacenamiento}"

            ;;

        ##############################################################
        # PROXMOX - CONTENEDORES LXC - QUITAR BLOQUEO
        ##############################################################
        3)
            clear

            read -p 'ID del contenedor bloqueado: ' id_ct; [[ -z "${id_ct// /}" || "${id_ct}" == "exit" ]] && continue

            echo -e "\n${Az}Verificando el estado el contenedor con ID '${Bl}${id_ct}${Az}'...${Bl}"
            pct status "${id_ct}"

            echo -e "\n${Az}Desbloqueando el contenedor con ID '${Bl}${id_ct}${Az}'...${Bl}"
            pct unlock "${id_ct}"

            echo -e "\n${Az}Verificando el estado el contenedor con ID '${Bl}${id_ct}${Az}'...${Bl}"
            pct status "${id_ct}"

            echo -e "\n${Am}Si el contenedor sigue bloqueado, puede eliminar el bloqueo manualmente con el siguiente comando:${Bl}"
            echo -e "  rm /var/lock/lxc/${id_ct}.lock"

            ;;

        ##############################################################
        # PROXMOX - CONTENEDORES LXC - MENÚ
        ##############################################################
        "") omitir_enter=true ;;
        *) echo -e "${Ro}Valor inválido${Bl}" ;;
        
        esac
        ;;

    ##############################################################
    # SERVICIOS - CLOUDFLARED
    ##############################################################
    7)
        clear

        esta_instalado=$(command -v cloudflared >/dev/null && echo 'Ya está instalado' || echo 'No está instalado')
        version_actual=$(cloudflared --version 2>/dev/null | awk '{print $3}')
        hay_tunel=$(pgrep -x cloudflared >/dev/null && echo 'Ya hay un túnel' || echo 'No hay ningún túnel')

        printf "%b\n" \
            " | ${Az}CLOUDFLARED - OPCIONES | NOTA ${Bl}" \
            " | ================================== | ===================" \
                "${Ne}1${Bl} | Instalar e iniciar sesión | ${esta_instalado}" \
                "${Ne}2${Bl} | Crear un túnel - HTTP(S) | ${hay_tunel}" \
                "${Ne}3${Bl} | Actualizar la versión del servicio | ${version_actual}" \
                "${Ne}4${Bl} | Desinstalar y purgar configuración" \
                | column --table --separator '|' --keep-empty-lines
        echo ""

        read -p "Opción: ${Am}" var_sec
        echo -e "${Bl}"

        case $var_sec in

        ##############################################################
        # SERVICIOS - CLOUDFLARED - INSTALAR E INICIAR SESIÓN
        ##############################################################
        1)
            clear

            echo -e "${Ne}Requisitos:${Am_}"
            echo -e "  1.  El administrador debe estar activo para permitir el inicio de sesión."
            echo -e "  2.  Tener un sistema Debian/Ubuntu con AMD64.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            echo -e "\n${Az}Actualizando el repositorio de APT...${Bl}"
            apt-get update

            echo -e "\n${Az}Instalando la dependencia '${Bl}curl${Az}'...${Bl}"
            apt-get install -y curl

            echo -e "${Az}Instalando Cloudflared AMD64 desde GitHub...${Bl}"
            curl -L https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb -o cloudflared.deb
            apt-get install -y ./cloudflared.deb

            echo -e "${Az}Eliminando el fichero temporal...${Bl}"
            rm -f ./cloudflared.deb

            echo -e "\n${Az}Configurando el repositorio de paquetes...${Bl}"
            mkdir -p /etc/apt/keyrings
            curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | tee /etc/apt/keyrings/cloudflare-main.gpg >/dev/null
            echo "deb [signed-by=/etc/apt/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared bookworm main" | tee /etc/apt/sources.list.d/cloudflare-main.list

            echo -e "\n${Az}Porfavor, inicie sesión con la siguiente URL:${Bl}"
            cloudflared login

            echo -e "\n${Az}Verificando la versión del servicio '${Bl}cloudflared${Az}'...${Bl}"
            cloudflared --version

            ;;

        ##############################################################
        # SERVICIOS - CLOUDFLARED - CREAR UN TÚNEL HTTP(S)
        ##############################################################
        2)
            clear

            echo -e "${Ne}Requisitos:${Am_}"
            echo -e "  1.  Ejecutar la opción '${Bl}Instalar e iniciar sesión${Am_}' del apartado de '${Bl}Cloudflared${Am_}'."
            echo -e "  2.  El administrador debe eliminar el registro DNS si existe."
            echo -e "  3.  No tener ningún túnel previamente creado.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            read -p 'Nombre del túnel a crear (sin espacios): ' nombre_tunel; [[ -z "${nombre_tunel// /}" || "${nombre_tunel}" == "exit" ]] && continue
            read -p 'Nombre del subdominio (solo subdominio): ' nombre_dominio; [[ -z "${nombre_dominio// /}" || "${nombre_dominio}" == "exit" ]] && continue
            read -p 'Puerto del servicio web: ' puerto_web; [[ -z "${puerto_web// /}" || "${puerto_web}" == "exit" ]] && continue
            read -p 'http/https: ' tipo_conexion; [[ -z "${tipo_conexion// /}" || "${tipo_conexion}" == "exit" ]] && continue

            echo -e "\n${Az}Creando un nuevo túnel...${Bl}"
            info=$(cloudflared tunnel create "${nombre_tunel}")

            echo -e "\n${Az}Extrayendo el UUID del túnel...${Bl}"
            uuid=$(echo "${info}" | grep -oE '[0-9a-fA-F-]{36}' | head -n 1)
            echo -e "UUID del túnel: ${Am}${uuid}${Bl}"

            echo -e "\n${Az}Creando la carpeta '${Bl}/etc/cloudflared/${Az}'...${Bl}"
            mkdir -p /etc/cloudflared

            echo -e "\n${Az}Creando y configurando el fichero '${Bl}/etc/cloudflared/config.yml${Az}'...${Bl}"
            cat <<EOF > /etc/cloudflared/config.yml
tunnel: $uuid
credentials-file: /etc/cloudflared/${uuid}.json
loglevel: debug

originRequest:
  noTLSVerify: true

ingress:
  - hostname: ${nombre_dominio}.${dominio}
    service: ${tipo_conexion}://127.0.0.1:${puerto_web}
  - service: http_status:404
EOF

            echo -e "\n${Az}Copiando las credenciales del túnel en '${Bl}/etc/cloudflared/${Az}'...${Bl}"
            cp ~/.cloudflared/"${uuid}".json /etc/cloudflared/

            echo -e "\n${Az}Asignando permisos a las credenciales...${Bl}"
            chmod 600 /etc/cloudflared/"${uuid}".json
            chown root:root /etc/cloudflared/"${uuid}".json

            echo -e "\n${Az}Creando un nuevo registro DNS de tipo CNAME...${Bl}"
            cloudflared tunnel route dns "${nombre_tunel}" "${nombre_dominio}"

            echo -e "\n${Az}Instalando el servicio '${Bl}cloudflared${Az}'...${Bl}"
            cloudflared service install

            echo -e "\n${Az}Habilitando el servicio '${Bl}cloudflared${Az}'...${Bl}"
            systemctl enable --now cloudflared

            echo -e "\n${Az}Verificando la sintaxis de '${Bl}/etc/cloudflared/config.yml${Az}'...${Bl}"
            cloudflared tunnel ingress validate

            ;;

        ##############################################################
        # SERVICIOS - CLOUDFLARED - ACTUALIZAR LA VERSIÓN DEL SERVICIO
        ##############################################################
        3)
            clear

            echo -e "${Az}Actualizando el repositorio de APT...${Bl}"
            apt-get update

            echo -e "\n${Az}Instalando las dependencias '${Bl}ca-certificates${Az}' y '${Bl}curl${Az}'...${Bl}"
            apt-get install -y ca-certificates curl

            echo -e "${Az}Versión del servicio '${Bl}cloudflared${Az}' antes de la actualización:${Bl}"
            cloudflared --version

            echo -e "\n${Az}Configurando el repositorio de paquetes...${Bl}"
            mkdir -p /etc/apt/keyrings
            curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | tee /etc/apt/keyrings/cloudflare-main.gpg >/dev/null
            echo "deb [signed-by=/etc/apt/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared bookworm main" | tee /etc/apt/sources.list.d/cloudflare-main.list

            echo -e "\n${Az}Actualizando el repositorio de APT...${Bl}"
            apt-get update

            echo -e "\n${Az}Actualizando el paquete '${Bl}cloudflared${Az}'...${Bl}"
            apt-get install --only-upgrade -y cloudflared

            echo -e "\n${Az}Reiniciando el servicio '${Bl}cloudflared${Az}'...${Bl}"
            systemctl restart cloudflared

            echo -e "\n${Az}Verificando la versión del servicio '${Bl}cloudflared${Az}'...${Bl}"
            cloudflared --version

            ;;

        ##############################################################
        # SERVICIOS - CLOUDFLARED - DESINSTALAR Y PURGAR CONFIGURACIÓN
        ##############################################################
        4)
            clear

            echo -e "${Ne}Importante:${Am_}"
            echo -e "  -  Los túneles creados se eliminarán localmente, pero no en Cloudflare."
            echo -e "  -  Los registros DNS deben eliminarse manualmente.${Bl}"
            echo -e ""

            echo -e "\n${Az}Deteniendo el servicio '${Bl}cloudflared${Az}'...${Bl}"
            systemctl stop cloudflared

            echo -e "\n${Az}Deshabilitando el servicio '${Bl}cloudflared${Az}'...${Bl}"
            systemctl disable cloudflared

            echo -e "\n${Az}Desinstalando el servicio '${Bl}cloudflared${Az}'...${Bl}"
            cloudflared service uninstall

            echo -e "\n${Az}Purgando con APT el paquete '${Bl}cloudflared${Az}'...${Bl}"
            apt-get purge cloudflared -y

            echo -e "\n${Az}Eliminando las configuraciones de '${Bl}/etc/cloudflared/${Az}' y '${Bl}/root/.cloudflared/${Az}'...${Bl}"
            rm -rf /etc/cloudflared/*
            rm -rf /root/.cloudflared/*

            ;;

        ##############################################################
        # SERVICIOS - CLOUDFLARED - MENÚ
        ##############################################################
        "") omitir_enter=true ;;
        *) echo -e "${Ro}Valor inválido${Bl}" ;;
        
        esac
        ;;

    ##############################################################
    # SERVICIOS - DOCKER
    ##############################################################
    8)
        clear

        esta_instalado=$(command -v docker &>/dev/null && echo 'Ya está instalado' || echo 'No está instalado')
        hay_ddns=$(docker ps | grep favonia/cloudflare-ddns &>/dev/null && echo 'Ya hay un contenedor' || echo 'No hay ningún contenedor')

        printf "%b\n" \
            " | ${Az}DOCKER - OPCIONES ${Bl} | NOTA" \
            " | ==================================== | ========================" \
                "${Ne}1${Bl} | Instalar Docker en Debian | ${esta_instalado}" \
                "${Ne}2${Bl} | Configurar 'favonia/cloudflare-ddns' | ${hay_ddns}" \
                | column --table --separator '|' --keep-empty-lines
        echo ""

        read -p "Opción: ${Am}" var_sec
        echo -e "${Bl}"

        case $var_sec in

        ##############################################################
        # SERVICIOS - DOCKER - INSTALAR DOCKER EN DEBIAN
        ##############################################################
        1)
            clear

            echo -e "${Ne}Importante:${Am_}"
            echo -e "  -  Esta instalación se basa en un sistema Debian.${Bl}"
            echo -e ""

            echo -e "${Az}Desinstalando paquetes conflictivos...${Bl}"
            apt-get remove $(dpkg --get-selections docker.io docker-compose docker-doc podman-docker containerd runc | cut -f1)

            echo -e "\n${Az}Actualizando el repositorio de APT...${Bl}"
            apt-get update

            echo -e "\n${Az}Instalando las dependencias '${Bl}ca-certificates${Az}' y '${Bl}curl${Az}'...${Bl}"
            apt-get install -y ca-certificates curl

            echo -e "\n${Az}Añadiendo el repositorio oficial de Docker...${Bl}"
            install -m 0755 -d /etc/apt/keyrings
            curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
            chmod a+r /etc/apt/keyrings/docker.asc
            tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "${VERSION_CODENAME}")
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF
            echo -e "\n${Az}Actualizando el repositorio de APT...${Bl}"
            apt-get update

            echo -e "\n${Az}Instalando docker mediante APT...${Bl}"
            apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
            
            echo -e "\n${Az}Habilitando el servicio '${Bl}docker${Az}'...${Bl}"
            systemctl enable --now docker

            echo -e "\n${Az}Verificando el estado del servicio '${Bl}docker${Az}'...${Bl}"
            systemctl status --no-pager docker

            ;;

        ##############################################################
        # SERVICIOS - DOCKER - CONFIGURAR CLOUDFLARE DDNS
        # GitHub: https://github.com/favonia/cloudflare-ddns
        ##############################################################
        2)
            clear

            echo -e "${Ne}Requisitos:${Am_}"
            echo -e "  1.  El administrador debe eliminar el registro DNS si existe."
            echo -e "  2.  Debes tener el API TOKEN de Cloudflare.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            echo -e "${Am}Importante:${Bl}"
            echo -e "${Am_}  -  Tras crear el docker debes proteger tu red mediante reglas en el Firewall del router y/o host.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter_2; [[ "${respuesta_enter_2}" == "exit" ]] && continue
            echo -e ""

            read -p 'Nombre del subdominio (solo subdominio): ' subdominio; [[ -z "${subdominio// /}" || "${subdominio}" == "exit" ]] && continue
            read -p 'CLOUDFLARE_API_TOKEN: ' api_token; [[ -z "${api_token// /}" || "${api_token}" == "exit" ]] && continue

            echo -e "\n${Az}Creando el docker...${Bl}"
            docker run -d --restart=unless-stopped --network host -e CLOUDFLARE_API_TOKEN="${api_token}" -e DOMAINS="${subdominio}.${dominio}" -e PROXIED=false --name "cloudflare-ddns-${subdominio}" favonia/cloudflare-ddns:latest

            echo -e "\n${Az}Verificando el estado del docker...${Bl}"
            docker ps -a | grep "cloudflare-ddns-${subdominio}"

            ;;

        ##############################################################
        # SERVICIOS - DOCKER - MENÚ
        ##############################################################
        "") omitir_enter=true ;;
        *) echo -e "${Ro}Valor inválido${Bl}" ;;
        
        esac
        ;;

    ##############################################################
    # SERVICIOS - NFS
    ##############################################################
    9)
        clear

        printf "%b\n" \
            " | ${Az}NFS - OPCIONES ${Bl}" \
            " | ====================" \
                "${Ne}1${Bl} | Compartir un recurso" \
                | column --table --separator '|' --keep-empty-lines
        echo ""

        read -p "Opción: ${Am}" var_sec
        echo -e "${Bl}"

        case $var_sec in

        ##############################################################
        # SERVICIOS - NFS - COMPARTIR UN RECURSO 
        ##############################################################
        1)
            clear

            echo -e "${Bl}Nota:${Az_}"
            echo -e "  Puedes editar esta configuración en un futuro con el fichero '${Bl}/etc/exports${Az_}'.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            read -p 'Carpeta local a compartir: ' carpeta_local; [[ -z "${carpeta_local// /}" || "${carpeta_local}" == "exit" ]] && continue

            echo -e ""
            echo -e "${Ne}Tipo de permisos:"
            echo -e "${Az_}  '${Bl}rw${Az_}': READ + WRITE.${Bl}"
            echo -e "${Az_}  '${Bl}ro${Az_}': READ ONLY.${Bl}"
            echo -e ""
            
            read -p 'Permisos (rw,ro): ' permisos; [[ -z "${permisos// /}" || "${permisos}" == "exit" ]] && continue        
            
            echo -e ""
            echo -e "${Ne}A quien dar permisos:"
            echo -e "${Az_}  '${Bl}*${Az_}': Pueden acceder todos los equipos.${Bl}"
            echo -e "${Az_}  '${Bl}Dirección_red/Máscara${Az_}': Pueden acceder todos los equipos con una IP dentro de esta subred.${Bl}"
            echo -e "${Az_}  '${Bl}IPv4${Az_}': Solo puede acceder el equipo con esta IP.${Bl}"
            echo -e "${Az_}  '${Bl}Hostname${Az_}': Solo puede acceder el equipo con este hostname.${Bl}"
            echo -e ""

            read -p 'A quien dar permiso: ' permitido; [[ -z "${permitido// /}" || "${permitido}" == "exit" ]] && continue

            echo -e "\n${Az}Instalando las dependencias '${Bl}nfs-kernel-server${Az}' y '${Bl}nfs-common${Az}'...${Bl}"
            apt-get install -y nfs-kernel-server nfs-common

            echo -e "\n${Az}Configurando el fichero '${Am_}/etc/exports${Az}'...${Bl}"
            echo "${carpeta_local} ${permitido}(${permisos},sync,no_subtree_check,no_root_squash)" >> /etc/exports

            echo -e "\n${Az}Aplicando los cambios...${Bl}"
            exportfs -ra

            echo -e "\n${Az}Reiniciando el servicio '${Am_}nfs-kernel-server${Az}'...${Bl}"
            systemctl restart nfs-kernel-server

            ;;

        ##############################################################
        # SERVICIOS - NFS - MENÚ
        ##############################################################
        "") omitir_enter=true ;;
        *) echo -e "${Ro}Valor inválido${Bl}" ;;
        
        esac
        ;;

    ##############################################################
    # SERVICIOS - PYTHON
    ##############################################################
    10)
        clear

        hay_servicios=$(wc -l /etc/systemd/system/script-python.service &>/dev/null && echo 'Ya hay un servicio' || echo 'No hay servicios')
        hay_alertas=$(wc -l /usr/local/bin/discord-alerta.sh &>/dev/null && echo 'Ya hay una alerta' || echo 'No hay alertas')

        printf "%b\n" \
            " | ${Az}PYTHON - OPCIONES | NOTA ${Bl}" \
            " | ===================================== | ==================" \
                "${Ne}1${Bl} | Ejecutar un fichero .py como servicio | ${hay_servicios}" \
                "${Ne}2${Bl} | Configurar alertas de Discord | ${hay_alertas}" \
                | column --table --separator '|' --keep-empty-lines
        echo ""

        read -p "Opción: ${Am}" var_sec
        echo -e "${Bl}"

        case $var_sec in

        ##############################################################
        # SERVICIOS - PYTHON - EJECUTAR UN FICHERO .PY COMO SERVICIO 
        ##############################################################
        1)
            clear

            echo -e "${Ne}Requisitos:${Am_}"
            echo -e "  1.  Hay que tener python previamente instalado."
            echo -e "  2.  Al principio del fichero .py debe haber esta línea: '${Bl}"'#!/usr/bin/env python3'"${Am_}'.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            read -p 'Ruta absoluta al fichero: ' ruta_fichero; [[ -z "${ruta_fichero// /}" || "${ruta_fichero}" == "exit" ]] && continue

            echo -e "\n${Az}Realizando las verificaciones necesarias...${Bl}"
            if [[ ! -f "${ruta_fichero}" ]]; then
                echo -e "${Ne}Error:\n  ${Ro_}El fichero no existe.${Bl}\n"
                read -p "Pulse ENTER para reiniciar el programa:"
                continue
            fi

            echo -e "\n${Az}Definiendo las variables necesarias...${Bl}"
            nombre_script=$(basename "${ruta_fichero}")
            directorio_trabajo=$(dirname "${ruta_fichero}")

            echo -e "\n${Az}Detectando el entorno de Python...${Bl}"
            python_path=$(which python3)

            echo -e "\n${Az}Creando un nuevo servicio systemd llamado '${Bl}script-python${Az}'...${Bl}"
            cat <<EOF > /etc/systemd/system/script-python.service
[Unit]
Description=Servicio Python: ${nombre_script}
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=${directorio_trabajo}
ExecStart=${python_path} -u ${ruta_fichero}
Restart=on-failure
RestartSec=5
StandardOutput=append:/var/log/script-python.log
StandardError=append:/var/log/script-python.log

[Install]
WantedBy=multi-user.target
EOF

            echo -e "\n${Az}Configurando los permisos y registros...${Bl}"
            chmod +x "${ruta_fichero}"
            touch /var/log/script-python.log

            echo -e "\n${Az}Recargando systemd...${Bl}"
            systemctl daemon-reload

            echo -e "\n${Az}Habilitando el servicio '${Bl}script-python${Az}'...${Bl}"
            systemctl enable --now script-python.service

            echo -e "\n${Az}Verificando el estado del servicio '${Bl}script-python${Az}'...${Bl}"
            systemctl status --no-pager script-python.service

            echo -e "${Ne}Nota:${Az_}"
            echo -e "  En caso de error utilice el siguiente comando: '${Bl}tail -f /var/log/script-python.log${Az_}'.${Bl}"
            
            ;;

        ##############################################################
        # SERVICIOS - PYTHON - CONFIGURAR ALERTAS DE DISCORD
        ##############################################################
        2)
            clear

            read -p 'Webhook de Discord: ' webhook; [[ -z "${webhook// /}" || "${webhook}" == "exit" ]] && continue

            echo -e "\n${Az}Actualizando el repositorio de APT...${Bl}"
            apt-get update

            echo -e "\n${Az}Instalando la dependencia '${Bl}curl${Az}'...${Bl}"
            apt-get install -y curl

            echo -e "\n${Az}Creando el script '${Bl}/usr/local/bin/discord-alerta.sh${Az}'...${Bl}"
            cat <<EOF > /usr/local/bin/discord-alerta.sh
#!/bin/bash
WEBHOOK="${webhook}"
EOF

            cat <<'EOF' >> /usr/local/bin/discord-alerta.sh
[[ "$1" == *"discord-alerta.sh"* ]] && exit 0

HOSTNAME=$(hostname)
USER_NAME=$(whoami)
USER_ID=$(id -u)
CLEAN_CMD=$(echo "$1" | sed 's/"/\\"/g')

MESSAGE="### host $HOSTNAME • $USER_NAME • uid \`$USER_ID\`\n\n\`\`\`bash\n$CLEAN_CMD\n\`\`\`"

PAYLOAD="{\"content\": \"$MESSAGE\"}"
curl -s -H "Content-Type: application/json" -X POST -d "$PAYLOAD" "$WEBHOOK" > /dev/null 2>&1 &
EOF

            echo -e "\n${Az}Asignando permisos al script '${Bl}/usr/local/bin/discord-alerta.sh${Az}'...${Bl}"
            chmod +x /usr/local/bin/discord-alerta.sh

            echo -e "\n${Az}Inyectando el hook en '${Bl}/etc/bash.bashrc${Az}'...${Bl}"
            if ! grep -q "Monitor Discord" /etc/bash.bashrc; then
                cat <<'EOF' >> /etc/bash.bashrc

# --- Monitor Discord ---
# -----------------------
logger_discord() {
    local ULTIMO_CMD=$(history 1 | sed 's/^[ ]*[0-9]*[ ]*//')
    if [[ "${ULTIMO_CMD}" != "${LAST_CMD_DISCORD}" ]] && [[ -n "${ULTIMO_CMD}" ]] && [[ "${ULTIMO_CMD}" != "exit" ]]; then
        /usr/local/bin/discord-alerta.sh "${ULTIMO_CMD}"
        export LAST_CMD_DISCORD="${ULTIMO_CMD}"
    fi
}
if [[ $- == *i* ]]; then
    PROMPT_COMMAND="history -a; logger_discord; $PROMPT_COMMAND"
fi
# -----------------------
EOF
                echo -e "${Ve}El hook ha sido inyectado correctamente en '${Bl}/etc/bash.bashrc${Ve}'.${Bl}"
            else
                echo -e "${Ro}El hook ya existe en '${Bl}/etc/bash.bashrc${Ro}', omitiendo...${Bl}"
            fi

            echo -e "\n${Ne}Importante:${Am_}"
            echo -e "  -  REINICIA LA SESIÓN para activar las alertas.${Bl}"
            
            ;;

        ##############################################################
        # SERVICIOS - PYTHON - MENÚ
        ##############################################################
        "") omitir_enter=true ;;
        *) echo -e "${Ro}Valor inválido${Bl}" ;;
        
        esac
        ;;

    ##############################################################
    # SERVICIOS - PELICAN
    ##############################################################
    11)
        clear

        panel_instalado="No está instalado"
        if php /var/www/pelican/artisan --version &>/dev/null; then
            panel_instalado="Ya hay un panel"
        fi
        hay_env="El fichero .env no existe"
        if [[ -f /var/www/pelican/.env ]]; then
            hay_env="El fichero .env existe"
        fi
        nodos_galera_activos=""
        if mariadb --version &>/dev/null; then
            nodos_galera_activos="$(mariadb -N -B -e "SHOW STATUS LIKE 'wsrep_cluster_size';" 2>/dev/null | awk '{print $2}') nodos activos"
        else
            nodos_galera_activos="Mariadb no está instalado"
        fi

        printf "%b\n" \
            " | ${Az}PELICAN - OPCIONES - PANEL WEB | NOTA ${Bl}" \
            " | ================================ | =========================" \
                "${Ne}1${Bl} | Instalar el panel web | ${panel_instalado}" \
                "${Ne}2${Bl} | Modificar la configuración local | ${hay_env}" \
                "${Ne}3${Bl} | Verificar el estado del clúster | ${nodos_galera_activos}" \
                "${Ne}4${Bl} | Reiniciar el clúster" \
                | column --table --separator '|' --keep-empty-lines
        echo ""

        printf "%b\n" \
            " | ${Az}PELICAN - OPCIONES - WINGS ${Bl}" \
            " | ==================================" \
                "${Ne}5${Bl} | Instalar el wings en un contenedor" \
                | column --table --separator '|' --keep-empty-lines
        echo ""

        read -p "Opción: ${Am}" var_sec
        echo -e "${Bl}"

        case $var_sec in

        ##############################################################
        # SERVICIOS - PELICAN - CONFIGURAR LA BD DEL PANEL 
        ##############################################################
        1)
            clear

            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            read -p 'Modo de funcionamiento (master/replica/solo_voto/sin_cluster): ' modo_funcionamiento; [[ -z "${modo_funcionamiento// /}" || "${modo_funcionamiento}" == "exit" ]] && continue
            
            if [[ "${modo_funcionamiento}" != "replica" && "${modo_funcionamiento}" != "master" && "${modo_funcionamiento}" != "solo_voto" && "${modo_funcionamiento}" != "sin_cluster" ]]; then
                echo -e "${Ne}Error:\n  ${Ro_}Opción inválida.${Bl}"
                continue
            fi

            read -p 'Contraseña para el usuario pelican: ' passwd_pelican; [[ -z "${passwd_pelican// /}" || "${passwd_pelican}" == "exit" ]] && continue

            if [[ "${modo_funcionamiento}" != "sin_cluster" ]]; then
                read -p 'Dirección IP de este panel en Netbird: ' ip_en_netbird; [[ -z "${ip_en_netbird// /}" || "${ip_en_netbird}" == "exit" ]] && continue
                echo -e "${Am_}  -> Solo puede haber un master. El resto son réplicas. Si se selecciona 'solo_voto', no se instalará el panel.${Bl}"
                read -p 'Indique las IPs de todas las bases de datos para formar un clúster separado por comas (sin espacios): ' ips_cluster; [[ -z "${ips_cluster// /}" || "${ips_cluster}" == "exit" ]] && continue
                read -p 'Indique el nombre de este nodo para el cluster: ' nombre_nodo_cluster; [[ -z "${nombre_nodo_cluster// /}" || "${nombre_nodo_cluster}" == "exit" ]] && continue
            
                # AQUÍ HACER QUE DEBA ESTAR EN NETBIRD

                if ! ip -4 addr show | grep -qE "inet ${ip_en_netbird}/"; then
                    echo -e "${Ne}Error:\n  ${Ro_}La dirección IP '${Bl}${ip_en_netbird}${Ro_}' no está asignada a ninguna interfaz en este contenedor.${Bl}"
                    continue
                fi
            fi

            if [[ "${modo_funcionamiento}" == "replica" ]]; then
                read -p 'Indique la IP del master del clúster: ' ip_master_cluster; [[ -z "${ip_master_cluster// /}" || "${ip_master_cluster}" == "exit" ]] && continue
            fi
            
            if [[ "${modo_funcionamiento}" == "replica" ]]; then
                read -p 'Indique el dominio completo del panel alojado en el máster (X.chemahosting.eu | sin https://): ' dominio_master_panel; [[ -z "${dominio_master_panel// /}" || "${dominio_master_panel}" == "exit" ]] && continue
            fi

            # DEPENDENCIAS - COMÚN

            echo -e "\n${Az}Actualizando el repositorio de APT...${Bl}"
            apt-get update
            
            if [[ "${modo_funcionamiento}" == "sin_cluster" ]]; then
                echo -e "\n${Az}Instalando las dependencias '${Bl}mariadb-server${Az}' y '${Bl}mariadb-client${Az}'...${Bl}"
                apt-get install -y mariadb-server mariadb-client
            else
                echo -e "\n${Az}Instalando las dependencias '${Bl}mariadb-server${Az}', '${Bl}mariadb-client${Az}' y '${Bl}galera-4${Az}'...${Bl}"
                apt-get install -y mariadb-server mariadb-client galera-4
            fi

            echo -e "\n${Az}Habilitando el servicio '${Bl}mariadb${Az}'...${Bl}"
            systemctl enable --now mariadb

            echo -e "\n${Az}Esperando a que MariaDB acepte conexiones...${Bl}"
            for i in $(seq 1 30); do
                if mariadb -e "SELECT 1;" >/dev/null 2>&1; then
                    break
                fi
                sleep 1
            done

            if [[ "${modo_funcionamiento}" != "sin_cluster" ]]; then

                # MARIADB - COMENTAR BIND-ADDRESS DEL FICHERO DEFAULT
                
                echo -e "\n${Az}Comentando '${Bl}bind-address${Az}' en '${Bl}50-server.cnf${Az}'...${Bl}"
                sed -i -E 's/^([[:space:]]*)bind-address([[:space:]]*=)/#\1bind-address\2/' /etc/mysql/mariadb.conf.d/50-server.cnf

                # MARIADB - CONFIGURAR EL CLÚSTER

                echo -e "\n${Az}Configurando el clúster de '${Bl}galera-4${Az}' en '${Bl}99-galera-test.cnf${Az}'...${Bl}"
                cat <<EOF > /etc/mysql/mariadb.conf.d/99-galera-test.cnf
[mariadb]
binlog_format=ROW
default_storage_engine=InnoDB
innodb_autoinc_lock_mode=2
bind-address=0.0.0.0

wsrep_on=ON
wsrep_provider=/usr/lib/galera/libgalera_smm.so
wsrep_cluster_name="galera_cluster_pelican"
wsrep_cluster_address="gcomm://${ips_cluster}"
wsrep_node_name="${nombre_nodo_cluster}"
wsrep_node_address="${ip_en_netbird}"
wsrep_sst_method=rsync
EOF

                echo -e "\n${Az}Deteniendo el servicio '${Bl}mariadb${Az}'...${Bl}"
                systemctl stop mariadb

                if [[ "${modo_funcionamiento}" == "master" ]]; then
                    galera_new_cluster
                else
                    systemctl start mariadb
                fi

                echo -e "\n${Az}Verificación del clúster:${Bl}"
                mariadb -e "SHOW STATUS LIKE 'wsrep_cluster_size'; SHOW STATUS LIKE 'wsrep_cluster_status'; SHOW STATUS LIKE 'wsrep_local_state_comment';"

            fi

            # MARIADB - CREAR LOS ROLES SOLO EN EL MASTER

            if [[ "${modo_funcionamiento}" == "master" || "${modo_funcionamiento}" == "sin_cluster" ]]; then

                echo -e "\n${Az}Creando la base de datos '${Bl}pelican${Az}'...${Bl}"
                mariadb -e "CREATE DATABASE IF NOT EXISTS pelican CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"

                echo -e "\n${Az}Creando el usuario '${Bl}pelican${Az}'...${Bl}"
                mariadb -e "CREATE USER IF NOT EXISTS 'pelican'@'%' IDENTIFIED BY '$passwd_pelican';"
                mariadb -e "CREATE USER IF NOT EXISTS 'pelican'@'localhost' IDENTIFIED BY '$passwd_pelican';"

                echo -e "\n${Az}Asignando todos los permisos al usuario '${Bl}pelican${Az}' en '${Bl}pelican${Az}'...${Bl}"
                mariadb -e "GRANT ALL PRIVILEGES ON pelican.* TO 'pelican'@'%';"
                mariadb -e "GRANT ALL PRIVILEGES ON pelican.* TO 'pelican'@'localhost';"

                echo -e "\n${Az}Recargando los privilegios de '${Bl}mariadb${Az}'...${Bl}"
                mariadb -e "FLUSH PRIVILEGES;"

            fi

            echo -e "\n${Az}Configurando que '${Bl}netbird${Az}' se inicie antes que '${Bl}mariadb${Az}'...${Bl}"
            mkdir -p /etc/systemd/system/mariadb.service.d
            cat <<'EOF' > /etc/systemd/system/mariadb.service.d/netbird.conf
[Unit]
After=netbird.service network-online.target
Wants=netbird.service

[Service]
Restart=on-failure
RestartSec=10s
EOF

            echo -e "\n${Az}Recargando la configuración del sistema...${Bl}"
            systemctl daemon-reload

            if [[ "${modo_funcionamiento}" == "solo_voto" ]]; then
                continue # No se instala el panel asi que termina aquí (para el ct en coruna1)
            fi

            ##############################################################
            # EMPIEZA LA INSTALACIÓN DEL PANEL
            ##############################################################

            echo ""
            read -p "Pulse ENTER para continuar con la instalación del panel: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            clear

            read -rp "IP local de este panel: " ip_local_panel; [[ -z "${ip_local_panel// /}" || "${ip_local_panel}" == "exit" ]] && continue

            # DEPENDENCIAS

            echo -e "\n${Az}Actualizando el repositorio de APT...${Bl}"
            apt-get update

            echo -e "\n${Az}Instalando las dependencias '${Bl}ca-certificates${Az}', '${Bl}gnupg${Az}', '${Bl}lsb-release${Az}', '${Bl}apt-transport-https${Az}', '${Bl}tar${Az}', '${Bl}unzip${Az}' y '${Bl}nginx${Az}'...${Bl}"
            apt-get install -y curl ca-certificates gnupg lsb-release apt-transport-https tar unzip nginx
            
            echo -e "\n${Az}Añadiendo repositorios en el sistema...${Bl}"
            mkdir -p /etc/apt/keyrings
            curl -fsSL https://packages.sury.org/php/apt.gpg -o /etc/apt/keyrings/sury-php.gpg
            echo "deb [signed-by=/etc/apt/keyrings/sury-php.gpg] https://packages.sury.org/php/ $(lsb_release -sc) main" > /etc/apt/sources.list.d/sury-php.list

            echo -e "\n${Az}Actualizando el repositorio de APT...${Bl}"
            apt-get update

            echo -e "\n${Az}Instalando la dependencia '${Bl}php8.5${Az}'...${Bl}"
            apt-get install -y php8.5 php8.5-{gd,mysql,mbstring,bcmath,xml,curl,zip,intl,sqlite3,fpm}

            # CREAR CARPETAS Y PANEL

            echo -e "\n${Az}Creando la carpeta '${Bl}/var/www/pelican${Az}'...${Bl}"
            mkdir -p /var/www/pelican
            cd /var/www/pelican

            echo -e "\n${Az}Descargando y descomprimiendo el panel...${Bl}"
            curl -L https://github.com/pelican/panel/releases/latest/download/panel.tar.gz | tar -xzv

            # COMPOSER

            echo -e "\n${Az}Instalando '${Bl}composer${Az}'...${Bl}"
            curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer
            COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader

            # NGINX

            echo -e "\n${Az}Habilitando el servicio de '${Bl}nginx${Az}'...${Bl}"
            systemctl enable --now nginx

            echo -e "\n${Az}Configurando el panel con HTTP en '${Bl}nginx${Az}'...${Bl}"
            rm -f /etc/nginx/sites-enabled/default
            mkdir -p /etc/nginx/sites-available /etc/nginx/sites-enabled
            cat <<'EOF' > /etc/nginx/sites-available/pelican.conf
server {
    listen 80;
    server_name __SERVER_NAME__;
    root /var/www/pelican/public;
    index index.html index.htm index.php;
    charset utf-8;
    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }
    location = /favicon.ico { access_log off; log_not_found off; }
    location = /robots.txt  { access_log off; log_not_found off; }
    access_log off;
    error_log  /var/log/nginx/pelican.app-error.log error;
    # allow larger file uploads and longer script runtimes
    client_max_body_size 100m;
    client_body_timeout 120s;
    sendfile off;
    location ~ \.php$ {
        fastcgi_split_path_info ^(.+\.php)(/.+)$;
        fastcgi_pass unix:/run/php/php8.5-fpm.sock;
        fastcgi_index index.php;
        include fastcgi_params;
        fastcgi_param HTTP_X_FORWARDED_PROTO https;
        fastcgi_param HTTP_X_FORWARDED_FOR $proxy_add_x_forwarded_for;
        fastcgi_param PHP_VALUE "upload_max_filesize = 100M \n post_max_size=100M";
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        fastcgi_param HTTP_PROXY "";
        fastcgi_intercept_errors off;
        fastcgi_buffer_size 16k;
        fastcgi_buffers 4 16k;
        fastcgi_connect_timeout 300;
        fastcgi_send_timeout 300;
        fastcgi_read_timeout 300;
    }
    location ~ /\.ht {
        deny all;
    }
}
EOF
            sed -i "s|__SERVER_NAME__|${ip_local_panel}|g" /etc/nginx/sites-available/pelican.conf
            ln -sf /etc/nginx/sites-available/pelican.conf /etc/nginx/sites-enabled/pelican.conf

            echo -e "\n${Az}Comprobando al sintaxis de '${Bl}/etc/nginx/sites-enabled/pelican.conf${Az}'...${Bl}"
            nginx -t

            # MODIFICAR memory_limit EN PHP

            echo -e "\n${Az}Modificando '${Bl}memory_limit${Az}' a '${Bl}1G${Az}'...${Bl}"
            for ini_file in /etc/php/8.5/fpm/php.ini /etc/php/8.5/cli/php.ini; do
                if [ -f "${ini_file}" ]; then
                    sed -i -E 's/^[;[:space:]]*memory_limit[[:space:]]*=.*/memory_limit = 1G/' "${ini_file}"
                    grep -qE '^[[:space:]]*memory_limit[[:space:]]*=' "${ini_file}" || echo 'memory_limit = 1G' >> "${ini_file}"
                fi
            done

            pool_file="/etc/php/8.5/fpm/pool.d/www.conf"
            if [ -f "${pool_file}" ]; then
                sed -i -E '/^[;[:space:]]*php_admin_value\[memory_limit\][[:space:]]*=/d' "${pool_file}"
                echo 'php_admin_value[memory_limit] = 1G' >> "${pool_file}"
            fi

            echo -e "\n${Az}Verificando configuración de PHP 8.5 FPM...${Bl}"
            php-fpm8.5 -tt

            echo -e "\n${Az}Recargando el servicio '${Bl}php8.5-fpm${Az}'...${Bl}"
            systemctl reload php8.5-fpm

            # .ENV

            if [[ $modo_funcionamiento == "master" || $modo_funcionamiento == "sin_cluster" ]]; then
                echo -e "\n${Az}Iniciando el script de configuración de '${Bl}artisan${Az}'. Porfavor, configure lo siguiente:${Bl}"
                echo -e "\n${Az}  -  '${Bl}Application URL${Az}' = '${Bl}https://(dominio del worker de cloudflare)${Az}'.${Bl}"
                echo ""
                cd /var/www/pelican
                php artisan p:environment:setup

                echo -e "\n${Az}Configurando '${Bl}TRUSTED_PROXIES${Az}' en '${Bl}/var/www/pelican/.env${Az}'...${Bl}"
                if grep -qE '^[[:space:]]*TRUSTED_PROXIES[[:space:]]*=' /var/www/pelican/.env; then
                    sed -i -E 's/^[[:space:]]*TRUSTED_PROXIES[[:space:]]*=[[:space:]]*(""|'\'''\''|[[:space:]]*)$/TRUSTED_PROXIES=*/' /var/www/pelican/.env
                else
                    printf '\nTRUSTED_PROXIES=*\n' >> /var/www/pelican/.env
                fi

                echo -e "\n${Az}Limpiando la caché de '${Bl}artisan${Az}'...${Bl}"
                su -s /bin/bash www-data -c "php artisan config:clear"
                
            elif [[ $modo_funcionamiento == "replica" ]]; then
                echo -e "\n${Az}Obteniendo el fichero '${Bl}.env${Az}' del master con '${Bl}scp${Az}'...${Bl}"
                read -p "Cuando hayas permitido el acceso de ROOT en SSH, pulse ENTER para utilizar SCP: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
                scp root@${ip_master_cluster}:/var/www/pelican/.env /var/www/pelican/ || {
                    echo -e "${Ne}Error:\n  ${Ro_}No se pudo copiar el fichero .env desde el nodo master mediante SCP.${Bl}"
                    read -p "Pulse ENTER para volver al menú: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
                    continue
                }

            fi

            echo -e "\n${Az}Limpiando la caché de configuración de '${Bl}artisan${Az}'...${Bl}"
            cd /var/www/pelican
            php artisan config:clear

            # CRONTAB

            echo -e "\n${Az}Iniciando el script de configuración de '${Bl}queue-service${Az}'. Porfavor, configure lo siguiente:${Bl}"
            echo -e "\n${Az}  -  '${Bl}Queue worker service name${Az}' = '${Bl}pelican-queue${Az}'.${Bl}"
            echo -e "\n${Az}  -  '${Bl}Webserver User${Az}' = '${Bl}www-data${Az}'.${Bl}"
            echo -e "\n${Az}  -  '${Bl}Webserver Group${Az}' = '${Bl}www-data${Az}'.${Bl}"
            CRON_PELICAN="* * * * * php /var/www/pelican/artisan schedule:run >> /dev/null 2>&1"
            CURRENT_CRON="$(crontab -l -u www-data 2>/dev/null || true)"
            if ! printf '%s\n' "${CURRENT_CRON}" | grep -qF "${CRON_PELICAN}"; then
                { printf '%s\n' "${CURRENT_CRON}" | sed '/^[[:space:]]*$/d'; printf '%s\n' "${CRON_PELICAN}"; } | crontab -u www-data -
            fi
            php /var/www/pelican/artisan p:environment:queue-service

            # CRONTAB - CONFIGURAR UN WATCHER PARA QUE SI EL MASTER CAE, LA REPLICA EMPIEZA A EJECUTAR JOBS DE LA BD

            if [[ "${modo_funcionamiento}" == "replica" ]]; then
                echo -e "\n${Az}Deshabilitando el servicio '${Bl}pelican-queue${Az}'...${Bl}"
                systemctl disable --now pelican-queue

                cat <<'EOF' > /usr/local/bin/pelican-failover-watch.sh
#!/usr/bin/env bash
set -u

PANEL_URL="https://__PANEL_MASTER_DOMINIO__/"
MASTER_NB_IP="__MASTER_IP__"
CRON_LINE="* * * * * php /var/www/pelican/artisan schedule:run >> /dev/null 2>&1"

STATE_DIR="/var/lib/pelican-failover"
STATE_FILE="${STATE_DIR}/state"
FAIL_FILE="${STATE_DIR}/fails"
OK_FILE="${STATE_DIR}/oks"

FAIL_THRESHOLD=3
OK_THRESHOLD=3

mkdir -p "${STATE_DIR}"

enable_local_workers() {
    systemctl start pelican-queue 2>/dev/null || true
    current_cron="$(crontab -u www-data -l 2>/dev/null || true)"
    if ! printf '%s\n' "${current_cron}" | grep -qF "${CRON_LINE}"; then
        { printf '%s\n' "${current_cron}" | sed '/^[[:space:]]*$/d'; printf '%s\n' "${CRON_LINE}"; } | crontab -u www-data -
    fi
    logger -t pelican-failover "malaga1 caído: activados pelican-queue y cron en almeria1."
}

disable_local_workers() {
    systemctl stop pelican-queue 2>/dev/null || true
    current_cron="$(crontab -u www-data -l 2>/dev/null || true)"
    if printf '%s\n' "${current_cron}" | grep -qF "${CRON_LINE}"; then
        printf '%s\n' "${current_cron}" | grep -vF "${CRON_LINE}" | crontab -u www-data - || true
    fi
    logger -t pelican-failover "malaga1 recuperado: desactivados pelican-queue y cron en almeria1."
}

http_code="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 6 --connect-timeout 4 "${PANEL_URL}" 2>/dev/null || echo "000")"
ping_ok=0
if ping -c 2 -W 2 "${MASTER_NB_IP}" >/dev/null 2>&1; then
    ping_ok=1
fi

# Caído si el túnel da 000/5xx Y tampoco responde el ping a NetBird (o si el túnel da 5xx repetido)
master_down=0
if [[ "${http_code}" == "000" || "${http_code}" =~ ^5[0-9]{2}$ ]]; then
    if [[ "${ping_ok}" -eq 0 ]]; then
        master_down=1
    else
        # Si hay ping pero 5xx, cuenta como fallo parcial solo si persiste
        master_down=1
    fi
fi

current_state="$(cat "${STATE_FILE}" 2>/dev/null || echo "standby")"

if [[ "${master_down}" -eq 1 ]]; then
    fails=$(( $(cat "${FAIL_FILE}" 2>/dev/null || echo 0) + 1 ))
    echo "${fails}" > "${FAIL_FILE}"
    echo "0" > "${OK_FILE}"
    if [[ "${current_state}" != "active" ]] && (( fails >= FAIL_THRESHOLD )); then
        enable_local_workers
        echo "active" > "${STATE_FILE}"
    fi
else
    oks=$(( $(cat "${OK_FILE}" 2>/dev/null || echo 0) + 1 ))
    echo "${oks}" > "${OK_FILE}"
    echo "0" > "${FAIL_FILE}"
    if [[ "${current_state}" != "standby" ]] && (( oks >= OK_THRESHOLD )); then
        disable_local_workers
        echo "standby" > "${STATE_FILE}"
    fi
fi
EOF
                dominio_limpio="${dominio_master_panel#https://}"; dominio_limpio="${dominio_limpio#http://}"; dominio_limpio="${dominio_limpio%/}"; sed -i "s|__PANEL_MASTER_DOMINIO__|${dominio_limpio}|g" /usr/local/bin/pelican-failover-watch.sh
                sed -i "s|__MASTER_IP__|${ip_master_cluster}|g" /usr/local/bin/pelican-failover-watch.sh
                chmod +x /usr/local/bin/pelican-failover-watch.sh

                echo -e "\n${Az}Creando el servicio '${Bl}pelican-failover-watch${Az}'...${Bl}"
                cat <<'EOF' > /etc/systemd/system/pelican-failover-watch.service
[Unit]
Description=Vigila malaga1 y alterna pelican-queue y cron en almeria1
After=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/pelican-failover-watch.sh
EOF

cat <<'EOF' > /etc/systemd/system/pelican-failover-watch.timer
[Unit]
Description=Ejecuta comprobación de failover de Pelican cada 20s

[Timer]
OnBootSec=30s
OnUnitActiveSec=20s
AccuracySec=2s

[Install]
WantedBy=timers.target
EOF

                echo -e "\n${Az}Habilitando el servicio '${Bl}pelican-failover-watch${Az}'...${Bl}"
                systemctl daemon-reload
                systemctl enable --now pelican-failover-watch.timer

            fi

            # PERMISOS

            echo -e "\n${Az}Asignando permisos...${Bl}"
            chown -R www-data:www-data /var/www/pelican
            chown -R www-data:www-data /var/www/pelican/storage /var/www/pelican/bootstrap/cache
            find /var/www/pelican/storage /var/www/pelican/bootstrap/cache -type d -exec chmod 775 {} +
            find /var/www/pelican/storage /var/www/pelican/bootstrap/cache -type f -exec chmod 664 {} +

            # REINCIAR SERVICIOS

            echo -e "\n${Az}Reiniciando el servicio '${Bl}nginx${Az}'...${Bl}"
            systemctl restart nginx

            echo -e "\n${Az}Recargando el servicio '${Bl}php8.5-fpm${Az}'...${Bl}"
            systemctl reload php8.5-fpm

            # LIMPIAR CACHÉ

            echo -e "\n${Az}Limpiando la caché...${Bl}"
            cd /var/www/pelican
            su -s /bin/bash www-data -c "php artisan optimize:clear"

            # PERMITIR EL ACCESO DE ROOT EN SSH

            if [[ "${modo_funcionamiento}" == "master" ]]; then
                read -p 'Deseas activar el acceso por root a este equipo para poder usar SCP en las réplicas (s/n)? ' permit_root_login; [[ -z "${permit_root_login// /}" || "${permit_root_login}" == "exit" ]] && continue

                if [[ "${permit_root_login}" == "s" ]]; then
                    echo -e "\n${Az}Cambiando la política '${Bl}PermitRootLogin${Az}' a '${Bl}yes${Az}'...${Bl}"
                    sed -i.bak '/^[[:space:]]*#\?[[:space:]]*PermitRootLogin\b/d' /etc/ssh/sshd_config
                    sed -i.bak '/^[[:space:]]*#\?[[:space:]]*PasswordAuthentication\b/d' /etc/ssh/sshd_config
                    echo "PermitRootLogin yes" >> /etc/ssh/sshd_config
                    echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config

                    echo -e "\n${Az}Reiniciando el servicio '${Bl}sshd${Az}'...${Bl}"
                    systemctl restart sshd
                fi
            fi

            # LISTO

            echo -e "\n${Ve}Listo! ${Bl}"

            echo -e "\n${Ne}Pasos para realizar en la terminal del panel:${Az_}"
            echo -e "  1.  Crear un nuevo túnel de Cloudflare con destino el puerto '${Bl}80${Az_}' (HTTP).${Bl}"

            if [[ "${modo_funcionamiento}" == "master" || "${modo_funcionamiento}" == "sin_cluster" ]]; then
                echo -e "\n${Ne}En el instalador web de pelican debes configurar los siguientes valores:${Az_}"
                echo -e "  -  Driver de la base de datos = '${Bl}MariaDB${Az_}'."
                echo -e "  -  Host de la base de datos = '${Bl}127.0.0.1${Az_}'."
                echo -e "  -  Nombre de usuario de la base de datos = '${Bl}pelican${Az_}'."
                echo -e "  -  Nombre de la base de datos = '${Bl}pelican${Az_}'."
                echo -e "  -  Puerto de la base de datos = '${Bl}3306${Az_}'."
                echo -e "  -  Contraseña de la base de datos = '${Bl}${passwd_pelican}${Az_}'."
                echo -e "  -  Controlador de caché = ${Bl}'Filesystem'${Az_}."
                echo -e "  -  Driver de cola = ${Bl}'Database'${Az_} + Seleccionar ${Bl}'He realizado los dos pasos siguientes.'${Az_}."
                echo -e "  -  Driver de sesión = ${Bl}'Filesystem'${Az_}.${Bl}"
            fi

            ;;

        ##############################################################
        # SERVICIOS - PELICAN - MODIFICAR LA CONFIGURACIÓN LOCAL 
        ##############################################################
        2)
            clear

            if [[ ! -f /var/www/pelican/.env ]]; then
                echo -e "${Ne}Error:\n  ${Ro_}No existe el fichero '/var/www/pelican/.env'.${Bl}"
                continue
            fi

            read -p 'Con que editor deseas abrir la configuración? (nano/vi/...) ' editor_texto; [[ -z "${editor_texto// /}" || "${editor_texto}" == "exit" ]] && continue

            echo -e "${Az}Realizando una copia de seguridad de '${Bl}/var/www/pelican/.env${Az}' a '${Bl}/var/www/pelican/.env.bak${Az}'...${Bl}"
            cp /var/www/pelican/.env /var/www/pelican/.env.bak 2>/dev/null

            echo -e "${Az}Abriendo '${Bl}/var/www/pelican/.env${Az}' con '${Bl}${editor_texto}${Az}'...${Bl}"
            $editor_texto /var/www/pelican/.env

            ;;

        ##############################################################
        # SERVICIOS - PELICAN - VERIFICAR EL ESTADO DEL CLÚSTER 
        ##############################################################
        3)
            clear

            echo -e "${Az}Verificando el número de nodos activos en el clúster (${Bl}wsrep_cluster_size${Az})...${Az_}"
            echo -e "  El valor esperado es el número total de nodos en el clúster.${Bl}"
            mariadb -e "SHOW STATUS LIKE 'wsrep_cluster_size';"

            echo -e "\n${Az}Verificando el estado de quórum visto desde este nodo (${Bl}wsrep_cluster_status${Az})...${Az_}"
            echo -e "  El valor esperado es '${Bl}Primary${Az}'.${Bl}"
            mariadb -e "SHOW STATUS LIKE 'wsrep_cluster_status';"

            echo -e "\n${Az}Verificando el estado de la sincronización de los datos (${Bl}wsrep_local_state_comment${Az})...${Az_}"
            echo -e "  El valor esperado es '${Bl}Synced${Az}'.${Bl}"
            mariadb -e "SHOW STATUS LIKE 'wsrep_local_state_comment';"

            ;;

        ##############################################################
        # SERVICIOS - PELICAN - REINICIAR EL CLÚSTER 
        ##############################################################
        4)
            clear

            NODOS=("root@172.16.0.121" "root@172.16.0.122" "root@172.16.0.123")
            SSH_OPTS="-o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new"
            BOOTSTRAP_NODO=""
            DUPLICADOS=0

            for nodo in "${NODOS[@]}"; do
                echo -e "${Az}Deteniendo '${Bl}mariadb${Az}' en el nodo '${Bl}${nodo}${Az}'...${Bl}"
                ssh $SSH_OPTS "$nodo" "systemctl stop mariadb && pkill -9 mariadbd 2>/dev/null || true"
            done

            echo -e "\n${Az}Buscando el nodo con '${Bl}safe_to_bootstrap: 1${Az}'...${Bl}"
            for nodo in "${NODOS[@]}"; do
                busqueda=$(ssh $SSH_OPTS "$nodo" "awk -F': ' '/safe_to_bootstrap/ {print \$2}' /var/lib/mysql/grastate.dat 2>/dev/null || echo 0")
                echo -e "${Az_}  -> $nodo: safe_to_bootstrap=${busqueda:-0}${Bl}"
                if [[ "${busqueda:-0}" == "1" ]]; then
                    if [[ -n "$BOOTSTRAP_NODO" ]]; then
                        echo -e "${Ne}Error:\n  ${Ro_}Más de un nodo tiene '${Bl}safe_to_bootstrap: 1${Ro_}' (${BOOTSTRAP_NODO} y ${nodo}). Abortando por seguridad.${Bl}"
                        DUPLICADOS=1
                        break
                    fi
                    BOOTSTRAP_NODO="$nodo"
                fi
            done

            if [[ "$DUPLICADOS" -eq 1 ]]; then
                read -p "Pulse ENTER para volver al menú: " respuesta_enter
                [[ "${respuesta_enter}" == "exit" ]] && break
                continue
            fi

            if [[ -z "$BOOTSTRAP_NODO" ]]; then
                echo -e "${Ne}Error:\n  ${Ro_}Ningún nodo tiene '${Bl}safe_to_bootstrap: 1${Ro_}'. Revisa '${Bl}/var/lib/mysql/grastate.dat${Ro_}' y el GCache antes de forzar.${Bl}"
                read -p "Pulse ENTER para volver al menú: " respuesta_enter
                [[ "${respuesta_enter}" == "exit" ]] && break
                continue
            fi

            echo -e "\n${Az}Iniciando el clúster en el nodo '${Bl}${BOOTSTRAP_NODO}${Az}'...${Bl}"
            if ! ssh $SSH_OPTS "$BOOTSTRAP_NODO" "galera_new_cluster"; then
                echo -e "${Ne}Error:\n  ${Ro_}Falló galera_new_cluster en ${BOOTSTRAP_NODO}.${Bl}"
                read -p "Pulse ENTER para volver al menú: " respuesta_enter
                [[ "${respuesta_enter}" == "exit" ]] && break
                continue
            fi

            for nodo in "${NODOS[@]}"; do
                [[ "$nodo" == "$BOOTSTRAP_NODO" ]] && continue
                echo -e "\n${Az}Iniciando '${Bl}mariadb${Az}' en el nodo '${Bl}${nodo}${Az}'...${Bl}"
                ssh $SSH_OPTS "$nodo" "systemctl start mariadb"
            done

            echo -e "\n${Az}Verificando estado WSREP en el nodo '${Bl}${BOOTSTRAP_NODO}${Az}'...${Bl}"
            ssh $SSH_OPTS "$BOOTSTRAP_NODO" "mariadb -e \"SHOW STATUS WHERE Variable_name IN ('wsrep_cluster_size','wsrep_cluster_status','wsrep_local_state_comment');\""
            
            ;;

        ##############################################################
        # SERVICIOS - PELICAN - INSTALAR WINGS EN UN CONTENEDOR 
        ##############################################################
        5)
            clear

            echo -e "${Az}Actualizando el repositorio de APT...${Bl}"
            apt-get update

            echo -e "\n${Az}Instalando la dependencia '${Bl}curl${Az}'...${Bl}"
            apt-get install -y curl

            echo -e "${Az}Iniciando el script de instalación (${Bl}community-scripts.org${Az})...${Bl}"
            bash -c "$(curl -fsSL https://raw.githubusercontent.com/community-scripts/ProxmoxVE/main/ct/pelican-wings.sh)"

            echo -e "\n${Ve}Listo! ${Bl}"

            echo -e "\n${Ne}Pasos para realizar en el panel:${Az_}"
            echo -e "  1.  Ir a la sección '${Bl}admin/nodes${Az_}' y pulsar en '${Bl}Crear node${Az_}'."
            echo -e "  2.  Indicar el nombre de dominio, el puerto del daemon / API y seleccionar comunicación sobre '${Bl}HTTPS (SSL)${Az_}'."
            echo -e "  3.  Indicar el puerto dedicado a SFTP."
            echo -e "  4.  Copiar el contenido generado para el fichero '${Bl}/etc/pelican/config.yml${Az_}'.${Bl}"
            
            echo -e "\n${Ne}Pasos para realizar en la terminal del wings:${Az_}"
            echo -e "  1.  Añadir un nuevo fichero (${Bl}/etc/pelican/config.yml${Az_})."
            echo -e "        -  Modificar las rutas donde se situan los ficheros del certificado SSL."
            echo -e "  2.  Reiniciar el servicio '${Bl}wings${Az_}' con '${Bl}systemctl${Az_}'."
            echo -e "  3.  Crear la carpeta '${Bl}/etc/certs${Az_}'."
            echo -e "  4.  Crear el certificado SSL: '${Bl}/etc/certs/fullchain.pem${Az_}' y '${Bl}/etc/certs/privkey.pem${Az_}'."
            echo -e "  5.  Abrir los puertos necesarios en el router.${Bl}"

            ;;

        ##############################################################
        # SERVICIOS - PELICAN - MENÚ
        ##############################################################
        "") omitir_enter=true ;;
        *) echo -e "${Ro}Valor inválido${Bl}" ;;
        
        esac
        ;;

    ##############################################################
    # VPN - NETBIRD
    ##############################################################
    12)
        clear

        esta_instalado=$(command -v netbird $>/dev/null && echo 'Ya está instalado' || echo 'No está instalado')
        ip_actual=$(netbird status 2>/dev/null | grep 'NetBird IP:' | awk '{print $3}')
        version_actual=$(netbird version 2>/dev/null)

        printf "%b\n" \
            " | ${Az}NETBIRD - OPCIONES | NOTA ${Bl}" \
            " | ===================================== | =================" \
                "${Ne}1${Bl} | Instalar y entrar en la red | ${esta_instalado}" \
                "${Ne}2${Bl} | Cambiar la IP de este peer en la red | ${ip_actual}" \
                "${Ne}3${Bl} | Actualizar la versión del servicio | ${version_actual}" \
                "${Ne}4${Bl} | Desinstalar y purgar la configuración" \
                | column --table --separator '|' --keep-empty-lines
        echo ""

        read -p "Opción: ${Am}" var_sec
        echo -e "${Bl}"

        case $var_sec in

        ##############################################################
        # VPN - NETBIRD - INSTALAR Y ENTRAR EN LA RED
        ##############################################################
        1)
            clear

            echo -e "${Ne}Requisitos:${Am_}"
            echo -e "  1.  Debes tener el Set-up key de Netbird."
            echo -e "  2.  Un administrador debe cambiar la IPv4 desde el panel de administración."
            echo -e "  3.  La IPv4 que se vaya a configurar debe estar libre."
            echo -e "  4.  Se debe eliminar del fichero '${Bl}/etc/hosts${Am_}' cualquier registro antiguo.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            read -p 'Set-up key de Netbird: ' llave_netbird; [[ -z "${llave_netbird// /}" || "${llave_netbird}" == "exit" ]] && continue
            read -p 'Nombre que se le asignará en NetBird: ' nombre_equipo; [[ -z "${nombre_equipo// /}" || "${nombre_equipo}" == "exit" ]] && continue

            echo -e "\n${Az}Actualizando el repositorio de APT...${Bl}"
            apt-get update

            echo -e "\n${Az}Instalando la dependencia '${Bl}curl${Az}'...${Bl}"
            apt-get install -y curl

            echo -e "\n${Az}Instalando Netbird mediante un script oficial...${Bl}"
            curl -fsSL https://pkgs.netbird.io/install.sh | bash

            echo -e "\n${Az}Iniciando la conexión con Netbird...${Bl}"
            netbird up --setup-key "${llave_netbird}" --allow-server-ssh --enable-ssh-root --hostname "${nombre_equipo}"

            echo -e "\n${Az}Habilitando el servicio '${Bl}netbird${Az}'...${Bl}"
            systemctl enable --now netbird

            echo -e "\n${Az}Añadiendo los nodos de Proxmox en '${Bl}/etc/hosts${Az}'...${Bl}"
            grep -q "coruna1" /etc/hosts || cat <<EOF >> /etc/hosts
172.16.0.100 coruna1
172.16.0.101 coruna2
172.16.0.102 malaga1
172.16.0.103 almeria1
EOF

            echo -e "\n${Az}Tu IPv4 actual en NetBird es:${Bl}"
            netbird status --ipv4

            echo -e "\n${Am}Cambie ahora la IPv4 de este peer en '${Bl}https://app.netbird.io/peers${Am}', luego puse ENTER:${Bl}"
            read -p '' respuesta_enter

            echo -e "${Az}Reiniciando la conexión con Netbird...${Bl}"
            netbird down
            systemctl restart netbird # Aquí se debería hacer el netbird up automáticamente
            sleep 2

            echo -e "\n${Az}Verificando la conexión con Netbird...${Bl}"
            netbird up --setup-key "${llave_netbird}" --allow-server-ssh --enable-ssh-root --hostname "${nombre_equipo}"

            echo -e "\n${Az}Tu IPv4 actual en NetBird es:${Bl}"
            netbird status --ipv4

            ;;

        ##############################################################
        # VPN - NETBIRD - CAMBIAR LA IP DE ESTE PEER EN LA RED
        ##############################################################
        2)
            clear

            echo -e "${Ne}Requisitos:${Am_}"
            echo -e "  1.  Un administrador debe cambiar la IPv4 desde el panel de administración."
            echo -e "  2.  La IPv4 que se vaya a configurar debe estar libre."
            echo -e "  3.  Se debe eliminar del fichero '${Bl}/etc/hosts${Am_}' cualquier registro antiguo.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            echo -e "${Az}Tu IPv4 actual en NetBird es:${Bl}"
            netbird status --ipv4

            echo -e "\n${Am}Cambie ahora la IPv4 de este peer en '${Bl}https://app.netbird.io/peers${Am}', luego puse ENTER:${Bl}"
            read -p '' respuesta_enter

            echo -e "${Az}Reiniciando la conexión con Netbird...${Bl}"
            netbird down
            systemctl restart netbird # Aquí se debería hacer el netbird up automáticamente
            sleep 2

            echo -e "\n${Az}Tu IPv4 actual en NetBird es:${Bl}"
            netbird status --ipv4

            ;;

        ##############################################################
        # VPN - NETBIRD - ACTUALIZAR LA VERSIÓN DEL SERVICIO
        ##############################################################
        3)
            clear

            echo -e "${Ne}Importante:${Am_}"
            echo -e "  -  La conexión a la red de NetBird será interrumpida si hay una nueva versión disponible."
            echo -e "  -  Si se requiere, se deberá autentificar manualmente a la red.${Bl}"
            echo -e ""

            echo -e "${Az}Versión del servicio '${Bl}netbird${Az}' antes de la actualización:${Bl}"
            netbird version

            echo -e "\n${Az}Actualizando el paquete '${Bl}netbird${Az}'...${Bl}"
            apt-get install --only-upgrade -y netbird

            echo -e "\n${Az}Verificando la versión del servicio '${Bl}netbird${Az}'...${Bl}"
            netbird version

            ;;

        ##############################################################
        # VPN - NETBIRD - DESINSTALAR Y PURGAR LA CONFIGURACIÓN
        ##############################################################
        4)
            clear

            read -p "${Ro_}¿Estás seguro de querer desinstalar Netbird? (s/${Ro}n${Ro_}): ${Bl}" verificacion1; [[ "$verificacion1" != "s" && "$verificacion1" != "S" ]] && continue

            echo -e "\n${Az}Desconectando el peer de la red...${Bl}"
            netbird down

            echo -e "\n${Az}Quitando el peer de la red...${Bl}"
            netbird deregister

            echo -e "\n${Az}Deteniendo el servicio '${Bl}netbird${Az}'...${Bl}"
            systemctl stop netbird
            systemctl disable netbird

            echo -e "\n${Az}Desinstalando mediante APT el paquete '${Bl}netbird${Az}'...${Bl}"
            apt-get remove --purge netbird -y

            echo -e "\n${Az}Eliminando el repositorio y la clave GPG...${Bl}"
            rm -f /etc/apt/sources.list.d/netbird.list
            rm -f /usr/share/keyrings/netbird-archive-keyring.gpg

            echo -e "\n${Az}Borrando los ficheros y carpetas de configuración...${Bl}"
            rm -rf /etc/netbird
            rm -rf /var/lib/netbird
            rm -rf /var/log/netbird
            rm -rf ~/.config/netbird
            rm -rf ~/.netbird

            ;;

        ##############################################################
        # VPN - NETBIRD - MENÚ
        ##############################################################
        "") omitir_enter=true ;;
        *) echo -e "${Ro}Valor inválido${Bl}" ;;
        
        esac
        ;;

    ##############################################################
    # VPN - OPENVPN
    ##############################################################
    13)
        clear

        printf "%b\n" \
            " | ${Az}OPENVPN - OPCIONES ${Bl}" \
            " | ======================================" \
                "${Ne}1${Bl} | Crear un CT y ejecutar openvpn-install" \
                "${Ne}2${Bl} | Solo ejecutar openvpn-install" \
                | column --table --separator '|' --keep-empty-lines
        echo ""

        read -p "Opción: ${Am}" var_sec
        echo -e "${Bl}"

        case $var_sec in

        ##############################################################
        # VPN - OPENVPN - CREAR Y CONFIGURAR UN CONTENEDOR
        ##############################################################
        1)
            clear

            read -p 'ID para asignar al CT: ' id_ct; [[ -z "${id_ct// /}" || "${id_ct}" == "exit" ]] && continue
            read -p 'Nombre para asignar al CT (a-z; 0-9; -): ' name_ct; [[ -z "${name_ct// /}" || "${name_ct}" == "exit" ]] && continue
            read -p 'Storage donde se guardará la plantilla: ' storage_name_template; [[ -z "${storage_name_template// /}" || "${storage_name_template}" == "exit" ]] && continue
            read -p 'Storage donde se guardará el disco del CT: ' storage_name_ct; [[ -z "${storage_name_ct// /}" || "${storage_name_ct}" == "exit" ]] && continue
            read -p 'Cantidad de GigaBytes de disco para asignar al CT: ' ct_gigabytes; [[ -z "${ct_gigabytes// /}" || "${ct_gigabytes}" == "exit" ]] && continue
            
            echo -e ""
            read -p 'Dirección IPv4/Máscara CIDR: ' ip_address; [[ -z "${ip_address// /}" || "${ip_address}" == "exit" ]] && continue
            read -p 'Dirección IPv4 del Gateway: ' gateway_address; [[ -z "${gateway_address// /}" || "${gateway_address}" == "exit" ]] && continue

            template="debian-13-standard_13.6-1_amd64.tar.zst"

            echo -e "\n${Az}Descargando la plantilla '${Bl}${template}${Az}'...${Bl}"
            if ! pveam list "${storage_name_template}" | grep -q "${template}"; then
                pveam update
                pveam download "${storage_name_template}" "${template}"
            fi

            echo -e "\n${Az}Creando el CT usando la plantilla descargada...${Bl}"
            pct create "${id_ct}" "${storage_name_template}":vztmpl/"${template}" \
                --unprivileged 1 -features nesting=1 \
                --net0 name=eth0,bridge=vmbr0,firewall=0,ip="${ip_address}",gw="${gateway_address}",type=veth \
                --nameserver 1.1.1.1 \
                --onboot 1 \
                --hostname "${name_ct}" \
                --rootfs "${storage_name_ct}":"${ct_gigabytes}"

            echo -e "\n${Az}Editando el fichero '${Bl}/dev/net/tun${Az}'...${Bl}"
            conf="/etc/pve/lxc/${id_ct}.conf"
            grep -qxF "lxc.cgroup2.devices.allow: c 10:200 rwm" "${conf}" || echo "lxc.cgroup2.devices.allow: c 10:200 rwm" >> "${conf}"
            grep -qxF "lxc.mount.entry: /dev/net dev/net none bind,create=dir" "${conf}" || echo "lxc.mount.entry: /dev/net dev/net none bind,create=dir" >> "${conf}"
            if [[ -e /dev/net/tun ]]; then
                chown 100000:100000 /dev/net/tun
                ls -l /dev/net/tun
            fi

            echo -e "\n${Az}Iniciando el CT...${Bl}"
            pct start "${id_ct}"

            echo -e "\n${Az}Instalando las dependencias en el CT...${Bl}"
            pct exec "${id_ct}" -- apt-get update
            pct exec "${id_ct}" -- apt-get dist-upgrade -y
            pct exec "${id_ct}" -- apt-get install -y openvpn git
            pct exec "${id_ct}" -- git clone https://github.com/Nyr/openvpn-install /root/openvpn-install

            clear
            echo -e "\n${Az}Asigne una contraseña para el usuario '${Bl}root${Az}'...${Bl}"
            pct exec "${id_ct}" -- passwd root

            echo -e "\n${Az}Iniciando el instalador de OpenVPN...${Bl}"
            pct exec "${id_ct}" -- bash -c "cd /root/openvpn-install && bash openvpn-install.sh"

            clear
            echo -e "${Az}Verificando el servicio de '${Bl}openvpn${Az}'...${Bl}"
            pct exec "${id_ct}" -- systemctl | grep openvpn

            echo -e "\n${Az}Verificando el puerto de '${Bl}openvpn${Az}'...${Bl}"
            pct exec "${id_ct}" -- ps aux | grep vpn

            ;;

        ##############################################################
        # VPN - OPENVPN - EJECUTAR OPENVPN-INSTALL
        ##############################################################
        2)
            clear

            echo -e "${Az}Creando la carpeta '${Bl}/root/openvpn-install/${Az}'...${Bl}"
            mkdir -p /root/openvpn-install/

            echo -e "\n${Az}Descargando el script en '${Bl}/root/openvpn-install/openvpn-install.sh${Az}'...${Bl}"
            wget --no-cache -O /root/openvpn-install/openvpn-install.sh https://raw.githubusercontent.com/Nyr/openvpn-install/refs/heads/master/openvpn-install.sh
            
            echo -e "${Az}Asignando permisos de ejecución al script '${Bl}/root/openvpn-install/openvpn-install.sh${Az}'...${Bl}"
            chmod +x /root/openvpn-install/openvpn-install.sh

            echo -e "\n${Am}Importante:${Bl}"
            echo -e "${Am_}  -  Al acabar de configurar el script, copie el perfil '${Bl}.ovpn${Am_}' creado.${Bl}"
            echo -e ""
            read -p "Pulse ENTER para continuar con el programa: " respuesta_enter; [[ "${respuesta_enter}" == "exit" ]] && continue
            echo -e ""

            echo -e "\n${Az}Ejecutando el script '${Bl}/root/openvpn-install/openvpn-install.sh${Az}' mediante '${Bl}bash${Az}'...${Bl}"
            bash /root/openvpn-install/openvpn-install.sh

            ;;

        ##############################################################
        # VPN - OPENVPN - MENÚ
        ##############################################################
        "") omitir_enter=true ;;
        *) echo -e "${Ro}Valor inválido${Bl}" ;;
        
        esac
        ;;

    ##############################################################
    # FIN DEL SWITCH CASE
    ##############################################################

    *) echo -e "${Ro}Valor inválido${Bl}" ;;
    esac

    echo ""

    if [[ $omitir_enter == false ]]; then
        read -p "Pulse ENTER para reiniciar el programa: " _
    fi

done
