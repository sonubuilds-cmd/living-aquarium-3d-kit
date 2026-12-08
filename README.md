# Living Aquarium — Single-Package Installers (Windows & macOS)

This kit builds a **single install/uninstall package** for each OS containing your smooth 3D photorealistic aquarium (`shared/Aquarium_Wallpaper.html`):

- **Windows (`LivingAquarium-Setup.exe`):** One compressed installer (~45 MB, no admin rights required). Installs into `%LOCALAPPDATA%\LivingAquarium`, offers an optional **Start with Windows** checkbox, and uninstalls cleanly from **Windows Settings → Apps → Living Aquarium → Uninstall** (stopping the wallpaper and removing all files).
- **macOS (`LivingAquarium-macOS.dmg`):** One drag-to-Applications disk image. Drag `LivingAquarium.app` into **Applications** to install; drag it to **Trash** to remove completely.

## How to Build Both Packages (via GitHub Actions)
1. Replace the files in your GitHub repo with this folder (including `.github/workflows/build-release.yml`).
2. Open **Actions → Build Single-Package Installers → Run workflow**.
3. Download **`LivingAquarium-Windows-Installer`** (`LivingAquarium-Setup.exe`) and **`LivingAquarium-macOS-DMG`** (`LivingAquarium-macOS.dmg`).
