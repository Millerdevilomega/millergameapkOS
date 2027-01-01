#!/bin/bash
# ==============================================================================
# millergameapkOS v2.0 — Calibrador de Emuladores RK3326 + Red USB-Tethering/NTP
# Uso: millergameapk_emulators.sh {apply_profiles|toggle_autosave|usb_net_sync}
# ==============================================================================
CMD="${1:-apply_profiles}"
HOME_DIR="${MG_HOME:-/home/ark}"

set_ini_key() {
  local file="$1" key="$2" val="$3"
  [ -f "$file" ] || return 0
  if grep -qE "^[[:space:]]*${key}[[:space:]]*=" "$file"; then
    sed -i -E "s|^[[:space:]]*${key}[[:space:]]*=.*|${key} = ${val}|g" "$file"
  else
    printf '\n%s = %s\n' "$key" "$val" >> "$file"
  fi
}

apply_profiles() {
  echo "=========================================="
  echo " Calibrando Emuladores para RK3326 (4:3)  "
  echo "=========================================="

  # 1. RetroArch (32-bit y 64-bit): Video multihilo, 4:3 nativo y menu en espanol
  for racfg in \
    "$HOME_DIR/.config/retroarch/retroarch.cfg" \
    "$HOME_DIR/.config/retroarch32/retroarch.cfg"; do
    if [ -f "$racfg" ]; then
      cp -n "$racfg" "${racfg}.bak" 2>/dev/null || true
      set_ini_key "$racfg" "video_threaded" '"true"'
      set_ini_key "$racfg" "video_scale_integer" '"false"'
      set_ini_key "$racfg" "user_language" '"2"'
      echo "[OK] RetroArch calibrado: $racfg"
    fi
  done

  # 2. PPSSPP (PSP Standalone): 1x nativo, Auto-Frameskip 1, Hardware Transform + Vertex Cache
  local psp_ini="$HOME_DIR/.config/ppsspp/PSP/SYSTEM/ppsspp.ini"
  if [ -f "$psp_ini" ]; then
    cp -n "$psp_ini" "${psp_ini}.bak" 2>/dev/null || true
    set_ini_key "$psp_ini" "InternalResolution" "1"
    set_ini_key "$psp_ini" "FrameSkip" "1"
    set_ini_key "$psp_ini" "AutoFrameSkip" "True"
    set_ini_key "$psp_ini" "HardwareTransform" "True"
    set_ini_key "$psp_ini" "VertexCache" "True"
    set_ini_key "$psp_ini" "AnisotropyLevel" "0"
    set_ini_key "$psp_ini" "TextureBackoffCache" "True"
    echo "[OK] PPSSPP (PSP) calibrado para RK3326"
  fi

  # 3. Flycast (Dreamcast): VGA 640x480, frameskip 1, rendimiento estable
  local dc_cfg="$HOME_DIR/.config/flycast/emu.cfg"
  if [ -f "$dc_cfg" ]; then
    cp -n "$dc_cfg" "${dc_cfg}.bak" 2>/dev/null || true
    set_ini_key "$dc_cfg" "rend.Resolution" "480"
    set_ini_key "$dc_cfg" "ta.skip" "1"
    set_ini_key "$dc_cfg" "pvr.AutoSkipFrame" "1"
    echo "[OK] Flycast (Dreamcast) calibrado para RK3326"
  fi

  echo "[OK] Perfiles de emuladores RK3326 aplicados."
}

toggle_autosave() {
  local racfg="$HOME_DIR/.config/retroarch/retroarch.cfg"
  if [ ! -f "$racfg" ]; then
    echo "No se encontro retroarch.cfg en $HOME_DIR/.config/retroarch/"
    return 1
  fi
  local cur="false"
  grep -qE '^savestate_auto_save[[:space:]]*=[[:space:]]*"true"' "$racfg" && cur="true"
  local next="true"
  local label="ACTIVADO"
  if [ "$cur" = "true" ]; then
    next="false"
    label="DESACTIVADO"
  fi
  for f in "$HOME_DIR/.config/retroarch/retroarch.cfg" "$HOME_DIR/.config/retroarch32/retroarch.cfg"; do
    [ -f "$f" ] || continue
    set_ini_key "$f" "savestate_auto_save" "\"$next\""
    set_ini_key "$f" "savestate_auto_load" "\"$next\""
  done
  sync
  echo "Auto-Guardar / Auto-Cargar en RetroArch: $label"
}

usb_net_sync() {
  echo "=========================================="
  echo "  RED USB-TETHERING + SINCRONIZAR RELOJ   "
  echo "=========================================="

  # 1. Intentar levantar interfaz USB-Tethering (Android por cable USB-C)
  local iface=""
  for cand in usb0 rndis0 enp0s20u1 eth1; do
    if [ -d "/sys/class/net/$cand" ]; then
      iface="$cand"
      break
    fi
  done
  if [ -n "$iface" ]; then
    echo "[OK] Interfaz USB detectada: $iface"
    ip link set "$iface" up 2>/dev/null || true
    dhclient "$iface" 2>/dev/null || udhcpc -i "$iface" -n -q 2>/dev/null || true
  else
    echo "[INFO] No se detecto cable USB-Tethering activo."
    echo "Tip: Conecta tu celular Android por cable USB-C al puerto OTG"
    echo "y activa 'Anclaje de red por USB' en Ajustes de tu telefono."
  fi

  # 2. Verificar IP activa (Wi-Fi o USB)
  local ip_now
  ip_now="$(hostname -I 2>/dev/null | awk '{print $1}')"
  if [ -z "$ip_now" ]; then
    echo "[AVISO] Sin direccion IP activa todavia."
    return 1
  fi
  echo "[OK] Conectado con IP: $ip_now"

  # 3. Sincronizar fecha/hora (vital para descargas HTTPS en las tiendas de Ports)
  timedatectl set-ntp true 2>/dev/null || true
  if command -v curl >/dev/null 2>&1; then
    local http_date
    http_date="$(curl -sI --max-time 6 https://github.com 2>/dev/null | awk -F': ' 'tolower($1)=="date"{print $2}' | tr -d '\r')"
    if [ -n "$http_date" ]; then
      date -s "$http_date" >/dev/null 2>&1 && echo "[OK] Reloj sincronizado: $(date '+%Y-%m-%d %H:%M:%S')"
    fi
  fi
}

case "$CMD" in
  apply_profiles)  apply_profiles ;;
  toggle_autosave) toggle_autosave ;;
  usb_net_sync)    usb_net_sync ;;
  *)               echo "Uso: $0 {apply_profiles|toggle_autosave|usb_net_sync}"; exit 1 ;;
esac
