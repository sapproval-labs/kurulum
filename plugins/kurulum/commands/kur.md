---
description: Sapproval Labs'ı kurulum kodunuzla kurar
argument-hint: <kurulum kodu, ör. ABCD-EFGH-JKLM>
allowed-tools: Bash(node:*), Bash(winget:*), Bash(bash "${CLAUDE_PLUGIN_ROOT}/bin/mac.sh":*)
---

Kullanıcı Sapproval Labs'ı kurmak istiyor. Kurulum kodu: `$ARGUMENTS`

Türkçe, kısa ve sade konuş; kullanıcı teknik olmayabilir.

1. Kod boşsa kullanıcıdan davet e-postasındaki kurulum kodunu iste (ör. ABCD-EFGH-JKLM) ve dur.
2. Windows'ta şunu çalıştır:

   ```
   node "${CLAUDE_PLUGIN_ROOT}/bin/kur.js" --ayarlar $ARGUMENTS
   ```

   Mac'te önce eksiklere bak: `bash "${CLAUDE_PLUGIN_ROOT}/bin/mac.sh"`. Son satır eksikleri söyler
   (`EKSIK: git node claude` ya da `EKSIK: yok`).
   - Eksik varsa neyin kurulacağını söyle ve onay iste; onaydan sonra her eksik için ayrı ayrı
     `bash "${CLAUDE_PLUGIN_ROOT}/bin/mac.sh" git` (ya da `node`, `claude`) çalıştır. `PENCERE:` ile başlayan satır,
     kullanıcının açılan pencerede işlem yapması gerektiğini söyler: anlat, bitince yazmasını iste ve bekle; sonra
     eksiklere yeniden bak. `HATA:` satırının metnini ilet ve dur.
   - Eksik kalmayınca: `bash "${CLAUDE_PLUGIN_ROOT}/bin/mac.sh" kur $ARGUMENTS`

3. Çıktının son satırı JSON'dur (`{"ok": ..., "need"?: ..., "manual"?: [...], "error"?: ...}`); önceki satırlar
   ilerlemeyi gösterir ("ℹ" ile başlayan satırları da kullanıcıya ilet):
   - `"need": "node"` (Windows): Node.js yok ya da eski (22.19 veya üstü gerekli). Kullanıcıya Node.js'in kurulacağını söyle, onay
     verirse `winget install --id OpenJS.NodeJS.LTS -e --source winget --accept-source-agreements --accept-package-agreements`
     çalıştır, sonra kullanıcıdan Claude'u kapatıp açmasını ve `/kurulum:kur <kod>` komutunu tekrar yazmasını iste.
     `node` komutu hiç bulunamadıysa da aynısını yap.
   - `"need": "git"` (Windows): aynı şekilde `Git.Git` paketiyle.
   - `"manual"` listesi doluysa: bu satırları kullanıcıya kod bloğu olarak ver ve sohbet kutusuna sırayla yazmasını iste
     (sen slash komutu çalıştıramazsın). Yazdıktan sonra `/kurulum:kur` komutunu tekrar yazmasını söyle; kurulum kaldığı yerden devam eder.
   - `"ok": true`: kurulumun tamamlandığını söyle. Ayar ekranı tarayıcıda açılır: kullanıcı SAP kullanıcı adını ve
     şifresini o ekrana girip "Bağlantıyı test et" desin, sonra Claude uygulamasını tamamen kapatıp yeniden açsın. Ekran
     açılmadıysa yeniden açılıştan sonra sohbet kutusuna `/sapproval:setup` yazsın.
   - Diğer hatalarda `error` metnini olduğu gibi ilet; kod geçersizse ekip yöneticisinden ya da Sapproval Ekibi'nden yeni kod istemesini söyle.
4. Mac parolasını ve SAP şifresini sohbette isteme. Kurulum kodunu, çıktıdaki anahtarları veya dosya içeriklerini başka
   hiçbir yere yazma veya gönderme.
