#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
docker image inspect stuntraser-dev:22.04 >/dev/null 2>&1 || docker build -t stuntraser-dev:22.04 - < Dockerfile
docker run --rm -v "$ROOT:/src" -w /src stuntraser-dev:22.04 bash -euc '
python3 scripts/shaders.py
cmake -S . -B build/arm64 -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_FLAGS="-mcpu=cortex-a53" -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=ON
cmake --build build/arm64 -j6
mkdir -p dist/stuntraser/shaders
cp build/arm64/stuntraser dist/stuntraser/stuntraser.aarch64
cp build/shaders/* dist/stuntraser/shaders/
cp -r portmaster/stuntraser/. dist/stuntraser/
cp portmaster/Stuntraser.sh dist/
file dist/stuntraser/stuntraser.aarch64
readelf -d dist/stuntraser/stuntraser.aarch64 | grep NEEDED
cd dist
zip -qr stuntraser.zip Stuntraser.sh stuntraser -x "*/cart.dat" "*.sfc" "*.smc" "*/save/*" "*/log.txt" "*/timings.csv"
'
