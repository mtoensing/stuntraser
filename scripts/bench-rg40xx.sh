#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TARGET="${RG40XX_USER:-root}@${RG40XX_HOST:-192.168.178.76}"
mkdir -p "$ROOT/.work/bench"
python3 "$ROOT/scripts/make-replay.py" "$ROOT/upstream/stuntracefx/tools/stuntracefx/plays/speed_novice_4wd.sfx" > "$ROOT/.work/bench/novice.input"
scp "$ROOT/.work/bench/novice.input" "$TARGET:/userdata/roms/ports/stuntraser/novice.input"
ssh "$TARGET" "es_pid=\$(pidof emulationstation); old_cpu=\$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor); trap 'kill -CONT \$es_pid 2>/dev/null || true; echo \$old_cpu > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor' EXIT; kill -STOP \$es_pid; echo performance > /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor; cd /userdata/roms/ports/stuntraser; mkdir -p bench-save; XDG_RUNTIME_DIR=/var/run PORT_RESDIR=\$PWD PORT_SAVEDIR=\$PWD/bench-save STUNTRASER_SWAP_INTERVAL=${STUNTRASER_SWAP_INTERVAL:-1} STUNTRASER_INTERNAL=${STUNTRASER_INTERNAL:-320x240} STUNTRASER_TIMINGS=\$PWD/timings.csv STUNTRASER_SHOT=\$PWD/last.ppm SRFX_PROFILE=1 ./stuntraser.aarch64 --input novice.input --updates ${1:-3600} > bench.log 2>&1"
scp "$TARGET:/userdata/roms/ports/stuntraser/timings.csv" "$TARGET:/userdata/roms/ports/stuntraser/bench.log" "$ROOT/.work/bench/"
python3 "$ROOT/scripts/benchmark.py" "$ROOT/.work/bench/timings.csv" 30
