#!/bin/bash
# ==============================================================================
# millergameapkOS v2.0 - Centro de Control para R36S
# Menu interactivo en espanol: Rendimiento, Salud SD, Restauracion y Soporte
# ==============================================================================
CURR_TTY="/dev/tty1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYS_DIR="$SCRIPT_DIR/millergameapk_sys"
HUB_DIR="$SCRIPT_DIR/millergameapk_hub"
PERF_SH="$SYS_DIR/millergameapk_perf.sh"
DOC_SH="$SYS_DIR/millergameapk_doctor.sh"
EMU_SH="$SYS_DIR/millergameapk_emulators.sh"
UPD_SH="$SYS_DIR/millergameapk_updater.sh"

# ==============================================================================
# Modo Grafico 60 FPS (LOVE 11.5) — igual que R36S Ports Store / Portverse Hub
# Si LOVE 11.5 esta disponible, abre la interfaz grafica animada millergameapk_hub.
# Si no, cae automaticamente al menu carbon/carmesi de dialog.
# ==============================================================================
if [ -f "$HUB_DIR/main.lua" ] && [ "${MG_TEXT_MODE:-0}" != "1" ]; then
  if [ -d "/opt/system/Tools/PortMaster/" ]; then
    controlfolder="/opt/system/Tools/PortMaster"
  elif [ -d "/opt/tools/PortMaster/" ]; then
    controlfolder="/opt/tools/PortMaster"
  else
    controlfolder="/roms/ports/PortMaster"
  fi
  [ -f "$controlfolder/control.txt" ] && source "$controlfolder/control.txt"
  type get_controls >/dev/null 2>&1 && get_controls
  [ -n "${CFW_NAME:-}" ] && [ -f "$controlfolder/mod_${CFW_NAME}.txt" ] && source "$controlfolder/mod_${CFW_NAME}.txt"

  export MG_SYS_DIR="$SYS_DIR"
  export MG_ROMS_DIR="/roms"
  export LOVE_GRAPHICS_USE_OPENGLES=1
  export SDL_GAMECONTROLLERCONFIG="${sdl_controllerconfig:-$SDL_GAMECONTROLLERCONFIG}"

  LOVE_BIN=""
  LOVE_LIBS=""
  for cand in "/roms/ports/r36sportsbrstore" "/roms/ports/portversehub"; do
    if [ -f "$cand/bin/love" ] && [ -d "$cand/libs" ]; then
      chmod +x "$cand/bin/love" 2>/dev/null || true
      LOVE_BIN="$cand/bin/love"
      LOVE_LIBS="$cand/libs"
      break
    fi
  done

  if [ -n "$LOVE_BIN" ]; then
    LD_LIBRARY_PATH="$LOVE_LIBS:${LD_LIBRARY_PATH:-}" "$LOVE_BIN" "$HUB_DIR" >/tmp/millergameapk_hub.log 2>&1
    type pm_finish >/dev/null 2>&1 && pm_finish
    exit 0
  elif command -v love >/dev/null 2>&1; then
    love "$HUB_DIR" >/tmp/millergameapk_hub.log 2>&1
    type pm_finish >/dev/null 2>&1 && pm_finish
    exit 0
  fi
fi

export TERM=linux
if [ -f "$SYS_DIR/millergameapk_dialogrc" ]; then
  export DIALOGRC="$SYS_DIR/millergameapk_dialogrc"
fi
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

