<p align="center">
  <img src="assets/banner.jpg" alt="millergameapkOS — Sistema Personalizado para R36S" width="100%">
</p>

<h1 align="center">millergameapkOS — R36S Edition</h1>

<p align="center">
  Sistema personalizado en español para la consola portátil <strong>R36S</strong>, basado en <strong>ArkOS / dArkOSen</strong>.<br>
  Listo para flashear con Rufus, elegir tu pantalla y jugar.
</p>

---

## Qué incluye `millergameapkOS` v1.0

- **Identidad visual propia (`millergameapkOS`):** pantallas de arranque (`logo.bmp` en todas las resoluciones), carga animada (`loading.mp4` / `loading.gif`), apagado (`shutdown.jpg`) y batería baja (`low_battery.bmp`).
- **Tema exclusivo `es-theme-millergameapk` activo por defecto:** interfaz en español tipo cartelera 4×2 con iconos y fondos personalizados por consola, reproducción automática de videos y barra superior compatible con el ícono de Wi-Fi.
- **3 tiendas de Ports preconfiguradas en español:**
  - **R36S Ports Store** (con motor `LÖVE 11.5` integrado, idioma `es` y lanzamiento directo de juegos).
  - **Portverse Hub** (configurado en español).
  - **OldBits Hub**.
- **Hotkeys mejorados (`ogage`)** y **Centro de Control `millergameapkOS`** en la sección de herramientas.
- **Sistema 100% limpio desde el primer arranque:** sin juegos de ejemplo preinstalados, música ambiental incluida y soporte intacto para **`SELECT MODEL.bat`** y todos los paneles DTB de R36S.

---

## Vistas previas del sistema

| Menú de consolas (`es-theme-millergameapk`) | 3 Tiendas de Ports en español |
| :---: | :---: |
| <img src="assets/preview_menu.jpg" width="380"> | <img src="assets/preview_stores.jpg" width="380"> |

| Arranque (`logo.bmp`) | Carga animada (`loading.mp4`) | Apagado (`shutdown.jpg`) | Batería baja (`low_battery.bmp`) |
| :---: | :---: | :---: | :---: |
| <img src="assets/boot.jpg" width="190"> | <img src="assets/loading.gif" width="190"> | <img src="assets/shutdown.jpg" width="190"> | <img src="assets/low_battery.jpg" width="190"> |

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

## Créditos y agradecimientos

- **Autor y personalización:** **MILLERGAMEAPK**
- **Base del sistema:** **ArkOS** / **dArkOSen** (proyecto open-source de la comunidad)
- **Ecosistema de Ports:** **PortMaster**, **Portverse Hub**, **OldBits Hub**, **R36S Ports Store** y **EmulationStation**.
