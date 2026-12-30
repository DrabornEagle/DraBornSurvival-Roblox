#!/usr/bin/env bash
# Yayın hattının ürettiği kimlikleri (gizli değildir) depoya işler
set -euo pipefail
cd "$(dirname "$0")/.."
git add -A roblox.json src/shared/Veri/Varlik.json 2>/dev/null || git add -A src/shared/Veri/Varlik.json
git diff --cached --quiet && { echo "değişiklik yok"; exit 0; }
git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" commit -qm "$1 [skip ci]"
for i in 1 2 3 4; do
  git push -q origin "HEAD:${GITHUB_REF_NAME}" && exit 0
  sleep $((i * 2)); git pull -q --rebase origin "${GITHUB_REF_NAME}"
done
echo "::error::Kimlikler depoya yazılamadı"; exit 1
