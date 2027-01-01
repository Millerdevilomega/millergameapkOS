#!/bin/bash
# ==============================================================================
# millergameapkOS v1.1 - Centro de Control para R36S
# Menu interactivo en espanol con Modo Turbo Ports, Diagnostico y Herramientas
# ==============================================================================
CURR_TTY="/dev/tty1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYS_DIR="$SCRIPT_DIR/millergameapk_sys"
PERF_SH="$SYS_DIR/millergameapk_perf.sh"

export TERM=linux
if [ -e "$CURR_TTY" ]; then
  sudo chmod 666 "$CURR_TTY" 2>/dev/null || true
fi

DIALOG="dialog"
command -v dialog >/dev/null 2>&1 || DIALOG="whiptail"

show_perf_diag() {
  local info
  if [ -f "$PERF_SH" ]; then
    info="$(sudo bash "$PERF_SH" status 2>/dev/null)"
  else
    info="No se encontro millergameapk_perf.sh"
  fi
  $DIALOG --title "millergameapkOS v1.1 - Diagnostico" --msgbox "$info" 15 54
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
  CHOICE=$($DIALOG --clear --backtitle "millergameapkOS v1.1 - Centro de Control R36S" \
    --title " CENTRO DE CONTROL MILLERGAMEAPK OS " \
    --menu "Usa la cruceta y A para elegir una opcion:" 20 60 11 \
    "1" "Modo TURBO PORTS (CPU+GPU+DMC al maximo + ZRAM)" \
    "2" "Modo EQUILIBRADO (Bateria y temperatura fresca)" \
    "3" "Diagnostico de Rendimiento (ZRAM, Temp, Runtimes)" \
    "4" "Activar Perfil millergameapkOS (Tema + Espanol)" \
    "5" "Limpieza y Optimizacion Pro (Conserva Espanol)" \
    "6" "Instalar Hotkeys Mejorados" \
    "7" "Respaldo Rapido de Partidas (Saves)" \
    "8" "Limpieza Rapida de Basura y Caches" \
    "9" "Probador de Joysticks (Analog Tester)" \
    "10" "Reiniciar EmulationStation" \
    "0" "Salir al Menu Principal" \
    3>&1 1>&2 2>&3)

  [ $? -ne 0 ] && break
  case "$CHOICE" in
    1)
      OUT="$(sudo bash "$PERF_SH" turbo 2>&1)"
      $DIALOG --title "Modo Turbo Ports" --msgbox "$OUT\n\nRecomendado antes de abrir ports pesados (Cuphead, Blasphemous, GTA SA)." 10 54
      ;;
    2)
      OUT="$(sudo bash "$PERF_SH" balanced 2>&1)"
      $DIALOG --title "Modo Equilibrado" --msgbox "$OUT\n\nIdeal para consolas retro y maxima duracion de bateria." 10 54
      ;;
    3) show_perf_diag ;;
    4)
      clear
      sudo bash "$SYS_DIR/apply_millergameapk.sh"
      echo ""
      read -n 1 -s -r -p "Presiona cualquier boton para volver..."
      ;;
    5)
      clear
      sudo bash "$SYS_DIR/dArkOSen_cleanup_es.sh"
      echo ""
      read -n 1 -s -r -p "Presiona cualquier boton para volver..."
      ;;
    6)
      if [ -f "$SYS_DIR/install_new_hotkeys.sh" ]; then
        clear
        sudo bash "$SYS_DIR/install_new_hotkeys.sh"
        echo ""
        read -n 1 -s -r -p "Presiona cualquier boton para volver..."
      else
        $DIALOG --msgbox "No se encontro install_new_hotkeys.sh" 6 44
      fi
      ;;
    7) backup_saves ;;
    8) quick_junk_clean ;;
    9)
      TESTER="/roms/ports/r36sportsbrstore/tools/R36S_Analog_Tester.sh"
      if [ -f "$TESTER" ]; then
        bash "$TESTER"
      else
        $DIALOG --msgbox "No se encontro R36S_Analog_Tester.sh en ports." 6 50
      fi
      ;;
    10)
      $DIALOG --infobox "Reiniciando EmulationStation..." 4 40
      sleep 1
      sudo systemctl restart emulationstation 2>/dev/null || killall emulationstation 2>/dev/null
      exit 0
      ;;
    0) break ;;
  esac
done
clear
