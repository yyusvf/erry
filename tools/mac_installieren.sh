#!/bin/zsh
# Baut Erry für den Mac MIT Google-Zugangsdaten und installiert es nach
# /Applications. Ohne google_oauth.json bricht es ab: Eine Mac-App ohne
# Zugangsdaten synchronisiert nicht (so geschehen 7.–13.12.2026).
set -euo pipefail
cd "$(dirname "$0")/../app"
if [[ ! -s google_oauth.json ]]; then
  echo "app/google_oauth.json fehlt – ohne sie gibt es keinen Sync." >&2
  exit 1
fi
flutter build macos --release --dart-define-from-file=google_oauth.json
app=build/macos/Build/Products/Release/Erry.app
if [[ $(grep -a -c "apps.googleusercontent.com" "$app/Contents/Frameworks/App.framework/App") -eq 0 ]]; then
  echo "Build enthält keine Google-Zugangsdaten – nicht installiert." >&2
  exit 1
fi
osascript -e 'quit app "Erry"' 2>/dev/null || true
sleep 2
pkill -x Erry 2>/dev/null || true
ditto "$app" /Applications/Erry.app
open /Applications/Erry.app
echo "installiert (mit Google)"
