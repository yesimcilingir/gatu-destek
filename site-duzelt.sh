#!/bin/bash
# yesimy.com.tr: sans carkini ve ilgili metinleri kaldirir, aydinlatma metnini
# yeniler, acilmayan /delanne ve /takip sayfalarinin dosya izinlerini duzeltir.
# Once yedek alir. Tekrar calistirmak zarar vermez.
set -euo pipefail
SITE="${SITE:-/var/www/site}"
YEDEK="${YEDEK:-/root/site-yedek-$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$YEDEK"
cp -p "$SITE/index.html" "$YEDEK/"
[ ! -f "$SITE/aydinlatma.html" ] || cp -p "$SITE/aydinlatma.html" "$YEDEK/"

SITE="$SITE" python3 - <<'PY'
import os, re, sys
p = os.path.join(os.environ['SITE'], 'index.html')
s = open(p, encoding='utf-8').read()
if 'id="cark"' in s:
    def cut(pattern, name):
        global s
        s, n = re.subn(pattern, '', s, flags=re.S)
        if n != 1:
            sys.exit(f'{name}: beklenen 1, bulunan {n}. Hicbir sey degistirilmedi.')
    cut(r'[ \t]*<p class="sub" data-tr="Ayrıca indirim kodu[^\n]*\n', 'giris cumlesi')
    cut(r'[ \t]*<section class="apps wheel" id="cark">.*?</section>\n?', 'cark bolumu')
    cut(r'// ---- çark ----.*?(?=const STORE=)', 'cark kodu')
    cut(r'setTimeout\(\(\)=>\{try\{drawWheel\(\)\}catch\(e\)\{\}\},0\);', 'dil kodu')
    cut(r'(?m)^drawWheel\(\);\n', 'cizim')
    cut(r'(?m)^if\(document\.fonts&&document\.fonts\.ready\)document\.fonts\.ready\.then\(\(\)=>\{try\{drawWheel\(\)\}catch\(e\)\{\}\}\);\n', 'yazi tipi')
    if 'drawWheel' in s or '/api/spin' in s:
        sys.exit('Cark kodu tam temizlenemedi. Hicbir sey degistirilmedi.')
    open(p, 'w', encoding='utf-8').write(s)
    print('Cark kaldirildi.')
else:
    print('Cark zaten yok.')

open(os.path.join(os.environ['SITE'], 'aydinlatma.html'), 'w', encoding='utf-8').write('''<!doctype html>
<html lang="tr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Aydınlatma Metni — yesimy.com.tr</title>
  <link rel="stylesheet" href="pages.css">
</head>
<body>
  <main>
<header><span class="badge">yesimy.com.tr</span></header>
<nav aria-label="Pages"><a href="/">Ana sayfa</a><a href="/delanne/">del anneee!</a><a href="/takip/">Follower Analytics</a><a href="/gatu/">GATU</a></nav>
<section>
      <h2>KVKK Aydınlatma Metni / Privacy Notice</h2>
      <p class="meta">Son güncelleme / Last updated: 17 Aralık 2026 / December 17, 2026</p>
      <p><strong>Veri sorumlusu:</strong> Yeşim Yaren Çilingir — <a class="email" href="mailto:yesim@yesimy.com.tr">yesim@yesimy.com.tr</a></p>
      <p>Bu metin yalnızca bu internet sitesi içindir. Her uygulamanın kendi gizlilik sayfası vardır.</p>
      <h3>İşlenen veriler</h3>
      <p>Siteyi açtığında IP adresin, tarayıcı ve cihaz türün, ziyaret ettiğin sayfa ve ziyaret zamanı. Bana mail atarsan e-posta adresin ve yazdıkların.</p>
      <h3>Amaç ve hukuki sebep</h3>
      <p>Siteyi göstermek, güvenliğini sağlamak ve kaç kişinin ziyaret ettiğini görmek; mailine cevap vermek. Hukuki sebep: meşru menfaat (KVKK madde 5/2-f). Veriler, siteyi ziyaret ettiğinde otomatik olarak, mailde ise senin göndermenle toplanır.</p>
      <h3>Aktarım</h3>
      <p>Site Cloudflare üzerinden sunulur ve ziyaret istatistiği Cloudflare Web Analytics ile tutulur. Mailler Cloudflare ve Gmail üzerinden gelir. Bu sağlayıcılar yurt dışında veri işleyebilir. Veri satılmaz, reklam için paylaşılmaz.</p>
      <h3>Eski çark kayıtları</h3>
      <p>Sitedeki şans çarkı kaldırıldı. Çarka katılanların e-posta ve IP kayıtları, katıldıkları tarihten yaklaşık 30 gün sonra otomatik silinir.</p>
      <h3>Hakların</h3>
      <p>KVKK madde 11 uyarınca bilgi isteme, düzeltme, silme ve itiraz haklarına sahipsin. Başvuru: <a class="email" href="mailto:yesim@yesimy.com.tr">yesim@yesimy.com.tr</a>. Kişisel Verileri Koruma Kurulu'na da şikâyette bulunabilirsin.</p>
      <h3>English</h3>
      <p>When you visit this website, your IP address, browser and device type, the page and the time of the visit are processed to show the site, keep it secure and count visits. If you email me, I use your address and message only to reply. The site runs on Cloudflare, including Cloudflare Web Analytics, and emails arrive through Cloudflare and Gmail; they may process data outside Turkey. Data is not sold. The prize wheel has been removed; records of past spins are deleted about 30 days after the spin. To exercise your rights, write to <a class="email" href="mailto:yesim@yesimy.com.tr">yesim@yesimy.com.tr</a>.</p>
</section>
  </main>
</body>
</html>
''')
print('Aydinlatma metni yenilendi.')
PY

chmod 644 "$SITE/index.html" "$SITE/aydinlatma.html"
[ ! -f "$SITE/pages.css" ] || chmod 644 "$SITE/pages.css"
for k in delanne takip; do
  if [ -d "$SITE/$k" ]; then
    find "$SITE/$k" -type d -exec chmod 755 {} +
    find "$SITE/$k" -type f -exec chmod 644 {} +
  else
    echo "Uyari: /$k klasoru sunucuda yok."
  fi
done
echo "Tamam. Yedek: $YEDEK"
