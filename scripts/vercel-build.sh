#!/usr/bin/env bash
# Сборка Flutter Web для Vercel.
# Vercel не содержит Flutter SDK, поэтому скрипт устанавливает его сам
# (shallow-clone stable), включает веб-платформу и собирает release-бандл.
set -euo pipefail

FLUTTER_HOME="${FLUTTER_HOME:-$HOME/flutter-sdk-stable}"

# Flutter stable распаковывает артефакты утилитой unzip. Если в образе её нет,
# делаем минимальную замену на python3 -m zipfile.
if ! command -v unzip >/dev/null 2>&1; then
  echo "unzip not found in build image -> installing python3-based shim"
  mkdir -p "$HOME/.local/bin"
  cat > "$HOME/.local/bin/unzip" <<'SHIM'
#!/usr/bin/env bash
set -euo pipefail
zip=""
dest="."
while [ $# -gt 0 ]; do
  case "$1" in
    -d) dest="$2"; shift 2 ;;
    -*) shift ;;
    *) zip="$1"; shift ;;
  esac
done
exec python3 -m zipfile -e "$zip" "$dest"
SHIM
  chmod +x "$HOME/.local/bin/unzip"
  export PATH="$HOME/.local/bin:$PATH"
fi

# 1. Установка Flutter SDK (stable)
if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
  rm -rf "$FLUTTER_HOME"
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_HOME"
fi
export PATH="$FLUTTER_HOME/bin:$PATH"

# 2. Включение Flutter Web + отключение аналитики
flutter config --no-analytics --enable-web
flutter --version

# 3. Зависимости проекта
flutter pub get

# 4. Release-сборка Flutter Web
flutter build web --release

# 5. Контроль результата: Vercel должен получить непустой output
if [ ! -f build/web/index.html ]; then
  echo "ERROR: build/web/index.html не существует после сборки" >&2
  exit 1
fi
echo "OK: build/web готов"
ls -la build/web | head -20
