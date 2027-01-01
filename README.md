<p align="center">
  <img src="assets/banner.jpg" alt="millergameapkOS — Sistema Personalizado para R36S" width="100%">
</p>

<h1 align="center">millergameapkOS — R36S Edition</h1>

<p align="center">
  Sistema personalizado en español para la consola portátil <strong>R36S</strong>, basado en <strong>ArkOS / dArkOSen</strong>.<br>
  Listo para flashear con Rufus, elegir tu pantalla y jugar.
</p>

---

## Qué incluye `millergameapkOS` v2.0

- **Identidad visual propia (`millergameapkOS`):** pantallas de arranque (`logo.bmp` en todas las resoluciones), carga animada (`loading.mp4` / `loading.gif`), apagado (`shutdown.jpg`) y batería baja (`low_battery.bmp`).
- **Motor de Rendimiento para Ports:** **ZRAM `zstd` (640 MB)** automático al arrancar (sin swap en microSD), **Modo TURBO PORTS** (CPU + GPU Mali-G31 + Bus `DMC`) y **caché persistente de shaders**.
- **Emuladores pre-calibrados para RK3326 (640×480):** **RetroArch** en español con video multihilo y **Auto-Guardar** en 1 clic, **PPSSPP** (`1x` + `Auto-Frameskip 1`) y **Flycast** optimizados de fábrica.
- **Tema exclusivo `es-theme-millergameapk` activo por defecto** + **3 tiendas de Ports en español** (**R36S Ports Store** con `LÖVE 11.5` y lanzamiento directo, **Portverse Hub** y **OldBits Hub**) + **Moonlight New** limpio preinstalado.
- **Doctor del Sistema y Cero Fricción:** chequeo de salud/velocidad de microSD, botón **Restaurar Sistema y Controles sin borrar partidas**, guía rápida de atajos, `LEEME_PANTALLA_NEGRA.txt` en `BOOT` y exportador de diagnóstico para soporte.
- **Actualizador Dual Seguro (OTA GitHub + Offline `EASYROMS/updates/`):** actualiza scripts/tema con *rollback* automático sin tocar jamás `BOOT`, `.dtb` ni tus partidas, + **USB-Tethering Android y sincronización de reloj NTP**.

---

## Vistas previas del sistema

| HUB PRO 60 FPS (`Rendimiento`) | HUB PRO 60 FPS (`Marca y Atajos`) |
| :---: | :---: |
| <img src="assets/hub_pro_tab1.png" width="380"> | <img src="assets/hub_pro_tab5.png" width="380"> |

| Menú de consolas (`es-theme-millergameapk`) | 3 Tiendas de Ports en español |
| :---: | :---: |
| <img src="assets/preview_menu.jpg" width="380"> | <img src="assets/preview_stores.jpg" width="380"> |

| Arranque (`logo.bmp`) | Carga animada (`loading.mp4`) | Apagado (`shutdown.jpg`) | Batería baja (`low_battery.bmp`) |
| :---: | :---: | :---: | :---: |
| <img src="assets/boot.jpg" width="190"> | <img src="assets/loading.gif" width="190"> | <img src="assets/shutdown.jpg" width="190"> | <img src="assets/low_battery.jpg" width="190"> |

---

## Modelos de consolas compatibles (`SELECT MODEL.bat`)

Gracias a `SELECT MODEL.bat` (Windows), `SELECT MODEL MAC_OSX.sh` (macOS) y `DTB SELECTOR.apk` (Android) incluidos en la partición `BOOT`, **`millergameapkOS`** es compatible con **más de 50 placas y paneles** de la familia RK3326:

| Familia | Modelos y placas compatibles |
| :--- | :--- |
| **R36S / Originales** | **R36S** (V12 Panel 0 y 4, V21, V22, V30, Y02), **R36S Plus** (V20), **R36XX** (V21), **RK3326-D3** |
| **Serie H / Pro Max** | **R36H** (V20, V21), **R36H Pro Max** (V20), **R40 Pro Max** (V12), **R45H** (V11, V20, V22), **R46H** (V20, V22), **R50H** (V11), **R50S** (V30) |
| **Clones R36S / K36** | **R36S-V12 Clones** (Variantes 1, 2 y 3 — Paneles 1, 3, 8 y A), **G80C-MB V1.1** (Panel 8 y 9), **G80CA-MB V1.2 / V1.3** (Panel 8 y 9) |
| **Placas SoySauce** | **Y3506** (`V03`, `V04`, `V05` — revisiones 2024 y 2025) |

---

## Instalación (Rufus + Primer Arranque)

### 1. Descarga y descomprime la imagen
1. Ve a la pestaña **[Releases](../../releases)** y descarga **todas las partes** (`millergameapkOS_v1.0.7z.001`, `millergameapkOS_v1.0.7z.002`, etc.) en la **misma carpeta**.
2. Instala **[7-Zip](https://www.7-zip.org/)**, haz clic derecho sobre **`millergameapkOS_v1.0.7z.001`** → **7-Zip → Extraer aquí**.
3. Obtendrás el archivo listo para flashear: **`millergameapkOS.img`**.

### 2. Flashea la microSD con Rufus
1. Abre **[Rufus](https://rufus.ie/)**, selecciona tu microSD (recomendado 32 GB o superior, marca confiable) y elige **`millergameapkOS.img`**.
2. Presiona **EMPEZAR** y espera a que termine.

### 3. Selecciona tu modelo de pantalla R36S
1. Abre la partición **`BOOT`** que aparece en Windows tras terminar Rufus.
2. Ejecuta **`SELECT MODEL.bat`** y elige el panel correspondiente a tu consola R36S.
3. Expulsa la microSD de forma segura.

### 4. Primer arranque automático en la R36S
1. Inserta la microSD en tu R36S y enciéndela.
2. El sistema expandirá automáticamente `EASYROMS` al tamaño completo de tu tarjeta, aplicará el idioma español, el tema `es-theme-millergameapk`, las 3 tiendas y los hotkeys (`[1/4]` a `[4/4]`), y se reiniciará solo directo al menú principal.

> **Nota para Windows:** si después del primer arranque conectas la microSD a tu PC y Windows solo muestra `BOOT`, abre *Administración de discos*, haz clic derecho sobre `EASYROMS` y asígnale una letra de unidad.

---

## Verificación de integridad (SHA-256)

En cada Release se incluye `SHA256SUMS.txt` para comprobar que las partes se descargaron sin corrupción:

```powershell
Get-FileHash millergameapkOS_v1.0.7z.* -Algorithm SHA256
```

---

## Créditos, Licencia y Redes Oficiales

- **Autor y personalización:** **MILLERGAMEAPK**
- **TikTok oficial:** [https://www.tiktok.com/@millergameapk](https://www.tiktok.com/@millergameapk)
- **GitHub oficial:** [https://github.com/Millerdevilomega/millergameapkOS](https://github.com/Millerdevilomega/millergameapkOS)
- **Licencia:** Consulta [`LICENSE`](LICENSE) (atribución obligatoria a **MILLERGAMEAPK**; el sistema es 100% gratuito).
- **Base open-source:** **ArkOS** / **dArkOSen**, **PortMaster**, **Portverse Hub**, **OldBits Hub**, **R36S Ports Store** y **EmulationStation**.
