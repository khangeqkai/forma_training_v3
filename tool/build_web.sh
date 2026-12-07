#!/usr/bin/env bash
# Builds the web app for deployment (run from WSL, then: npx wrangler deploy).
#
# --pwa-strategy=none: no caching service worker, so a deploy is live on the
# next page load. The cleanup worker replaces the one older builds installed
# (see tool/service_worker_cleanup.js).
#
# --no-web-resources-cdn: CanvasKit is served from our own domain, not
# www.gstatic.com, so the Content Security Policy in web/_headers stays
# first-party.
set -euo pipefail
cd "$(dirname "$0")/.."

/mnt/c/Windows/System32/cmd.exe /c "flutter build web --release --pwa-strategy=none --no-web-resources-cdn"
cp tool/service_worker_cleanup.js build/web/flutter_service_worker.js
rm -f build/web/main.dart.js.map

if [ ! -f build/web/_headers ]; then
  echo "build/web/_headers is missing: the deploy would have no security headers" >&2
  exit 1
fi
echo "Web build ready in build/web"
