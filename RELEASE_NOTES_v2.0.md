<p align="center">
  <img src="https://raw.githubusercontent.com/Millerdevilomega/millergameapkOS/main/assets/banner.jpg" alt="millergameapkOS v2.0" width="100%">
</p>

# millergameapkOS v2.0 — Edición Rendimiento Ports y Cero Fricción

Gran actualización de **millergameapkOS** para **R36S y +50 placas/clones RK3326**, basada en **ArkOS / dArkOSen**.

## Novedades de v2.0
- **Motor de Rendimiento para Ports (`millergameapk_perf.sh`):**
  - **ZRAM `zstd`/`lz4` (640 MB)** automático al arrancar (sin swap en microSD — cero cierres por falta de RAM en Cuphead, Blasphemous, GTA SA y sin desgastar la SD).
  - **Modo TURBO PORTS** vs. **Modo EQUILIBRADO** en el Centro de Control (CPU + GPU Mali-G31 + Bus `DMC` con detección segura para todos los clones).
  - **Caché persistente de shaders** (`/roms/ports/.shader_cache`).
- **Emuladores pre-calibrados para RK3326 (`millergameapk_emulators.sh`):**
  - **RetroArch (32/64-bit):** menú en español, video multihilo y relación 4:3 nativa + **Auto-Guardar / Auto-Cargar** con 1 clic.
  - **PPSSPP (PSP):** `1x`, `Auto-Frameskip 1`, `HardwareTransform` + `VertexCache`.
  - **Flycast (Dreamcast):** VGA `640×480` + `frameskip 1`.
- **Doctor del Sistema y Cero Fricción (`millergameapk_doctor.sh`):**
  - **Chequeo de Salud y Velocidad de microSD** (detecta tarjetas genéricas lentas o en solo lectura).
  - **Restaurar Sistema y Controles SIN borrar partidas** (1 clic para reparar tema, idioma y hotkeys sin tocar tus juegos/saves).
  - **Exportador de Diagnóstico** (`EASYROMS/diagnostico_millergameapk.txt`) para soporte rápido en Telegram.
  - **Guía Rápida de Atajos** + `LEEME_PANTALLA_NEGRA.txt` en la partición `BOOT`.
- **Conectividad y Streaming:**
  - **Moonlight New** preinstalado y limpio (con portada uniforme `300×420` y descripción en español).
  - **USB-Tethering Android + Sincronización automática de reloj (NTP/HTTPS)** para descargar en las 3 tiendas sin Wi-Fi integrado y sin errores de certificado.
- **Actualizador Dual Seguro (`millergameapk_updater.sh`):**
  - Actualización **Online OTA** desde GitHub Releases y **Offline** vía `EASYROMS/updates/` con **rollback automático** — **nunca toca `BOOT`, kernel ni `.dtb`**.

## ¿Cómo instalar o actualizar?
- **Si ya tienes `millergameapkOS v1.0` (SIN reflashear ni perder partidas):**
  Descarga solo **`millergameapkOS_update_v2.0.0.tar.gz`** (`14 MB`), cópialo a `EASYROMS/updates/` (o extráelo directo en `EASYROMS`) y ejecuta *Restaurar / Actualizar* en el Centro de Control.
- **Instalación limpia desde cero (Rufus):**
  1. Descarga **`millergameapkOS_v2.0.7z.001`** y **`millergameapkOS_v2.0.7z.002`** en la misma carpeta y extrae `.001` con 7-Zip.
  2. Flashea **`millergameapkOS.img`** con Rufus.
  3. Ejecuta **`SELECT MODEL.bat`** en `BOOT` y enciende tu R36S.
