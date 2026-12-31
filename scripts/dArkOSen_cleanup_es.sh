#!/bin/bash
# ==============================================================================
# MILLERGAMEAPK - Limpieza y Optimizacion Pro (Basado en dArkOSen_cleanup.sh)
# MEJORA CRITICA: Conserva locales en ESPANOL (es_MX, es_ES, es*) e ingles!
# ==============================================================================
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG="$D/millergameapk_cleanup.log"

[ "$EUID" -eq 0 ] || exec sudo bash "$0" "$@"

log()  { printf '%-34s %s\n' "$1" "$2" | tee -a "$LOG"; }
used() { df -m / | awk 'NR==2{print $3}'; }
inst() { for p in "$@"; do dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q 'install ok installed' && echo "$p"; done; }

missing() {
  local f arch s
  for f in /opt/*/bin/* /opt/scummvm/scummvm /opt/kodi/lib/kodi/kodi-gbm /usr/bin/retroarch /usr/bin/retroarch32; do
    [ -f "$f" ] || continue
    arch=""
    [ "$(od -An -tx1 -j4 -N1 "$f" 2>/dev/null | tr -d ' ')" = "01" ] && arch=":armhf"
    ldd "$f" 2>/dev/null | awk '/not found/{print $1}' | while read -r s; do echo "$arch|$s"; done
  done | sort -u
}

resolve() {
  local arch="$1" so="$2" base ver c
  base="${so%%.so*}"
  ver="${so#*.so.}"; ver="${ver%%.*}"
  [ "$ver" = "$so" ] && return 1
  for c in "${base}${ver}" "${base}-${ver}" "${base}${ver}t64" "${base}-${ver}t64"; do
    if apt-cache policy "${c}${arch}" 2>/dev/null | awk '/Candidate:/{exit ($2=="(none)")}'; then
      echo "${c}${arch}"; return 0
    fi
  done
  return 1
}

: > "$LOG"
echo "==============================================" | tee -a "$LOG"
echo "  MILLERGAMEAPK - Limpieza y Optimizacion Pro " | tee -a "$LOG"
echo "==============================================" | tee -a "$LOG"
log "Inicio:" "$(date '+%Y-%m-%d %H:%M:%S')"
START=$(used)
log "Espacio usado antes (MB):" "$START"
echo

echo "== 1. Residuos de actualizaciones =="
UPD=$(ls -1 /home/ark/.update/dArkOSen-update* 2>/dev/null)
if [ -n "$UPD" ]; then
  rm -f $UPD && log "Archivos de actualizacion:" "eliminados"
else
  log "Archivos de actualizacion:" "ninguno encontrado"
fi

echo "== 2. Herramientas dev y Java innecesarios =="
TC=$(inst rustc cargo clang-19 clang-tools-19 g++ g++-14 g++-14-aarch64-linux-gnu g++-aarch64-linux-gnu gcc gcc-12 gcc-14 gcc-14-aarch64-linux-gnu gcc-aarch64-linux-gnu libclang-common-19-dev:arm64 libclang-rt-19-dev:arm64 openjdk-21-jre-headless:arm64 ca-certificates-java default-jre-headless)
if [ -n "$TC" ]; then
  apt-get -s purge $TC | grep '^Remv' > /tmp/mg_remv.txt
  if grep -iE 'mesa|gallium|libgl|libegl|sdl|libdrm|libllvm' /tmp/mg_remv.txt; then
    log "Toolchain dev:" "OMITIDO (protegiendo librerias graficas)"
  else
    apt-get purge -y $TC && log "Toolchain dev y Java:" "eliminados"
  fi
else
  log "Toolchain dev y Java:" "ya estaban limpios"
fi

echo "== 3. Paquetes huerfanos y configs residuales =="
KEEP=$(inst libnss3 libnspr4 libmbedtls21 libmbedx509-7 libfmt10:armhf libhiredis1.1.0:armhf libxxhash0:armhf file libmagic1t64 libgif7)
[ -n "$KEEP" ] && apt-mark manual $KEEP >/dev/null
apt-get autoremove --purge -y && log "Autoremove:" "completado"
RC=$(dpkg -l | awk '/^rc/{print $2}')
if [ -n "$RC" ]; then
  apt-get purge -y $RC && log "Configs residuales (rc):" "purgadas"
fi

echo "== 4. Idiomas (Conservando ESPANOL e Ingles) =="
localedef -i es_MX -f UTF-8 es_MX.UTF-8 2>/dev/null || true
localedef -i es_ES -f UTF-8 es_ES.UTF-8 2>/dev/null || true
localedef -i en_US -f UTF-8 en_US.UTF-8 2>/dev/null || true
find /usr/lib/locale -mindepth 1 -maxdepth 1 ! -name 'C.utf8' ! -name 'locale-archive' -exec rm -rf {} +
find /usr/share/locale -mindepth 1 -maxdepth 1 ! -name 'es*' ! -name 'en*' ! -name 'locale.alias' -exec rm -rf {} +
log "Locales:" "optimizados (Espanol + Ingles conservados)"

echo "== 5. Verificacion y reparacion de librerias =="
MISS=$(missing)
if [ -z "$MISS" ]; then
  log "Librerias faltantes:" "ninguna"
else
  if apt-get update >/dev/null 2>&1; then
    PKGS=""
    while IFS='|' read -r arch so; do
      [ -z "$so" ] && continue
      pkg=$(resolve "$arch" "$so")
      if [ -n "$pkg" ]; then
        log "Reparando $so:" "-> $pkg"
        PKGS="$PKGS $pkg"
      else
        log "Faltante $so:" "sin paquete automatico"
      fi
    done <<< "$MISS"
    [ -n "$PKGS" ] && apt-get install -y $PKGS && log "Librerias instaladas:" "$PKGS"
  else
    log "Librerias:" "sin conexion a internet para apt update"
  fi
fi

echo "== 6. Limpieza de cache APT y temporales =="
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/mg_remv.txt
log "Cache APT:" "limpia"

sync; sleep 2
END=$(used)
log "Espacio usado despues (MB):" "$END"
log "Espacio liberado (MB):" "$((START-END))"
log "Registro guardado en:" "$LOG"
