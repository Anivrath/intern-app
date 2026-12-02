#!/bin/bash
set -u
NEW_IMAGE="$1"
HEALTH_PATH="$2"
NAME=intern-app
OLD=intern-app-old

echo "== Pull new image"
sudo env HOME=/tmp docker-credential-gcr configure-docker --registries=asia-south1-docker.pkg.dev > /dev/null
sudo docker --config /tmp/.docker pull "$NEW_IMAGE" || { echo "PULL FAILED"; exit 1; }

echo "== Keep the old container for rollback"
sudo docker rm -f "$OLD" > /dev/null 2>&1 || true
if sudo docker ps -a --format '{{.Names}}' | grep -qx "$NAME"; then
  sudo docker stop "$NAME" > /dev/null
  sudo docker rename "$NAME" "$OLD"
fi

echo "== Start new container"
sudo docker run -d --name "$NAME" --restart=always -p 8080:8080 "$NEW_IMAGE" > /dev/null

echo "== Health check loop"
OK=0
i=1
while [ "$i" -le 10 ]; do
  CODE=$(curl -s -o /dev/null -w '%{http_code}' "http://localhost:8080${HEALTH_PATH}")
  echo "attempt $i: HTTP $CODE"
  if [ "$CODE" = "200" ]; then OK=1; break; fi
  i=$((i + 1))
  sleep 3
done

if [ "$OK" = "1" ]; then
  echo "== Healthy: removing old container"
  sudo docker rm -f "$OLD" > /dev/null 2>&1 || true
  curl -s http://localhost:8080/version; echo
  echo "DEPLOY OK"
  exit 0
fi

echo "== UNHEALTHY: rolling back"
sudo docker rm -f "$NAME" > /dev/null 2>&1 || true
if sudo docker ps -a --format '{{.Names}}' | grep -qx "$OLD"; then
  sudo docker rename "$OLD" "$NAME"
  sudo docker start "$NAME" > /dev/null
  echo "Rolled back, VM now serves:"
  curl -s http://localhost:8080/version; echo
fi
echo "DEPLOY FAILED, ROLLED BACK"
exit 1
