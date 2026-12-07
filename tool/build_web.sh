#!/usr/bin/env bash
# Builds the web app for deployment (run from WSL, then: npx wrangler deploy).
#
# --pwa-strategy=none: no caching service worker, so a deploy is live on the
# next page load. The cleanup worker replaces the one older builds installed
# (see tool/service_worker_cleanup.js).
set -euo pipefail
cd "$(dirname "$0")/.."

/mnt/c/Windows/System32/cmd.exe /c "flutter build web --release --pwa-strategy=none"
cp tool/service_worker_cleanup.js build/web/flutter_service_worker.js
rm -f build/web/main.dart.js.map
echo "Web build ready in build/web"
