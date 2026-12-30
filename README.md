# M3U8DL İndirici (Linux)

Cat-Catch tarayıcı eklentisinin ürettiği `m3u8dl://` bağlantılarını karşılayan, `N_m3u8DL-RE` motoruyla indiren **tek pencereli sade GTK4 arayüzü** ve terminal betiği.

## Özellikler

- **Basit arayüz:** Bağlantı alanı, `Panodan Yapıştır`, `İndir`, `İptal`, canlı günlük ve `Klasörü Aç`.
- **Tek tıkla kullanım:** Cat-Catch'te `m3u8dl` bağlantısına tıklandığında GUI açılır ve indirmeyi otomatik başlatır.
- **Güvenli ayrıştırma:** `m3u8dl://` / `m3u8dlre://` öneki, sondaki `/` ve URL kodlaması temizlenir; UTF-8 Base64 `shlex.split` ile ayrıştırılır. `eval` kullanılmaz; Türkçe karakterler ve tırnaklar korunur.
- **Eşzamanlı indirme kuyruğu:** `flock` kilidi sayesinde ikinci indirme çakışmaz; *"Önceki indirme bitene kadar sırada bekleniyor..."* mesajıyla sıra bekler.
- **Akıllı 429 kurtarma:** Hata / `429` / `Failed` durumunda 20 saniye bekleyip `--thread-count 1 --download-retry-count 15` ile kaldığı yerden otomatik tekrar dener.
- **Güvenli geçici klasör:** Her indirme için ayrı `~/.cache/m3u8dl-tmp/dl-<hash>` kullanılır; başarısız denemede veriler korunur, yalnızca başarılı bitişte (`Done`, çıkış kodu `0`) temizlenir.
- **Türkçe karakter desteği:** Dosya adlarındaki Türkçe karakterler ve tırnaklar bozulmadan `N_m3u8DL-RE` ikilisine aktarılır.
- **Otomatik ikili tespiti:** `N_m3u8DL-RE` ve `ffmpeg` PATH ve bilinen yollardan otomatik bulunur.
- **Dosya raporu:** Başarıda kaydedilen dosyanın tam yolu ve boyutu gösterilir.

## Hızlı Kullanım (Unutursan Buraya Bak)

1. Tarayıcıda **Cat-Catch** ile videoyu yakala.
2. **m3u8dl / N_m3u8DL-RE** butonuna bas.
3. Açılan **M3U8DL İndirici** penceresinde indirme otomatik başlar.
4. Bitince dosyanın yolu ve boyutu görünür; **Klasörü Aç** ile açabilirsin.

Uygulama içindeki **Yardım** düğmesi de aynı adımları gösterir.
Ayrıntılı anlatım, sık sorulan durumlar ve sorun giderme: **[KULLANIM.md](KULLANIM.md)**

## Ekran Görüntüsü

![M3U8DL İndirici](docs/screenshot.png)

## Gereksinimler

- Linux (X11 veya Wayland)
- `python3`
- GTK4 Python bağları (GUI için):
  - Debian/Ubuntu: `sudo apt install python3-gi gir1.2-gtk-4.0`
  - Fedora: `sudo dnf install python3-gobject gtk4`
  - Arch: `sudo pacman -S python-gobject gtk4`
