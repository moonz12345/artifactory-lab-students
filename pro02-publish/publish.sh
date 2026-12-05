#!/usr/bin/env bash
# publish.sh — упаковка и публикация артефакта с проверкой результата
# Использование: ./publish.sh <версия>
set -euo pipefail

VERSION="${1:?Использование: ./publish.sh <версия>}"
PASSWORD="${ART_PASSWORD:?Задайте переменную ART_PASSWORD}"  # ВПИШИТЕ пароль
REPO="myapp-local"
ART_URL="http://localhost:8081/artifactory"
ART_NAME="myapp-$VERSION.tar.gz"

# Добавил переменную для опредления пути
APP_DIR="../task06-build-app/myapp"

# 1. ВПИШИТЕ команду упаковки каталога myapp в архив $ART_NAME
#    (вы делали это в задании 6):
echo "$VERSION" > "$APP_DIR/VERSION"
tar -czf "$ART_NAME" -C "$APP_DIR" .

# 2. Загружаем и запоминаем HTTP-код ответа
CODE=$(curl -s -u "admin:$PASSWORD" -o /dev/null -w "%{http_code}" \
  -T "$ART_NAME" \
  "$ART_URL/$REPO/myapp/$VERSION/$ART_NAME")

# 3. ВПИШИТЕ код успешной загрузки:
if [[ "$CODE" == "201" ]]; then
  echo "Опубликовано: $REPO/myapp/$VERSION/$ART_NAME"
else
  echo "Ошибка публикации: HTTP $CODE" >&2
  exit 1
fi

echo "Проверка целоcтности артефакта"
TMP_FILE="TMP_$ART_NAME"
curl -s -u "admin:$PASSWORD" -o "$TMP_FILE" \
  "$ART_URL/$REPO/myapp/$VERSION/$ART_NAME"

REMOTE_SHA256=$(shasum -a 256 "$TMP_FILE" | cut -d' ' -f1)
LOCAL_SHA256=$(shasum -a 256 "$ART_NAME" | cut -d' ' -f1)
echo "REMOTE_SHA256 = $REMOTE_SHA256"
echo "LOCAL_SHA256 = $LOCAL_SHA256"

if [[ "$REMOTE_SHA256" == "$LOCAL_SHA256" ]]; then
	echo "Артефакт цел. sha256 совпадают"
	rm -f "$TMP_FILE"
else 
	echo "Артефакт поврежден. sha256 отличаются" >&2
        rm -f "$TMP_FILE"	
	exit 1
fi

