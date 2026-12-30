#!/usr/bin/env bash
# M3U8DL Linux Handler + GUI kurulum betiği
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
APP_DIR="$HOME/.local/share/applications"
ICON_DIR="$HOME/.local/share/icons/hicolor/scalable/apps"
DOC_DIR="$HOME/.local/share/doc/m3u8dl-linux"

backup_if_exists() {
    local target="$1"
    if [ -e "$target" ] || [ -L "$target" ]; then
        cp -a -- "$target" "${target}.bak"
        echo "  Yedek: ${target}.bak"
    fi
}

if [ "${1:-}" = "--uninstall" ] || [ "${1:-}" = "-u" ]; then
    echo "Kaldırılıyor..."
    rm -f "$BIN_DIR/m3u8dl-handler" "$BIN_DIR/m3u8dl-gui"
    rm -f "$APP_DIR/m3u8dl-handler.desktop" "$APP_DIR/m3u8dl-gui.desktop"
    rm -f "$ICON_DIR/m3u8dl-gui.svg"
    rm -rf "$DOC_DIR"
    command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
    echo "Kaldırıldı. İndirilen dosyalar ve ~/.cache altındaki veriler korunmuştur."
    exit 0
fi

echo "M3U8DL Linux Handler + GUI kuruluyor..."

if ! command -v python3 >/dev/null 2>&1; then
    echo "HATA: python3 bulunamadı." >&2
    exit 1
fi
if ! command -v flock >/dev/null 2>&1; then
    echo "UYARI: flock bulunamadı; kuyruk kilidi çalışmayabilir." >&2
fi

GUI_OK=1
if ! python3 -c "import gi; gi.require_version('Gtk', '4.0')" >/dev/null 2>&1; then
    GUI_OK=0
    echo "UYARI: GTK4 Python bağları bulunamadı; GUI çalışmayabilir."
    echo "  Debian/Ubuntu : sudo apt install python3-gi gir1.2-gtk-4.0"
    echo "  Fedora        : sudo dnf install python3-gobject gtk4"
    echo "  Arch          : sudo pacman -S python-gobject gtk4"
fi

mkdir -p "$BIN_DIR" "$APP_DIR" "$ICON_DIR" "$DOC_DIR"

backup_if_exists "$BIN_DIR/m3u8dl-handler"
backup_if_exists "$BIN_DIR/m3u8dl-gui"
backup_if_exists "$APP_DIR/m3u8dl-handler.desktop"
backup_if_exists "$APP_DIR/m3u8dl-gui.desktop"

install -m 755 "$SCRIPT_DIR/m3u8dl-handler" "$BIN_DIR/m3u8dl-handler"
install -m 755 "$SCRIPT_DIR/m3u8dl-gui" "$BIN_DIR/m3u8dl-gui"
install -m 644 "$SCRIPT_DIR/m3u8dl-gui.svg" "$ICON_DIR/m3u8dl-gui.svg"
install -m 644 "$SCRIPT_DIR/KULLANIM.md" "$DOC_DIR/KULLANIM.md"

cat > "$APP_DIR/m3u8dl-gui.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=M3U8DL İndirici
Comment=Cat-Catch m3u8dl:// bağlantılarını N_m3u8DL-RE ile indirir
Exec="$BIN_DIR/m3u8dl-gui" %u
Icon=m3u8dl-gui
Terminal=false
Categories=AudioVideo;
MimeType=x-scheme-handler/m3u8dl;x-scheme-handler/m3u8dlre;
DESKTOP

cat > "$APP_DIR/m3u8dl-handler.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=M3U8DL Terminal Handler (Cat-Catch -> N_m3u8DL-RE)
Comment=Cat-Catch m3u8dl:// bağlantılarını terminalde N_m3u8DL-RE ile indirir
Exec="$BIN_DIR/m3u8dl-handler" %u
Icon=utilities-terminal
NoDisplay=true
Terminal=false
Categories=AudioVideo;
MimeType=x-scheme-handler/m3u8dl;x-scheme-handler/m3u8dlre;
DESKTOP

if [ "$GUI_OK" = "1" ]; then
    PROTO_DESKTOP="m3u8dl-gui.desktop"
else
    PROTO_DESKTOP="m3u8dl-handler.desktop"
fi

if command -v xdg-mime >/dev/null 2>&1; then
    xdg-mime default "$PROTO_DESKTOP" x-scheme-handler/m3u8dl
    xdg-mime default "$PROTO_DESKTOP" x-scheme-handler/m3u8dlre
else
    echo "UYARI: xdg-mime bulunamadı; protokol kaydı yapılamadı." >&2
fi

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
fi

echo
echo "Kurulum tamamlandı:"
echo "  Handler : $BIN_DIR/m3u8dl-handler"
echo "  GUI     : $BIN_DIR/m3u8dl-gui"
echo "  Protokol: $(command -v xdg-mime >/dev/null 2>&1 && xdg-mime query default x-scheme-handler/m3u8dl || echo "kaydedilemedi")"
if ! command -v N_m3u8DL-RE >/dev/null 2>&1 && [ ! -x "$HOME/.local/share/damla/bin/N_m3u8DL-RE" ]; then
    echo "  NOT: N_m3u8DL-RE PATH'te bulunamadı. Kurun veya M3U8DL_BIN ile yolunu belirtin."
fi
echo
echo "Başlatmak için uygulama menüsünden 'M3U8DL İndirici'yi açın."
