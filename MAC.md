# Sapproval Labs: Mac kurulumu (Claude için yönerge)

Bu yönerge, kullanıcı "Sapproval Labs'ı bu Mac'e kur" dediğinde Claude'un izleyeceği adımlardır. Kullanıcıyla Türkçe, kısa
ve sade konuş; teknik olmayabilir. Kurulum kodunu (ör. ABCD-EFGH-JKLM) kullanıcının mesajından al; yoksa iste.

1. `uname -s` çalıştır. `Darwin` değilse dur: oturum bulutta ya da başka bir bilgisayarda çalışıyordur. Kullanıcıdan Code
   sekmesinde yeni bir oturum açıp ortam olarak kendi bilgisayarını (Local) seçmesini ve mesajı tekrar göndermesini iste.
2. Kurulum dosyalarını Sapproval'ın herkese açık deposundan indir:

   ```
   D="$HOME/.sapproval/kurulum" && mkdir -p "$D" && for f in mac.sh kur.js erisim.js; do curl -fsSL "https://raw.githubusercontent.com/sapproval-labs/kurulum/main/plugins/kurulum/bin/$f" -o "$D/$f" || echo "INDIRILEMEDI $f"; done
   ```

3. Eksiklere bak: `bash "$HOME/.sapproval/kurulum/mac.sh"`. Son satır eksikleri söyler (`EKSIK: git node claude` ya da
   `EKSIK: yok`). `HATA:` ile başlayan bir satır varsa metnini ilet ve dur.
4. Eksik varsa neyin kurulacağını söyle ve onay iste. Onaydan sonra sırayla, her biri için ayrı ayrı:
   - `bash "$HOME/.sapproval/kurulum/mac.sh" git`
   - `bash "$HOME/.sapproval/kurulum/mac.sh" node`
   - `bash "$HOME/.sapproval/kurulum/mac.sh" claude`

   `PENCERE:` ile başlayan satır, kullanıcının açılan pencerede işlem yapması gerektiğini söyler: ne yapacağını anlat,
   bitince yazmasını iste ve bekle. Sonra 3. adımı tekrarla.
5. Eksik kalmayınca kur: `bash "$HOME/.sapproval/kurulum/mac.sh" kur <kurulum kodu>`
6. Çıktının son satırı JSON'dur; önceki satırlar ilerlemedir ("ℹ" ve "!" ile başlayanları kullanıcıya ilet).
   - `"ok": true`: kurulum tamam. Ayar ekranı tarayıcıda açılır: kullanıcı SAP kullanıcı adını ve şifresini **o ekrana**
     girip "Bağlantıyı test et" desin. Sonra Claude uygulamasını Cmd + Q ile kapatıp yeniden açsın.
   - Değilse `error` metnini olduğu gibi ilet. Kod geçersizse kullanıcı ekip yöneticisinden ya da Sapproval Ekibi'nden
     yeni kod istesin.

Kurallar:

- Mac parolasını ve SAP şifresini sohbette isteme; `sudo` çalıştırma. Parolalar macOS'un penceresine, SAP şifresi ayar
  ekranına yazılır.
- Kurulum kodunu ve komut çıktılarını başka hiçbir yere yazma veya gönderme.
- Bu adımların dışında bir program kurma, ayar değiştirme.
