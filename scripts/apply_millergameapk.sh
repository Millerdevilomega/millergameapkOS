#!/bin/bash
# ==============================================================================
# MILLERGAMEAPK - Configurador de Perfil y Marca del Sistema (Automatico)
# Aplica idioma espanol, tema es-theme-millergameapk, marca MILLERGAMEAPK
# y reemplaza cualquier texto de bienvenida o banner anterior.
# ==============================================================================
[ "$EUID" -eq 0 ] || exec sudo bash "$0" "$@"

echo "=========================================="
echo "  Configurando Sistema MILLERGAMEAPK...   "
echo "=========================================="

# 1. Nombre del sistema (hostname + banner MOTD + issue)
echo "MILLERGAMEAPK" > /etc/hostname
sed -i 's/127\.0\.1\.1.*/127.0.1.1\tMILLERGAMEAPK/g' /etc/hosts 2>/dev/null || true
hostname MILLERGAMEAPK 2>/dev/null || true

cat << 'EOF' > /etc/motd
==========================================
      millergameapkOS - R36S Edition
  TikTok: https://www.tiktok.com/@millergameapk
  GitHub: github.com/Millerdevilomega/millergameapkOS
==========================================
EOF

cat << 'EOF' > /etc/issue
Bienvenido a MILLERGAMEAPK OS \n \l

EOF

# 2. Reemplazar textos de bienvenida / Plymouth / scripts de arranque que muestren el nombre anterior
for f in \
  /usr/share/plymouth/themes/text.plymouth \
  /usr/share/plymouth/themes/*/*.plymouth \
  /etc/plymouth/plymouthd.conf \
  /etc/os-release \
  /usr/lib/os-release \
  /etc/lsb-release \
  /home/ark/.bashrc \
  /home/ark/.profile \
  /root/.bashrc \
  /etc/rc.local \
  /usr/local/bin/*.sh \
  /opt/system/Tools/*.sh; do
  [ -f "$f" ] || continue
  # Solo archivos de texto (nunca binarios)
  if file "$f" 2>/dev/null | grep -qi text; then
    sed -i -E 's/[Ww]elcome to [dD]?[Aa]rk[Oo][Ss][Ee]?[Nn]?([[:space:]]*[^"'\''\n]*)?/Bienvenido a MILLERGAMEAPK OS/g' "$f" 2>/dev/null || true
    sed -i -E 's/[dD][Aa]rk[Oo][Ss][Ee][Nn]/MILLERGAMEAPK/g' "$f" 2>/dev/null || true
  fi
done

# Actualizar initramfs de Plymouth si existe plymouth-set-default-theme
if [ -f /usr/share/plymouth/themes/text.plymouth ]; then
  sed -i 's/^title=.*/title=Bienvenido a MILLERGAMEAPK OS/' /usr/share/plymouth/themes/text.plymouth 2>/dev/null || true
fi

# 3. Localizar y configurar EmulationStation en espanol + tema es-theme-millergameapk
ES_CFG=""
for cand in /home/ark/.emulationstation/es_settings.cfg /root/.emulationstation/es_settings.cfg /etc/emulationstation/es_settings.cfg; do
  if [ -f "$cand" ]; then
    ES_CFG="$cand"
    break
  fi
done

set_es_opt() {
  local type="$1" key="$2" val="$3" file="$4"
  if grep -q "name=\"$key\"" "$file"; then
    sed -i "s|<$type name=\"$key\" value=\"[^\"]*\"|<$type name=\"$key\" value=\"$val\"|g" "$file"
  else
    sed -i "s|</config>|\t<$type name=\"$key\" value=\"$val\" />\n</config>|g" "$file"
  fi
}

if [ -n "$ES_CFG" ]; then
  cp -n "$ES_CFG" "${ES_CFG}.bak" 2>/dev/null || true
  set_es_opt "string" "Language" "es_MX" "$ES_CFG"
  if [ -d "/roms/themes/es-theme-millergameapk" ] || [ -d "/roms2/themes/es-theme-millergameapk" ] || [ -d "/etc/emulationstation/themes/es-theme-millergameapk" ]; then
    set_es_opt "string" "ThemeSet" "es-theme-millergameapk" "$ES_CFG"
  fi
  set_es_opt "bool" "VideoAudio" "true" "$ES_CFG"
  set_es_opt "bool" "ShowHelpPrompts" "true" "$ES_CFG"
  set_es_opt "bool" "ShowClock" "true" "$ES_CFG"
  set_es_opt "bool" "ShowBattery" "true" "$ES_CFG"
  set_es_opt "string" "TransitionStyle" "fade" "$ES_CFG"
fi

# 4. Asegurar idioma espanol en Portverse Hub
for pdir in /roms/ports/portversehub /roms2/ports/portversehub; do
  if [ -f "$pdir/gamedata/pv/i18n.lua" ]; then
    sed -i 's/local lang = "pt"/local lang = "es"/g' "$pdir/gamedata/pv/i18n.lua"
  fi
done

# 5. Activar ZRAM zstd (640 MB) y cache persistente de shaders (millergameapkOS v1.1/v2.0)
PERF_SH="$(cd "$(dirname "$0")" && pwd)/millergameapk_perf.sh"
if [ -f "$PERF_SH" ]; then
  bash "$PERF_SH" boot_init || true
fi

# 6. Aplicar perfiles pre-calibrados de emuladores para RK3326 (RetroArch, PPSSPP, Flycast)
EMU_SH="$(cd "$(dirname "$0")" && pwd)/millergameapk_emulators.sh"
if [ -f "$EMU_SH" ]; then
  bash "$EMU_SH" apply_profiles || true
fi

# 7. Registrar apartado principal "MILLERGAMEAPK OS" al inicio de es_systems.cfg (carrusel principal)
ES_SYS_CFG="/etc/emulationstation/es_systems.cfg"
if [ -f "$ES_SYS_CFG" ] && ! grep -q "<name>millergameapk</name>" "$ES_SYS_CFG"; then
  cp -n "$ES_SYS_CFG" "${ES_SYS_CFG}.bak" 2>/dev/null || true
  python3 -c '
p = "/etc/emulationstation/es_systems.cfg"
txt = open(p, "r", encoding="utf-8", errors="ignore").read()
block = """  <system>
    <name>millergameapk</name>
    <fullname>MILLERGAMEAPK OS</fullname>
    <path>/roms/millergameapk</path>
    <extension>.sh .SH</extension>
    <command>sudo chmod 666 /dev/tty1; bash %ROM%</command>
    <platform>millergameapk</platform>
    <theme>millergameapk</theme>
  </system>
"""
if "<systemList>" in txt and "<name>millergameapk</name>" not in txt:
    txt = txt.replace("<systemList>", "<systemList>\n" + block, 1)
    open(p, "w", encoding="utf-8").write(txt)
' 2>/dev/null || true
  echo "[OK] Apartado principal MILLERGAMEAPK OS registrado al inicio del menu."
fi

sync
echo "[OK] Sistema MILLERGAMEAPK configurado."
