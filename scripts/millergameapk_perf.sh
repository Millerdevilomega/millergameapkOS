#!/bin/bash
# ==============================================================================
# millergameapkOS v1.1 — Motor Seguro de Rendimiento para Ports (RK3326 / Clones)
# - ZRAM zstd/lz4 (640 MB, cero desgaste en microSD)
# - Modo Turbo Ports (CPU + GPU Mali-G31 + Bus de memoria DMC en performance)
# - Modo Equilibrado (ondemand/schedutil para bateria y temperatura fresca)
# - Cache persistente de shaders (Mesa/gl4es)
# - 100% seguro en clones R36S / SoySauce (deteccion dinamica de nodos sysfs)
# ==============================================================================
CMD="${1:-status}"
ARG="${2:-}"
SYS="${MG_SYS:-}"

wr() {
  local f="$1" v="$2"
  [ -w "$f" ] || [ "$(id -u)" -eq 0 ] || return 1
  printf '%s' "$v" > "$f" 2>/dev/null
}
rd() { [ -r "$1" ] && head -n1 "$1" 2>/dev/null | tr -d '\r'; }

# Deteccion segura de nodos CPU, GPU y DMC (compatible con +50 placas y clones)
CPU_POLS=()
for d in "$SYS"/sys/devices/system/cpu/cpufreq/policy*; do
  [ -d "$d" ] && CPU_POLS+=("$d")
done
[ ${#CPU_POLS[@]} -eq 0 ] && [ -d "$SYS/sys/devices/system/cpu/cpu0/cpufreq" ] && CPU_POLS+=("$SYS/sys/devices/system/cpu/cpu0/cpufreq")

GPU_NODE=""
DMC_NODE=""
for d in "$SYS"/sys/class/devfreq/*; do
  [ -f "$d/governor" ] || continue
  case "${d##*/}" in
    *gpu*|*mali*) [ -z "$GPU_NODE" ] && GPU_NODE="$d" ;;
    *dmc*|*ddr*)  [ -z "$DMC_NODE" ] && DMC_NODE="$d" ;;
  esac
done

get_temp_c() {
  local t
  t="$(rd "$SYS/sys/class/thermal/thermal_zone0/temp")"
  case "$t" in
    ''|*[!0-9]*) echo "N/D" ;;
    *) [ "$t" -gt 1000 ] && t=$((t / 1000)); echo "$t" ;;
  esac
}

get_zram_mb() {
  local ds
  ds="$(rd "$SYS/sys/block/zram0/disksize")"
  case "$ds" in
    ''|*[!0-9]*) echo 0 ;;
    *)
      if grep -q '/zram0' "$SYS/proc/swaps" 2>/dev/null; then
        echo $((ds / 1048576))
      else
        echo 0
      fi
      ;;
  esac
}

setup_zram() {
  local target_mb="${1:-640}"
  local cur_mb
  cur_mb="$(get_zram_mb)"

  # Ajustes seguros de kernel VM para ZRAM (evita congelamientos en Unity/Mono)
  sysctl -w vm.swappiness=95 >/dev/null 2>&1 || true
  sysctl -w vm.vfs_cache_pressure=50 >/dev/null 2>&1 || true
  sysctl -w vm.page-cluster=0 >/dev/null 2>&1 || true

  if [ "$cur_mb" -ge 512 ]; then
    echo "[OK] ZRAM ya activo (${cur_mb} MB)"
    return 0
  fi

  modprobe zram num_devices=1 2>/dev/null || true
  if [ ! -b /dev/zram0 ]; then
    echo "[INFO] Kernel sin soporte zram0; omitiendo."
    return 0
  fi

  swapoff /dev/zram0 2>/dev/null || true
  echo 1 > /sys/block/zram0/reset 2>/dev/null || true

  # Elegir el mejor compresor disponible (zstd > lz4 > lzo)
  if [ -r /sys/block/zram0/comp_algorithm ]; then
    local algos
    algos="$(cat /sys/block/zram0/comp_algorithm 2>/dev/null)"
    if echo "$algos" | grep -qw "zstd"; then
      echo zstd > /sys/block/zram0/comp_algorithm 2>/dev/null || true
    elif echo "$algos" | grep -qw "lz4"; then
      echo lz4 > /sys/block/zram0/comp_algorithm 2>/dev/null || true
    fi
  fi

  echo $((target_mb * 1048576)) > /sys/block/zram0/disksize 2>/dev/null || return 1
  mkswap /dev/zram0 >/dev/null 2>&1 && swapon -p 100 /dev/zram0 2>/dev/null
  echo "[OK] ZRAM activado: $(get_zram_mb) MB"
}

setup_shader_cache() {
  mkdir -p /roms/ports/.shader_cache 2>/dev/null || true
  cat << 'EOF' > /etc/profile.d/millergameapk_perf.sh
# millergameapkOS v1.1 - Cache persistente de shaders para Ports
if [ -d /roms/ports ]; then
  export MESA_SHADER_CACHE_DISABLE=false
  export MESA_SHADER_CACHE_MAX_SIZE=256M
  export MESA_SHADER_CACHE_DIR=/roms/ports/.shader_cache
  export LIBGL_SILENTSTUB=1
fi
EOF
  chmod 644 /etc/profile.d/millergameapk_perf.sh 2>/dev/null || true
  echo "[OK] Cache persistente de shaders activada en /roms/ports/.shader_cache"
}

