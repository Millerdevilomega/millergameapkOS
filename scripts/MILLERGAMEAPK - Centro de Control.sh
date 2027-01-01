#!/bin/bash
# ==============================================================================
# millergameapkOS v2.0 - Centro de Control para R36S
# Menu interactivo en espanol: Rendimiento, Salud SD, Restauracion y Soporte
# ==============================================================================
CURR_TTY="/dev/tty1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYS_DIR="$SCRIPT_DIR/millergameapk_sys"
PERF_SH="$SYS_DIR/millergameapk_perf.sh"
DOC_SH="$SYS_DIR/millergameapk_doctor.sh"
EMU_SH="$SYS_DIR/millergameapk_emulators.sh"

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
  $DIALOG --title "millergameapkOS v2.0 - Diagnostico en Vivo" --msgbox "$info" 15 56
}

backup_saves() {
  local bdir="/roms/backup"
  mkdir -p "$bdir"
  local stamp=$(date '+%Y%m%d_%H%M')
  local out="$bdir/millergameapk_saves_${stamp}.tar.gz"
  $DIALOG --infobox "Respaldando partidas guardadas (.srm, .sav, .state)...\nEspera un momento..." 5 56
  find /roms -maxdepth 3 \( -name "*.srm" -o -name "*.sav" -o -name "*.state*" -o -name "*.dsv" -o -name "*.eep" -o -name "*.sra" \) -print0 2>/dev/null | \
    tar --null -czf "$out" --files-from - 2>/dev/null
  if [ -f "$out" ]; then
    local sz=$(du -h "$out" | awk '{print $1}')
    $DIALOG --title "Respaldo Completo" --msgbox "Partidas guardadas respaldadas en:\n$out\nTamano: $sz" 9 56
  else
    $DIALOG --title "Respaldo" --msgbox "No se encontraron partidas guardadas para respaldar." 7 52
  fi
}

quick_junk_clean() {
  $DIALOG --infobox "Limpiando archivos basura (._*, .DS_Store, Thumbs.db, logs)..." 5 56
  find /roms -name "._*" -o -name ".DS_Store" -o -name "Thumbs.db" -delete 2>/dev/null || true
  rm -rf /tmp/*.log /home/ark/.cache/thumbnails/* 2>/dev/null || true
  sync
  $DIALOG --title "Limpieza Rapida" --msgbox "Archivos basura y caches temporales eliminados con exito." 7 54
}

while true; do
  CHOICE=$($DIALOG --clear --backtitle "millergameapkOS v2.0 - Centro de Control R36S" \
    --title " CENTRO DE CONTROL MILLERGAMEAPK OS v2.0 " \
    --menu "Usa la cruceta y A para elegir una opcion:" 22 62 14 \
    "1" "Modo TURBO PORTS (CPU+GPU+DMC al maximo + ZRAM)" \
    "2" "Modo EQUILIBRADO (Bateria y temperatura fresca)" \
    "3" "Conectar Internet por USB (Android) + Reloj NTP" \
    "4" "Auto-Guardar Partidas RetroArch (Activar/Desact.)" \
    "5" "Guia Rapida de Atajos (Guardar, Salir, Apagar)" \
    "6" "Chequeo de Salud y Velocidad de microSD" \
    "7" "Diagnostico en Vivo (Temp, RAM, ZRAM, Runtimes)" \
    "8" "Exportar Diagnostico para Soporte (Telegram)" \
    "9" "Restaurar Sistema y Controles (SIN borrar partidas)" \
    "10" "Respaldo Rapido de Partidas (Saves)" \
    "11" "Limpieza Rapida de Basura y Caches" \
    "12" "Limpieza Profunda del Sistema (Conserva Espanol)" \
    "13" "Probador de Joysticks (Analog Tester)" \
    "14" "Reiniciar EmulationStation" \
    "0" "Salir al Menu Principal" \
    3>&1 1>&2 2>&3)

  [ $? -ne 0 ] && break
  case "$CHOICE" in
    1)
      OUT="$(sudo bash "$PERF_SH" turbo 2>&1)"
      $DIALOG --title "Modo Turbo Ports" --msgbox "$OUT\n\nRecomendado antes de abrir ports pesados (Cuphead, Blasphemous, GTA SA)." 10 56
      ;;
    2)
      OUT="$(sudo bash "$PERF_SH" balanced 2>&1)"
      $DIALOG --title "Modo Equilibrado" --msgbox "$OUT\n\nIdeal para consolas retro y maxima duracion de bateria." 10 56
      ;;
    3)
      $DIALOG --infobox "Buscando conexion USB-Tethering y sincronizando reloj..." 4 56
      OUT="$(sudo bash "$EMU_SH" usb_net_sync 2>&1)"
      $DIALOG --title "Internet USB y Reloj NTP" --msgbox "$OUT" 14 60
      ;;
    4)
      OUT="$(sudo bash "$EMU_SH" toggle_autosave 2>&1)"
      $DIALOG --title "Auto-Guardar RetroArch" --msgbox "$OUT\n\nCuando esta ACTIVADO, RetroArch guarda y carga automaticamente tu partida al salir y volver a entrar." 10 56
      ;;
    5)
      OUT="$(bash "$DOC_SH" welcome_guide 2>&1)"
      $DIALOG --title "Guia Rapida de Atajos" --msgbox "$OUT" 16 60
      ;;
    6)
      $DIALOG --infobox "Midiendo velocidad y salud de tu microSD (8 MB)...\nEspera unos segundos..." 5 54
      OUT="$(sudo bash "$DOC_SH" sd_health 2>&1)"
      $DIALOG --title "Salud de microSD" --msgbox "$OUT" 14 60
      ;;
    7) show_perf_diag ;;
    8)
      $DIALOG --infobox "Generando reporte de diagnostico en EASYROMS..." 4 54
      OUT="$(sudo bash "$DOC_SH" export_diag 2>&1)"
      $DIALOG --title "Diagnostico Exportado" --msgbox "$OUT" 10 58
      ;;
    9)
      if $DIALOG --title "Confirmar Restauracion Segura" --yesno "Se restaurara el tema, idioma espanol, hotkeys y modo equilibrado.\n\nTus juegos, partidas guardadas y BIOS NO se borran.\n\nDeseas continuar?" 10 58; then
        clear
        sudo bash "$DOC_SH" restore_safe
        echo ""
        read -n 1 -s -r -p "Presiona cualquier boton para volver..."
      fi
      ;;
    10) backup_saves ;;
    11) quick_junk_clean ;;
    12)
      clear
      sudo bash "$SYS_DIR/dArkOSen_cleanup_es.sh"
      echo ""
      read -n 1 -s -r -p "Presiona cualquier boton para volver..."
      ;;
    13)
      TESTER="/roms/ports/r36sportsbrstore/tools/R36S_Analog_Tester.sh"
      if [ -f "$TESTER" ]; then
        bash "$TESTER"
      else
        $DIALOG --msgbox "No se encontro R36S_Analog_Tester.sh en ports." 6 52
      fi
      ;;
    14)
      $DIALOG --infobox "Reiniciando EmulationStation..." 4 40
      sleep 1
      sudo systemctl restart emulationstation 2>/dev/null || killall emulationstation 2>/dev/null
      exit 0
      ;;
    0) break ;;
  esac
done
clear
