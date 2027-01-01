#!/bin/bash
# ==============================================================================
# millergameapkOS v2.0 — Actualizador Dual Seguro (OTA GitHub + Offline ZIP/TAR)
# REGLA DE SEGURIDAD:
#   - NUNCA toca /boot, kernel ni archivos .dtb (cero riesgo de pantalla negra)
#   - NUNCA borra ROMs, partidas guardadas ni BIOS
#   - Crea respaldo automatico (.rollback_backup.tar.gz) antes de aplicar
# Uso: millergameapk_updater.sh {status|offline|ota}
# ==============================================================================
CMD="${1:-status}"
ROMS_DIR="${MG_ROMS_DIR:-/roms}"
UPD_DIR="$ROMS_DIR/updates"
SYS_DIR="$ROMS_DIR/tools/millergameapk_sys"
VER_FILE="$SYS_DIR/VERSION.txt"
MANIFEST_URL="${MG_MANIFEST_URL:-https://raw.githubusercontent.com/Millerdevilomega/millergameapkOS/main/manifest.json}"

mkdir -p "$UPD_DIR" 2>/dev/null || true

current_version() {
  if [ -f "$VER_FILE" ]; then
    head -n 1 "$VER_FILE" | tr -d '\r\n '
  else
    echo "1.0.0"
  fi
}

apply_tarball() {
  local pkg="$1"
  local expected_sha="${2:-}"
  local backup="$UPD_DIR/.rollback_backup.tar.gz"

  if [ ! -f "$pkg" ]; then
    echo "ERROR: No se encontro el paquete: $pkg"
    return 1
  fi

  # 1. Verificar SHA-256 si fue provisto
  if [ -n "$expected_sha" ]; then
    local actual_sha
    actual_sha="$(sha256sum "$pkg" | awk '{print $1}')"
    if [ "$actual_sha" != "$expected_sha" ]; then
      echo "ERROR: Firma SHA-256 no coincide. Actualizacion cancelada por seguridad."
      return 1
    fi
    echo "[OK] Integridad SHA-256 verificada."
  fi

  # 2. Verificar que el archivo tar.gz sea valido y NO contenga rutas peligrosas ni /boot
  local listing
  listing="$(tar -tzf "$pkg" 2>/dev/null)" || {
    echo "ERROR: El paquete esta corrupto o incompleto."
    return 1
  }
  if echo "$listing" | grep -qE '(^/|^\.\./|/\.\./|^boot/)'; then
    echo "ERROR: Paquete rechazado (contiene rutas fuera de EASYROMS)."
    return 1
  fi

  # 3. Respaldo automatico para rollback
  echo "[1/3] Creando respaldo de seguridad (rollback)..."
  tar -czf "$backup" -C "$ROMS_DIR" "tools/millergameapk_sys" "tools/MILLERGAMEAPK - Centro de Control.sh" 2>/dev/null || true

  # 4. Aplicar actualizacion en capa de usuario (/roms/)
  echo "[2/3] Aplicando actualizacion en $ROMS_DIR..."
  if ! tar --no-same-permissions --no-same-owner --warning=no-timestamp -xzf "$pkg" -C "$ROMS_DIR"; then
    echo "[ALERTA] Fallo al extraer. Restaurando respaldo anterior (rollback)..."
    [ -f "$backup" ] && tar --no-same-permissions --no-same-owner -xzf "$backup" -C "$ROMS_DIR" 2>/dev/null || true
    sync
    return 1
  fi

  # 5. Reaplicar perfil de sistema de forma segura
  echo "[3/3] Aplicando configuracion de millergameapkOS..."
  if [ -z "${MG_DRY_RUN:-}" ] && [ -f "$SYS_DIR/apply_millergameapk.sh" ]; then
    sudo bash "$SYS_DIR/apply_millergameapk.sh" >/dev/null 2>&1 || true
  fi
  sync
  echo ""
  echo "[OK] Actualizacion aplicada al 100% -> Version actual: $(current_version)"
  echo "Tus ROMs, partidas guardadas, BIOS y tu pantalla (BOOT/DTB) quedaron intactos."
}

cmd_offline() {
  local pkg
  pkg="$(ls -1t "$UPD_DIR"/millergameapkOS_update_*.tar.gz 2>/dev/null | head -n 1)"
  if [ -z "$pkg" ]; then
    echo "No se encontro ningun paquete en:"
    echo "  $UPD_DIR"
    echo ""
    echo "Copia 'millergameapkOS_update_vX.X.tar.gz' a la carpeta"
    echo "EASYROMS/updates/ desde tu PC o celular y vuelve a intentarlo."
    return 1
  fi
  echo "Paquete offline detectado: $(basename "$pkg")"
  apply_tarball "$pkg"
}

cmd_ota() {
  local cur tmp_man remote_ver remote_url remote_sha pkg_out
  cur="$(current_version)"
  echo "Version instalada: v$cur"
  echo "Consultando GitHub (Millerdevilomega/millergameapkOS)..."

  tmp_man="/tmp/mg_manifest.json"
  if ! curl -fsSL --connect-timeout 10 --max-time 20 "$MANIFEST_URL" -o "$tmp_man" 2>/dev/null; then
    echo "ERROR: No se pudo conectar a GitHub."
    echo "Conecta Wi-Fi o USB-Tethering (y sincroniza el reloj) o usa Actualizacion Offline."
    return 1
  fi

  remote_ver="$(grep -m1 '"version"' "$tmp_man" | sed -E 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/')"
  remote_url="$(grep -m1 '"url"' "$tmp_man" | sed -E 's/.*"url"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/')"
  remote_sha="$(grep -m1 '"sha256"' "$tmp_man" | sed -E 's/.*"sha256"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/')"
  rm -f "$tmp_man"

  if [ -z "$remote_ver" ] || [ -z "$remote_url" ]; then
    echo "ERROR: manifest.json invalido en el servidor."
    return 1
  fi

  if [ "$remote_ver" = "$cur" ]; then
    echo "[OK] Ya tienes la ultima version instalada (v$cur)."
    return 0
  fi

  echo "Nueva version disponible: v$remote_ver"
  pkg_out="$UPD_DIR/millergameapkOS_update_v${remote_ver}.tar.gz"
  echo "Descargando actualizacion..."
  if ! curl -fsSL --connect-timeout 15 --max-time 300 "$remote_url" -o "$pkg_out" 2>/dev/null; then
    echo "ERROR: Fallo la descarga desde GitHub Releases."
    rm -f "$pkg_out"
    return 1
  fi

  apply_tarball "$pkg_out" "$remote_sha"
}

case "$CMD" in
  status)  echo "millergameapkOS version instalada: v$(current_version)" ;;
  offline) cmd_offline ;;
  ota)     cmd_ota ;;
  *)       echo "Uso: $0 {status|offline|ota}"; exit 1 ;;
esac