toggle_bgmusic() {
  if [ -d /roms/bgmusic ] && [ -n "$(ls -A /roms/bgmusic/*.mp3 2>/dev/null)" ]; then
    mkdir -p /roms/bgmusic_off
    mv /roms/bgmusic/*.mp3 /roms/bgmusic_off/ 2>/dev/null || true
    killall mpg123 ogg123 2>/dev/null || true
    $DIALOG --title "Musica de Fondo" --msgbox "Musica de fondo: SILENCIADA.\n(Tus cumbias siguen guardadas en bgmusic_off y puedes reactivarlas aqui mismo)." 8 56
  elif [ -d /roms/bgmusic_off ] && [ -n "$(ls -A /roms/bgmusic_off/*.mp3 2>/dev/null)" ]; then
    mkdir -p /roms/bgmusic
    mv /roms/bgmusic_off/*.mp3 /roms/bgmusic/ 2>/dev/null || true
    $DIALOG --title "Musica de Fondo" --msgbox "Musica de fondo: ACTIVADA (Cumbias).\nReinicia EmulationStation para escucharlas." 8 54
  else
    $DIALOG --title "Musica de Fondo" --msgbox "No se encontraron pistas .mp3 en /roms/bgmusic." 6 52
  fi
}

verify_authenticity() {
  local sha_file="$SYS_DIR/OFFICIAL_SHA256.txt"
  local status="NO VERIFICADO (falta OFFICIAL_SHA256.txt)"
  if [ -f "$sha_file" ]; then
    if (cd "$SYS_DIR" && sha256sum -c "$sha_file" >/dev/null 2>&1); then
      status="OFICIAL VERIFICADO (archivos 100% originales)"
    else
      status="MODIFICADO (algun script fue alterado por terceros)"
    fi
  fi
  $DIALOG --title "Acerca de millergameapkOS v2.0" --msgbox \
"Sistema oficial creado por: MILLERGAMEAPK

TikTok oficial:
  https://www.tiktok.com/@millergameapk

GitHub oficial (descargas y OTA gratis):
  github.com/Millerdevilomega/millergameapkOS

Estado de autenticidad (SHA-256):
  $status

Base open-source: ArkOS / dArkOSen" 17 58
}

while true; do
  CHOICE=$($DIALOG --clear --backtitle "millergameapkOS v2.0 — TikTok: @millergameapk" \
    --title " CENTRO DE CONTROL MILLERGAMEAPK OS v2.0 " \
    --menu "Usa la cruceta y A para elegir una opcion:" 22 62 17 \
    "1" "Modo TURBO PORTS (CPU+GPU+DMC al maximo + ZRAM)" \
    "2" "Modo EQUILIBRADO (Bateria y temperatura fresca)" \
    "3" "Actualizar millergameapkOS (OTA GitHub / Offline)" \
    "4" "Conectar Internet por USB (Android) + Reloj NTP" \
    "5" "Auto-Guardar Partidas RetroArch (Activar/Desact.)" \
    "6" "Musica de Fondo (Activar Cumbias / Silencio)" \
    "7" "Guia Rapida de Atajos (Guardar, Salir, Apagar)" \
    "8" "Chequeo de Salud y Velocidad de microSD" \
    "9" "Diagnostico en Vivo (Temp, RAM, ZRAM, Runtimes)" \
    "10" "Exportar Diagnostico para Soporte (Telegram)" \
    "11" "Restaurar Sistema y Controles (SIN borrar partidas)" \
    "12" "Respaldo Rapido de Partidas (Saves)" \
    "13" "Limpieza Rapida de Basura y Caches" \
    "14" "Limpieza Profunda del Sistema (Conserva Espanol)" \
    "15" "Probador de Joysticks (Analog Tester)" \
    "16" "Acerca de / Redes Oficiales y Autenticidad" \
    "17" "Reiniciar EmulationStation" \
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
      UMODE=$($DIALOG --title "Actualizar millergameapkOS" --menu "Elige metodo (NUNCA toca BOOT/DTB ni borra partidas):" 12 60 3 \
        "1" "Actualizacion Online OTA (desde GitHub)" \
        "2" "Actualizacion Offline (archivo en EASYROMS/updates/)" \
        "3" "Ver version instalada" \
        3>&1 1>&2 2>&3)
      case "$UMODE" in
        1) clear; sudo bash "$UPD_SH" ota; echo ""; read -n 1 -s -r -p "Presiona cualquier boton..." ;;
        2) clear; sudo bash "$UPD_SH" offline; echo ""; read -n 1 -s -r -p "Presiona cualquier boton..." ;;
        3) $DIALOG --title "Version" --msgbox "$(bash "$UPD_SH" status)" 7 50 ;;
      esac
      ;;
    4)
      $DIALOG --infobox "Buscando conexion USB-Tethering y sincronizando reloj..." 4 56
      OUT="$(sudo bash "$EMU_SH" usb_net_sync 2>&1)"
      $DIALOG --title "Internet USB y Reloj NTP" --msgbox "$OUT" 14 60
      ;;
    5)
      OUT="$(sudo bash "$EMU_SH" toggle_autosave 2>&1)"
      $DIALOG --title "Auto-Guardar RetroArch" --msgbox "$OUT\n\nCuando esta ACTIVADO, RetroArch guarda y carga automaticamente tu partida al salir y volver a entrar." 10 56
      ;;
    6) toggle_bgmusic ;;
    7)
      OUT="$(bash "$DOC_SH" welcome_guide 2>&1)"
      $DIALOG --title "Guia Rapida de Atajos" --msgbox "$OUT" 16 60
      ;;
    8)
      $DIALOG --infobox "Midiendo velocidad y salud de tu microSD (8 MB)...\nEspera unos segundos..." 5 54
      OUT="$(sudo bash "$DOC_SH" sd_health 2>&1)"
      $DIALOG --title "Salud de microSD" --msgbox "$OUT" 14 60
      ;;
    9) show_perf_diag ;;
    10)
      $DIALOG --infobox "Generando reporte de diagnostico en EASYROMS..." 4 54
      OUT="$(sudo bash "$DOC_SH" export_diag 2>&1)"
      $DIALOG --title "Diagnostico Exportado" --msgbox "$OUT" 10 58
      ;;
    11)
      if $DIALOG --title "Confirmar Restauracion Segura" --yesno "Se restaurara el tema, idioma espanol, hotkeys y modo equilibrado.\n\nTus juegos, partidas guardadas y BIOS NO se borran.\n\nDeseas continuar?" 10 58; then
        clear
        sudo bash "$DOC_SH" restore_safe
        echo ""
        read -n 1 -s -r -p "Presiona cualquier boton para volver..."
      fi
      ;;
    12) backup_saves ;;
    13) quick_junk_clean ;;
    14)
      clear
      sudo bash "$SYS_DIR/dArkOSen_cleanup_es.sh"
      echo ""
      read -n 1 -s -r -p "Presiona cualquier boton para volver..."
      ;;
    15)
      TESTER="/roms/ports/r36sportsbrstore/tools/R36S_Analog_Tester.sh"
      if [ -f "$TESTER" ]; then
        bash "$TESTER"
      else
        $DIALOG --msgbox "No se encontro R36S_Analog_Tester.sh en ports." 6 52
      fi
      ;;
    16) verify_authenticity ;;
    17)
      $DIALOG --infobox "Reiniciando EmulationStation..." 4 40
      sleep 1
      sudo systemctl restart emulationstation 2>/dev/null || killall emulationstation 2>/dev/null
      exit 0
      ;;
    0) break ;;
  esac
done
clear