set_mode_turbo() {
  setup_zram 640
  local p
  for p in "${CPU_POLS[@]}"; do
    [ -f "$p/scaling_governor" ] && wr "$p/scaling_governor" "performance"
  done
  [ -n "$GPU_NODE" ] && wr "$GPU_NODE/governor" "performance"
  [ -n "$DMC_NODE" ] && wr "$DMC_NODE/governor" "performance"
  echo "[OK] Modo TURBO PORTS activado (CPU + GPU + Bus DMC en performance)"
}

set_mode_balanced() {
  local p avail target
  for p in "${CPU_POLS[@]}"; do
    [ -f "$p/scaling_governor" ] || continue
    avail="$(rd "$p/scaling_available_governors")"
    target="ondemand"
    echo "$avail" | grep -qw "schedutil" && target="schedutil"
    echo "$avail" | grep -qw "interactive" && target="interactive"
    echo "$avail" | grep -qw "ondemand" && target="ondemand"
    wr "$p/scaling_governor" "$target"
  done
  if [ -n "$GPU_NODE" ]; then
    avail="$(rd "$GPU_NODE/available_governors")"
    if echo "$avail" | grep -qw "simple_ondemand"; then
      wr "$GPU_NODE/governor" "simple_ondemand"
    elif echo "$avail" | grep -qw "ondemand"; then
      wr "$GPU_NODE/governor" "ondemand"
    fi
  fi
  if [ -n "$DMC_NODE" ]; then
    avail="$(rd "$DMC_NODE/available_governors")"
    if echo "$avail" | grep -qw "dmc_ondemand"; then
      wr "$DMC_NODE/governor" "dmc_ondemand"
    elif echo "$avail" | grep -qw "simple_ondemand"; then
      wr "$DMC_NODE/governor" "simple_ondemand"
    fi
  fi
  echo "[OK] Modo EQUILIBRADO activado (bateria y temperatura fresca)"
}

install_boot_service() {
  setup_shader_cache
  cat << 'EOF' > /etc/systemd/system/millergameapk-perf.service
[Unit]
Description=millergameapkOS v1.1 ZRAM & Shader Cache Optimizer
After=local-fs.target

[Service]
Type=oneshot
ExecStart=/bin/bash -c '[ -f /roms/tools/millergameapk_sys/millergameapk_perf.sh ] && bash /roms/tools/millergameapk_sys/millergameapk_perf.sh zram 640 || true'
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
  ln -sf /etc/systemd/system/millergameapk-perf.service /etc/systemd/system/multi-user.target.wants/millergameapk-perf.service 2>/dev/null || true
  echo "[OK] Servicio de arranque ZRAM instalado (millergameapk-perf.service)"
}

show_status() {
  local temp_c mem_free mem_tot zram_mb zram_algo cpu_gov cpu_mhz gpu_gov dmc_gov roms_free pm_rts
  temp_c="$(get_temp_c)"
  mem_free="$(free -m 2>/dev/null | awk 'NR==2{print $7}')"
  mem_tot="$(free -m 2>/dev/null | awk 'NR==2{print $2}')"
  zram_mb="$(get_zram_mb)"
  zram_algo="$(cat "$SYS/sys/block/zram0/comp_algorithm" 2>/dev/null | grep -o '\[[^]]*\]' | tr -d '[]')"
  [ -z "$zram_algo" ] && zram_algo="N/D"
  cpu_gov="$( [ -n "${CPU_POLS[0]}" ] && rd "${CPU_POLS[0]}/scaling_governor" || echo "N/D" )"
  cpu_mhz="$( [ -n "${CPU_POLS[0]}" ] && rd "${CPU_POLS[0]}/scaling_cur_freq" || echo 0 )"
  case "$cpu_mhz" in ''|*[!0-9]*) cpu_mhz="N/D" ;; *) cpu_mhz="$((cpu_mhz / 1000)) MHz" ;; esac
  gpu_gov="$( [ -n "$GPU_NODE" ] && rd "$GPU_NODE/governor" || echo "N/D" )"
  dmc_gov="$( [ -n "$DMC_NODE" ] && rd "$DMC_NODE/governor" || echo "N/D" )"
  roms_free="$(df -h /roms 2>/dev/null | awk 'NR==2{print $4 " libres de " $2}')"
  [ -z "$roms_free" ] && roms_free="N/D"
  pm_rts="$(ls /opt/system/Tools/PortMaster/runtimes /roms/ports/PortMaster/runtimes 2>/dev/null | wc -l)"

  echo "Temperatura:   ${temp_c} C"
  echo "RAM dispon.:   ${mem_free:-?} MB / ${mem_tot:-?} MB"
  echo "ZRAM activa:   ${zram_mb} MB (${zram_algo})"
  echo "CPU Governor:  ${cpu_gov} (${cpu_mhz})"
  echo "GPU Mali:      ${gpu_gov}"
  echo "Bus DMC:       ${dmc_gov}"
  echo "EASYROMS:      ${roms_free}"
  echo "PM Runtimes:   ${pm_rts} detectados"
}

case "$CMD" in
  status)       show_status ;;
  zram)         setup_zram "${ARG:-640}" ;;
  shader_cache) setup_shader_cache ;;
  turbo)        set_mode_turbo ;;
  balanced)     set_mode_balanced ;;
  boot_init)    install_boot_service; setup_zram 640 ;;
  *)            echo "Uso: $0 {status|turbo|balanced|zram|shader_cache|boot_init}"; exit 1 ;;
esac
