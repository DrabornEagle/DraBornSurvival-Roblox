#!/usr/bin/env bash
# Bütün denemeler: araclar/dene.sh   (rojo, lune ve node yolda olmalı; yaklaşık bir dakika)
set -uo pipefail
cd "$(dirname "$0")/.."
G=$(mktemp -d); trap 'rm -rf "$G"' EXIT
rojo build default.project.json -o "$G/oyun.rbxl" >/dev/null || exit 1
cd test
ISLER=()
for b in dovus gorev dev ay afet arazi; do ISLER+=("sunucu $G/oyun.rbxl $b"); done
for b in "844 390 dokunmatik tam arayuz" "1280 720 fare tam arayuz" "844 390 dokunmatik yedek arayuz"; do ISLER+=("istemci $G/oyun.rbxl - $b"); done
for s in sovalye golge okcu bilge yaban demirci; do ISLER+=("istemci $G/oyun.rbxl - 844 390 dokunmatik tam sinif:$s"); done
for d in buzboynuz akrepsah kozkabuk vorlun oburgok disliay volkarth mordahan ulukoru zeval alazka; do ISLER+=("istemci $G/oyun.rbxl - 844 390 dokunmatik tam dev:$d"); done
ISLER+=("istemci $G/oyun.rbxl - 844 390 dokunmatik tam dunya" "istemci $G/oyun.rbxl - 844 390 dokunmatik tam afet:firtina,dolu,deprem,tipi,hortum,kumhortum,simsek,goktasi")
bir() {
  local g; g=$(mktemp -p "$1"); shift
  if timeout 240 lune run $* >"$g" 2>&1; then echo "✓ ${*/$G\//}" | sed 's#/tmp/[^ ]*##'; else echo "✗ $*"; tail -25 "$g" | cut -c1-400; return 1; fi
}
export -f bir; export G
printf '%s\n' "${ISLER[@]}" | xargs -P "$(nproc)" -I{} bash -c 'bir "$G" {}'
k=$?
node yayin.mjs || k=1
[ $k -eq 0 ] && echo "TAMAM: ${#ISLER[@]} oyun denemesi ve yayın betiği temiz" || echo "SORUN VAR"
exit $k
