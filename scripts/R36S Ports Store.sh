#!/bin/bash
# R36S Ports Store (MILLERGAMEAPK Edition - Standalone LOVE 11.5 + Handoff Loop)
ORIG_XDG="${XDG_DATA_HOME:-$HOME/.local/share}"
ORIG_LD="${LD_LIBRARY_PATH:-}"

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

[ -f "$controlfolder/control.txt" ] && source "$controlfolder/control.txt"
[ -f "$controlfolder/device_info.txt" ] && source "$controlfolder/device_info.txt"
type get_controls >/dev/null 2>&1 && get_controls
[ -n "${CFW_NAME:-}" ] && [ -f "$controlfolder/mod_${CFW_NAME}.txt" ] && source "$controlfolder/mod_${CFW_NAME}.txt"

SELF_DIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd -P)"
GAMEDIR="$SELF_DIR/r36sportsbrstore"
cd "$GAMEDIR" || exit 1

mkdir -p "$GAMEDIR/conf" "$GAMEDIR/tmp"

# Variables requeridas por config.lua y fetch.sh de R36S Ports Store
export PORTSSTORE_OFFICIAL_PORTS_DIR="$SELF_DIR"
export PORTSSTORE_OFFICIAL_DIR="$GAMEDIR"
export PORTSSTORE_OFFICIAL_PORTS_AUTO="$SELF_DIR"
export PORTSSTORE_OFFICIAL_PM_DIR="$controlfolder"
export PORTSSTORE_OFFICIAL_XDG_ORIG="$ORIG_XDG"
export PORTSSTORE_OFFICIAL_LD_ORIG="$ORIG_LD"
if [ -n "$ORIG_LD" ]; then export PORTSSTORE_OFFICIAL_LD_SET=1; else export PORTSSTORE_OFFICIAL_LD_SET=0; fi
export PORTSSTORE_OFFICIAL_7Z="$GAMEDIR/bin/7zzs"
export PORTSSTORE_OFFICIAL_FIRMWARE="${CFW_NAME:-arkos}"

export XDG_DATA_HOME="$GAMEDIR/conf"
export LANG=es_MX.UTF-8
export LC_ALL=es_MX.UTF-8
export LOVE_GRAPHICS_USE_OPENGLES=1
export SDL_GAMECONTROLLERCONFIG="${sdl_controllerconfig:-$SDL_GAMECONTROLLERCONFIG}"

chmod +x "$GAMEDIR/bin/love" "$GAMEDIR/bin/7zzs" "$GAMEDIR/bin/aria2c-arm64" "$GAMEDIR/bin/session-arm64" "$GAMEDIR/bin/"*.sh 2>/dev/null || true

exec > "$GAMEDIR/launcher.log" 2>&1
echo "[R36S Ports Store] Starting at $(date) in $GAMEDIR"

run_love() {
  if [ -x "$GAMEDIR/bin/love" ] && [ -d "$GAMEDIR/libs" ]; then
    LD_LIBRARY_PATH="$GAMEDIR/libs:${ORIG_LD}" "$GAMEDIR/bin/love" "$GAMEDIR/game.love"
  elif [ -x "$SELF_DIR/portversehub/bin/love" ] && [ -d "$SELF_DIR/portversehub/libs" ]; then
    LD_LIBRARY_PATH="$SELF_DIR/portversehub/libs:${ORIG_LD}" "$SELF_DIR/portversehub/bin/love" "$GAMEDIR/game.love"
  elif [ -f "$controlfolder/runtimes/love_11.5/love.txt" ]; then
    source "$controlfolder/runtimes/love_11.5/love.txt"
    $LOVE_RUN "$GAMEDIR/game.love"
  elif command -v love >/dev/null 2>&1; then
    love "$GAMEDIR/game.love"
  else
    echo "ERROR: No se encontro motor LOVE 11.5 para R36S Ports Store."
    sleep 3
    return 1
  fi
}

while true; do
  rm -f "$GAMEDIR/conf/.run_port" "$GAMEDIR/conf/.run_port_target"
  run_love
  unset PORTSSTORE_OFFICIAL_RETURN PORTSSTORE_OFFICIAL_PORT_RC

  # Si el usuario eligio "INICIAR" un port dentro de la tienda, ejecutarlo con entorno limpio y volver
  if [ -f "$GAMEDIR/conf/.run_port" ]; then
    REQ="$(head -n 1 "$GAMEDIR/conf/.run_port" | tr -d '\r')"
    rm -f "$GAMEDIR/conf/.run_port"
    PORT_SCRIPT="${REQ%%|*}"
    PORT_ID="${REQ#*|}"
    [ -n "$PORT_SCRIPT" ] || break
    if [ -f "$SELF_DIR/$PORT_SCRIPT" ]; then
      echo "[R36S Ports Store] Lanzando port: $SELF_DIR/$PORT_SCRIPT"
      (
        export XDG_DATA_HOME="$ORIG_XDG"
        if [ -n "$ORIG_LD" ]; then export LD_LIBRARY_PATH="$ORIG_LD"; else unset LD_LIBRARY_PATH; fi
        cd "$SELF_DIR" && bash "$SELF_DIR/$PORT_SCRIPT"
      )
      PORT_RC=$?
      echo "[R36S Ports Store] Port finalizado con codigo $PORT_RC"
      export PORTSSTORE_OFFICIAL_PORT_RC="$PORT_RC"
      export PORTSSTORE_OFFICIAL_RETURN="port|$PORT_ID"
      continue
    fi
  fi
  break
done

type pm_finish >/dev/null 2>&1 && pm_finish
