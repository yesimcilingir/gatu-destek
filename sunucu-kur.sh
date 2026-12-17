#!/bin/bash
# GATU sayfalarini sunucuda otomatik gunceller. Sunucuda root olarak bir kez
# calistirilir; sonra 5 dakikada bir bu repodan yeni sayfalari ceker.
set -euo pipefail

REPO=https://github.com/yesimcilingir/gatu-destek.git
KAYNAK=/opt/gatu-destek
SITE=/var/www/site

[ -d "$SITE" ] || { echo "$SITE bulunamadi, hicbir sey degistirilmedi."; exit 1; }
command -v git >/dev/null || { apt-get update -qq && apt-get install -y -qq git; }
[ -d "$KAYNAK/.git" ] || git clone -q --depth 1 "$REPO" "$KAYNAK"

cat > /usr/local/bin/gatu-site-guncelle <<'BETIK'
#!/bin/bash
set -euo pipefail
cd /opt/gatu-destek
git fetch -q --depth 1 origin main
git reset -q --hard origin/main
# Yalnizca sayfalar kopyalanir; repodan hicbir betik calistirilmaz.
install -d /var/www/site/gatu
install -m 644 index.html privacy.html terms.html support.html /var/www/site/gatu/
install -m 644 kok/app-ads.txt /var/www/site/app-ads.txt
BETIK
chmod 755 /usr/local/bin/gatu-site-guncelle
echo '*/5 * * * * root /usr/local/bin/gatu-site-guncelle >/dev/null 2>&1' > /etc/cron.d/gatu-site
chmod 644 /etc/cron.d/gatu-site

/usr/local/bin/gatu-site-guncelle
echo "Tamam: GATU sayfalari guncellendi ve artik kendiliginden guncellenecek."
