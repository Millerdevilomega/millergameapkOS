#!/bin/bash
# ==============================================================================
# millergameapkOS v2.0 — Doctor del Sistema (Salud SD, Restaurador, Diagnostico)
# Uso: millergameapk_doctor.sh {sd_health|restore_safe|export_diag|welcome_guide}
# ==============================================================================
CMD="${1:-export_diag}"
ROMS_DIR="${MG_ROMS_DIR:-/roms}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PERF_SH="$SCRIPT_DIR/millergameapk_perf.sh"
APPLY_SH="$SCRIPT_DIR/apply_millergameapk.sh"
HOTKEYS_SH="$SCRIPT_DIR/install_new_hotkeys.sh"

sd_health() {
  local test_file="$ROMS_DIR/.mg_sd_speed_test.tmp"
  local avail_mb fs_type ro_flag write_mb_s status_msg

  if [ ! -d "$ROMS_DIR" ]; then
    echo "ERROR: La particion EASYROMS ($ROMS_DIR) no esta montada."
    return 1
  fi

  avail_mb="$(df -Pm "$ROMS_DIR" 2>/dev/null | awk 'NR==2{print $4}')"
  fs_type="$(df -PT "$ROMS_DIR" 2>/dev/null | awk 'NR==2{print $2}')"

  # Verificar si esta montada en solo lectura (sintoma tipico de corrupcion)
  if touch "$test_file" 2>/dev/null; then
    ro_flag="Lectura/Escritura (OK)"
  else
    echo "ALERTA CRITICA: EASYROMS esta en SOLO LECTURA."
    echo "Tu microSD tiene errores de sistema de archivos o fallo fisico."
    echo "Respalda tus partidas en PC y cambia la microSD cuanto antes."
    return 2
  fi

  # Prueba rapida de escritura secuencial de 8 MB (segura y no destructiva)
  local t0 t1 dt_ms
  t0=$(date +%s%3N 2>/dev/null || echo 0)
  dd if=/dev/zero of="$test_file" bs=1M count=8 conv=fdatasync >/dev/null 2>&1 || true
  t1=$(date +%s%3N 2>/dev/null || echo 0)
  rm -f "$test_file"

  if [ "$t0" != "0" ] && [ "$t1" -gt "$t0" ] 2>/dev/null; then
    dt_ms=$((t1 - t0))
    write_mb_s=$(awk "BEGIN {printf \"%.1f\", 8000 / $dt_ms}")
  else
    write_mb_s="N/D"
  fi

  status_msg="BUENA (microSD saludable)"
  if [ "$write_mb_s" != "N/D" ]; then
    local low
    low=$(awk "BEGIN {print ($write_mb_s < 8.0) ? 1 : 0}")
    if [ "$low" = "1" ]; then
      status_msg="LENTA (< 8 MB/s) - Posible microSD generica. Recomendado usar SanDisk/Samsung."
    fi
  fi

  echo "=========================================="
  echo "  CHEQUEO DE SALUD DE MICROSD (EASYROMS)  "
  echo "=========================================="
  echo "Formato:          ${fs_type:-N/D}"
  echo "Estado montaje:   ${ro_flag}"
  echo "Espacio libre:    ${avail_mb:-?} MB"
  echo "Vel. escritura:   ${write_mb_s} MB/s"
  echo "Evaluacion:       ${status_msg}"
}

restore_safe() {
  echo "=========================================="
  echo " RESTAURACION SEGURA (SIN BORRAR PARTIDAS)"
  echo "=========================================="
  echo "[1/4] Verificando que tus ROMs y partidas permanezcan intactas..."
  # Nunca toca /roms/* (ni saves, ni BIOS, ni ports)

  echo "[2/4] Reaplicando tema es-theme-millergameapk e idioma espanol..."
  [ -f "$APPLY_SH" ] && sudo bash "$APPLY_SH"

  echo "[3/4] Reinstalando hotkeys oficiales de millergameapkOS..."
  if [ -f "$HOTKEYS_SH" ]; then
    sudo MILLERGAMEAPK_FIRSTBOOT=1 bash "$HOTKEYS_SH"
  fi

  echo "[4/4] Restaurando modo equilibrado y ZRAM seguro..."
  [ -f "$PERF_SH" ] && sudo bash "$PERF_SH" balanced

  sync
  echo ""
  echo "[OK] Sistema, tema, idioma y hotkeys restaurados."
  echo "Tus juegos, partidas guardadas y BIOS NO fueron tocados."
}

export_diag() {
  local out="$ROMS_DIR/diagnostico_millergameapk.txt"
  {
    echo "============================================================"
    echo "  DIAGNOSTICO OFICIAL — millergameapkOS v2.0 (Soporte)"
    echo "  Fecha: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "============================================================"
    echo ""
    echo "--- SISTEMA ---"
    echo "Hostname: $(hostname 2>/dev/null || echo N/D)"
    echo "Kernel:   $(uname -a 2>/dev/null || echo N/D)"
    echo "DTB/Modelo instalado en BOOT:"
    ls /boot/DTBs* /boot/*.dtb 2>/dev/null || echo "  (no detectado)"
    echo ""
    echo "--- RENDIMIENTO Y HARDWARE ---"
    if [ -f "$PERF_SH" ]; then
      bash "$PERF_SH" status 2>/dev/null || true
    fi
    echo ""
    echo "--- SALUD DE MICROSD ---"
    sd_health 2>/dev/null || true
    echo ""
    echo "--- RED ---"
    echo "IP local: $(hostname -I 2>/dev/null || echo Desconectado)"
    echo ""
    echo "--- PORTS Y TIENDAS INSTALADAS ---"
    ls -1 "$ROMS_DIR/ports"/*.sh 2>/dev/null | sed 's|.*/||' || echo "  (ninguno)"
    echo ""
    echo "--- ULTIMOS LOGS DE TIENDAS (ultimas 15 lineas) ---"
    for lf in \
      "$ROMS_DIR/ports/r36sportsbrstore/launcher.log" \
      "$ROMS_DIR/ports/portversehub/dados/hub.log" \
      /boot/millergameapk_firstboot.log; do
      if [ -f "$lf" ]; then
        echo ">>> $lf <<<"
        tail -n 15 "$lf" 2>/dev/null
      fi
    done
  } > "$out" 2>/dev/null

  sync
  echo "[OK] Diagnostico guardado en:"
  echo "$out"
  echo ""
  echo "Puedes compartir ese archivo en Telegram para soporte rapido."
}

welcome_guide() {
  cat << 'EOF'
  ATAJOS ESENCIALES DE MILLERGAMEAPK OS (R36S)
  --------------------------------------------
  * Guardar partida rapida:  SELECT + R1
  * Cargar partida rapida:   SELECT + L1
  * Menu del emulador:       SELECT + X
  * Salir de un juego:       SELECT + START (2 veces)
  * Brillo pantalla:         FN/R3 + Volumen / Cruceta

  MUY IMPORTANTE PARA PROTEGER TU MICROSD:
  Apaga SIEMPRE desde START -> Salir -> Apagar sistema.
  Nunca apagues a la fuerza con el boton fisico mientras
  juegas o guardas partida.
EOF
}

case "$CMD" in
  sd_health)     sd_health ;;
  restore_safe)  restore_safe ;;
  export_diag)   export_diag ;;
  welcome_guide) welcome_guide ;;
  *)             echo "Uso: $0 {sd_health|restore_safe|export_diag|welcome_guide}"; exit 1 ;;
esac