- `N_m3u8DL-RE` (PATH'te veya `~/.local/share/damla/bin/N_m3u8DL-RE` gibi bilinen yollarda)
- `ffmpeg`
- `flock`, `xdg-mime`, `update-desktop-database` (util-linux / xdg-utils / desktop-file-utils)

## Kurulum

```bash
git clone https://github.com/rasfergard936-crypto/m3u8dl-linux.git
cd m3u8dl-linux
./install.sh
```

Kurulum betiği:

- `m3u8dl-handler` ve `m3u8dl-gui` dosyalarını `~/.local/bin/` altına kopyalar (`chmod +x`).
- Mevcut dosyaların `.bak` yedeğini alır.
- `~/.local/share/applications/` altına masaüstü kayıtlarını oluşturur.
- `xdg-mime default` ile `x-scheme-handler/m3u8dl` ve `x-scheme-handler/m3u8dlre` protokollerini GUI'ye bağlar.
- `update-desktop-database` çalıştırır.

Kaldırmak için:

```bash
./install.sh --uninstall
```

## Kullanım

### Uygulama menüsünden
Uygulama menüsünde **M3U8DL İndirici**'yi açın, bağlantıyı yapıştırın ve **İndir**'e basın.

### Cat-Catch ile tek tıkla
1. Tarayıcıda Cat-Catch ile m3u8 akışını yakalayın.
2. `m3u8dl` / `N_m3u8DL-RE` butonuna basın.
3. Sistem `m3u8dl://...` bağlantısını GUI'ye iletir; GUI açılır, bağlantıyı alana koyar ve indirmeyi otomatik başlatır.

### Komut satırından
```bash
m3u8dl-gui "m3u8dl://<base64-veri>"
m3u8dl-gui "https://ornek.com/video.m3u8"
# veya terminal arayüzü:
m3u8dl-handler "m3u8dl://<base64-veri>"
```

Bağlantı ayrıştırmasını indirme yapmadan görmek için:

```bash
m3u8dl-handler --dry-run "m3u8dl://<base64-veri>"
```

## Varsayılan Yollar

| Amaç | Yol |
|---|---|
| Kayıt klasörü | `~/İndirilenler/m3u8dl` (yoksa XDG indirme klasörü / `~/Downloads/m3u8dl`) |
| Geçici klasörler | `~/.cache/m3u8dl-tmp/dl-<hash>` |
| İşlem günlüğü | `~/.cache/m3u8dl-handler.log` |
| Kilit dosyası | `~/.cache/m3u8dl-handler.lock` |
| Betikler | `~/.local/bin/m3u8dl-handler`, `~/.local/bin/m3u8dl-gui` |
| Masaüstü kayıtları | `~/.local/share/applications/m3u8dl-gui.desktop`, `m3u8dl-handler.desktop` |

## Ortam Değişkenleri

| Değişken | Açıklama |
|---|---|
| `M3U8DL_BIN` | `N_m3u8DL-RE` ikilisinin yolu |
| `M3U8DL_FFMPEG_BIN` | `ffmpeg` ikilisinin yolu |
| `M3U8DL_HANDLER` | GUI'nin kullanacağı `m3u8dl-handler` yolu |
| `M3U8DL_RETRY_WAIT` | 429 sonrası bekleme süresi (varsayılan `20` saniye) |
| `M3U8DL_LOCK_FILE` | Kuyruk kilidi dosyası yolu |

## Çalışma Mantığı

1. Cat-Catch bağlantısı Base64 koddan UTF-8 olarak çözülür ve `shlex.split` ile güvenli biçimde argümanlara ayrılır.
2. Eksik ayarlar eklenir: kayıt klasörü, geçici klasör, `User-Agent`, `Referer`'dan türetilen `Origin`, `ffmpeg` yolu, mux ayarları.
3. `flock` kilidi alınır; başka indirme varsa sıra beklenir.
4. `N_m3u8DL-RE` doğrudan çalıştırılır, çıktı canlı olarak GUI günlüğüne aktarılır.
5. Hata / 429 / Failed durumunda 20 saniye beklenir ve tekrar denenir.
6. Başarıda geçici klasör silinir, kaydedilen dosyanın yolu ve boyutu gösterilir.

## Lisans

MIT — bkz. [LICENSE](LICENSE).

Bu proje [N_m3u8DL-RE](https://github.com/nilaoda/N_m3u8DL-RE) motorunu ve [Cat-Catch](https://github.com/xifangczy/cat-catch) eklentisini kullanır. Bu araçların lisansları kendilerine aittir.
