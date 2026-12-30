# M3U8DL İndirici — Kullanım Kılavuzu

> **Unutursan tek satır:** Tarayıcıda Cat-Catch ile videoyu yakala → `m3u8dl` / `N_m3u8DL-RE` butonuna bas → açılan pencerede indirme otomatik başlar → bitince dosya yolu ve boyutu görünür.

## 1. Günlük Kullanım (En Kolay Yol)

1. Film/dizi sayfasını tarayıcıda aç.
2. **Cat-Catch** eklentisini aç, m3u8 akışını yakala.
3. Eklentideki **m3u8dl** / **N_m3u8DL-RE** butonuna bas.
4. **M3U8DL İndirici** penceresi otomatik açılır, bağlantıyı alana koyar ve indirmeyi kendiliğinden başlatır.
5. İndirme bitince durum satırında kaydedilen dosyanın **tam yolu ve boyutu** yazar.
6. **Klasörü Aç** düğmesiyle dosyanın bulunduğu klasörü açabilirsin.

Başka hiçbir şey yapmana gerek yok. Pencereyi kapatabilirsin.

## 2. Uygulama Menüsünden Kullanım

1. Uygulama menüsünden **M3U8DL İndirici**'yi aç.
2. Bağlantı alanına `m3u8dl://...` veya doğrudan `https://...` adresini yapıştır.
   - İstersen **Panodan Yapıştır** düğmesini kullan.
3. **İndir** düğmesine bas.
4. Günlük alanında indirmenin durumunu izle.
5. Bitince **Klasörü Aç** ile dosyayı bul.

## 3. Penceredeki Düğmeler

| Düğme | Ne yapar? |
|---|---|
| **Panodan Yapıştır** | Panodaki bağlantıyı bağlantı alanına koyar. |
| **İndir** | İndirmeyi başlatır. |
| **İptal** | Çalışan indirmeyi durdurur. Geçici veriler silinmez; aynı bağlantıyla tekrar başlatınca kaldığı yerden devam eder. |
| **Klasörü Aç** | Kaydedilen dosyanın/klasörün bulunduğu yeri açar. |
| **Yardım** | Bu kılavuzun kısa halini uygulama içinde gösterir. |

## 4. Sık Görülen Mesajlar

| Mesaj | Anlamı / Ne yapmalı? |
|---|---|
| `[KUYRUK] Önceki indirme bitene kadar sırada bekleniyor...` | Başka bir indirme sürüyor. Bekle, sıra gelince otomatik başlar. |
| `[UYARI] İndirme başarısız (429 hız sınırı)...` | Sunucu hız sınırı koydu. Geçici veriler korunur, 20 saniye sonra otomatik tekrar denenir. |
| `[KURTARMA] ... --thread-count 1 --download-retry-count 15 ...` | Otomatik kurtarma başladı; müdahale gerekmez. |
| `[BAŞARILI] İndirme tamamlandı (Done).` | İş bitti. Kaydedilen dosyanın yolu ve boyutu hemen altında yazar. |
| `İptal edildi. Geçici veriler korundu...` | İndirmeyi sen durdurdun. Aynı bağlantıyı tekrar verirsen baştan başlamaz. |
| `İndirme başarısız oldu (çıkış kodu X)` | Tüm denemeler tükendi. Günlüğe ve geçici klasöre bak; aynı bağlantıyı tekrar denemek genelde işe yarar. |

## 5. Dosyalar Nereye Gidiyor?

| Ne? | Yol |
|---|---|
| İndirilen videolar | `~/İndirilenler/m3u8dl` (yoksa XDG indirme klasörü / `~/Downloads/m3u8dl`) |
| Geçici indirme verileri | `~/.cache/m3u8dl-tmp/dl-<hash>` |
| İşlem günlüğü | `~/.cache/m3u8dl-handler.log` |
| Kuyruk kilidi | `~/.cache/m3u8dl-handler.lock` |
| Uygulama | `~/.local/bin/m3u8dl-gui` |
| Terminal betiği | `~/.local/bin/m3u8dl-handler` |
| Kullanım kılavuzu | `~/.local/share/doc/m3u8dl-linux/KULLANIM.md` |
| Masaüstü başlatıcı | `~/Masaüstü/M3U8DL İndirici.desktop` |

## 6. Sorun Giderme

### Hiçbir şey açılmıyor
```bash
~/.local/bin/m3u8dl-gui --check
xdg-mime query default x-scheme-handler/m3u8dl
```
- İlk komut `GTK4: YOK` derse: `sudo apt install python3-gi gir1.2-gtk-4.0`
- İkinci komut `m3u8dl-gui.desktop` döndürmelidir.

### Protokol kaydı bozulmuş
```bash
cd ~/Projeler/m3u8dl-linux
./install.sh
```

### İndirme takıldı / hata verdi
Önce aynı bağlantıyı tekrar dene; geçici veriler korunduğu için kaldığı yerden devam eder. Günlüğe bak:
```bash
tail -n 50 ~/.cache/m3u8dl-handler.log
ls -lah ~/.cache/m3u8dl-tmp/
```

### Kullanılabilir disk alanını gör
```bash
df -h ~
du -sh ~/İndirilenler/m3u8dl ~/.cache/m3u8dl-tmp
```

### Güncelleme
```bash
cd ~/Projeler/m3u8dl-linux
git pull
./install.sh
```

### Kaldırma
```bash
cd ~/Projeler/m3u8dl-linux
./install.sh --uninstall
```

## 7. Komut Satırından Alternatif Kullanım

Terminalden doğrudan indirmek istersen:
```bash
~/.local/bin/m3u8dl-handler "m3u8dl://<base64-veri>"
```

Bağlantı ayrıştırmasını indirme yapmadan test etmek için:
```bash
~/.local/bin/m3u8dl-handler --dry-run "m3u8dl://<base64-veri>"
```

`m3u8dl://` bağlantısını sistem üzerinden test etmek için:
```bash
xdg-open "m3u8dl://<base64-veri>"
```

## 8. Arka Planda Neler Oluyor?

- Bağlantı UTF-8 Base64'ten güvenle çözülür ve `shlex.split` ile argümanlara ayrılır (`eval` kullanılmaz).
- Eksik ayarlar otomatik eklenir: kayıt klasörü, geçici klasör, User-Agent, Referer'dan türetilen Origin, ffmpeg yolu, mux ayarları.
- `flock` ile aynı anda tek indirme çalışır; diğerleri sıraya girer.
- `N_m3u8DL-RE` doğrudan çalıştırılır; çıktısı canlı olarak pencereye yazılır.
- 429 / Failed / hata durumunda 20 saniye beklenir ve `--thread-count 1 --download-retry-count 15` ile tekrar denenir.
- Sadece başarılı bitişte (`Done`, çıkış kodu 0) geçici klasör temizlenir.
