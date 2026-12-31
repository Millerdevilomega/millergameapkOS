#!/bin/bash
# ==============================================================================
# MILLERGAMEAPK - Centro de Control para R36S
# Menu interactivo en espanol con navegacion por cruceta y botones
# ==============================================================================
CURR_TTY="/dev/tty1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYS_DIR="$SCRIPT_DIR/millergameapk_sys"

# Habilitar controles gamepad en consola si gptokeyb esta disponible
export TERM=linux
if [ -e "$CURR_TTY" ]; then
  sudo chmod 666 "$CURR_TTY" 2>/dev/null || true
fi

DIALOG="dialog"
command -v dialog >/dev/null 2>&1 || DIALOG="whiptail"

show_monitor() {
  local temp_raw temp_c mem_info root_free roms_free ip_addr bat_cap host_nm
  temp_raw=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo 0)
  temp_c=$((temp_raw / 1000))
  mem_info=$(free -m | awk 'NR==2{printf "%s MB / %s MB", $3, $2}')
  root_free=$(df -h / | awk 'NR==2{print $4 " libres de " $2}')
  roms_free=$(df -h /roms 2>/dev/null | awk 'NR==2{print $4 " libres de " $2}')
  [ -z "$roms_free" ] && roms_free="No montado"
  ip_addr=$(hostname -I 2>/dev/null | awk '{print $1}')
  [ -z "$ip_addr" ] && ip_addr="Desconectado"
  bat_cap=$(cat /sys/class/power_supply/battery/capacity 2>/dev/null || echo "N/D")
  host_nm=$(hostname 2>/dev/null || echo "MILLERGAMEAPK")

  $DIALOG --title "MILLERGAMEAPK - Monitor del Sistema" --msgbox \
"Sistema:     $host_nm OS
Temperatura: ${temp_c} C
Bateria:     ${bat_cap}%
Memoria RAM: $mem_info
Wi-Fi IP:    $ip_addr
Particion /: $root_free
EASYROMS:    $roms_free" 15 54
}

backup_saves() {
  local bdir="/roms/backup"
  mkdir -p "$bdir"
  local stamp=$(date '+%Y%m%d_%H%M')
  local out="$bdir/millergameapk_saves_${stamp}.tar.gz"
  $DIALOG --infobox "Respaldando partidas guardadas (.srm, .sav, .state)...\nEspera un momento..." 5 54
  find /roms -maxdepth 3 \( -name "*.srm" -o -name "*.sav" -o -name "*.state*" -o -name "*.dsv" -o -name "*.eep" -o -name "*.sra" \) -print0 2>/dev/null | \
    tar --null -czf "$out" --files-from - 2>/dev/null
  if [ -f "$out" ]; then
    local sz=$(du -h "$out" | awk '{print $1}')
    $DIALOG --title "Respaldo Completo" --msgbox "Partidas guardadas respaldadas en:\n$out\nTamano: $sz" 9 54
  else
    $DIALOG --title "Respaldo" --msgbox "No se encontraron partidas guardadas para respaldar." 7 50
  fi
}

quick_junk_clean() {
  $DIALOG --infobox "Limpiando archivos basura (._*, .DS_Store, Thumbs.db, logs)..." 5 54
  find /roms -name "._*" -o -name ".DS_Store" -o -name "Thumbs.db" -delete 2>/dev/null || true
  rm -rf /tmp/*.log /home/ark/.cache/thumbnails/* 2>/dev/null || true
  sync
  $DIALOG --title "Limpieza Rapida" --msgbox "Archivos basura y caches temporales eliminados con exito." 7 52
}

while true; do
  CHOICE=$($DIALOG --clear --backtitle "MILLERGAMEAPK OS - Centro de Control R36S" \
    --title " MENU MILLERGAMEAPK " \
    --menu "Usa la cruceta y A para elegir una opcion:" 18 58 9 \
    "1" "Activar Perfil MILLERGAMEAPK (Tema + Espanol)" \
    "2" "Limpieza y Optimizacion Pro (Conserva Espanol)" \
    "3" "Instalar Hotkeys Mejorados" \
    "4" "Monitor del Sistema (Temp, Wi-Fi, Espacio)" \
    "5" "Respaldo Rapido de Partidas (Saves)" \
    "6" "Limpieza Rapida de Basura y Caches" \
    "7" "Probador de Joysticks (Analog Tester)" \
    "8" "Reiniciar EmulationStation" \
    "0" "Salir al Menu Principal" \
    3>&1 1>&2 2>&3)

  [ $? -ne 0 ] && break
  case "$CHOICE" in
    1)
      clear
      sudo bash "$SYS_DIR/apply_millergameapk.sh"
      echo ""
      read -n 1 -s -r -p "Presiona cualquier boton para volver..."
      ;;
    2)
      clear
      sudo bash "$SYS_DIR/dArkOSen_cleanup_es.sh"
      echo ""
      read -n 1 -s -r -p "Presiona cualquier boton para volver..."
      ;;
    3)
      if [ -f "$SYS_DIR/install_new_hotkeys.sh" ]; then
        clear
        sudo bash "$SYS_DIR/install_new_hotkeys.sh"
        echo ""
        read -n 1 -s -r -p "Presiona cualquier boton para volver..."
      else
        $DIALOG --msgbox "No se encontro install_new_hotkeys.sh" 6 44
      fi
      ;;
    4) show_monitor ;;
    5) backup_saves ;;
    6) quick_junk_clean ;;
    7)
      TESTER="/roms/ports/r36sportsbrstore/tools/R36S_Analog_Tester.sh"
      if [ -f "$TESTER" ]; then
        bash "$TESTER"
      else
        $DIALOG --msgbox "No se encontro R36S_Analog_Tester.sh en ports." 6 50
      fi
      ;;
    8)
      $DIALOG --infobox "Reiniciando EmulationStation..." 4 40
      sleep 1
      sudo systemctl restart emulationstation 2>/dev/null || killall emulationstation 2>/dev/null
      exit 0
      ;;
    0) break ;;
  esac
done
clear
