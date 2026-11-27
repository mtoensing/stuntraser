# Performance — hardware work in progress

Device: RG40XX-H, H700, Cortex-A53, Mali-G31; KNULLI SCARAB_H,
Linux 4.9.170 aarch64. Driver reports GLES 3.2 r20p0.

The first native prototype starts, displays the title/menu and reaches a
race with replayed input. SDL2 ALSA audio opens at 48 kHz stereo float when
`XDG_RUNTIME_DIR=/var/run` is set. Physical sound and player controls still
need confirmation beyond the software checks.

## Initial baseline, 2026-11-28

320x240 internal, scaled to 640x480. Stock governors. Release Cortex-A53/LTO.
Upstream novice 4WD replay, engine updates 1800–3599 (30 seconds of racing).

| Metric | Measured |
| --- | ---: |
| Average presentation FPS | 28.41 |
| Mean presentation interval | 35.20 ms |
| 99th percentile interval | 81.90 ms |
| 1% low (inverse mean of slowest 1% intervals) | 9.22 FPS |
| Worst interval | 127.42 ms |
| Samples | 852 |

Raw CSV and summary are in docs/benchmarks. This run included lazy shader
linking and diagnostic screenshots, so it is an early end-to-end baseline,
not a stable warmed-up performance claim. Game logic continued near 60 updates/s.
The screenshot showed missing player geometry, under investigation.

## Findings and ongoing changes

- Vertex SSBO limit is zero on this driver: read-only engine words now use
  R32UI textures in both shader stages.
- GLES lacks upstream's affine interpolation qualifiers and clip-distance
  extension on this driver. Pixel positions are reconstructed from perspective
  varyings; mesh clip planes use interpolated distances and fragment discard.
- UBO uploads per draw are replaced with one frame upload and aligned ranges.
- Repeated texture binds and sampler parameter changes are reduced using a
  binding cache and immutable samplers. New measurements pending.
- CPU governor performance tests restore the previous governor on exit;
  no permanent firmware or clock changes.

60 FPS and a completed race are not yet verified. Do not equate 60 game
updates, the engine's picture request count, or duplicate presentations with
60 distinct rendered race frames. Timings record engine update/between IDs.

## Subsequent measured stages

| Build stage | Average FPS | 1% low FPS | Mean frame ms |
| --- | ---: | ---: | ---: |
| State cache + CPU performance, ES still active | 29.44 | 11.31 | 33.97 |
| Float depth + paused ES + swap interval 0 | 42.15 | 15.13 | 23.73 |
| Overlapped game/render threads, same scene | 48.04 | 16.81 | 20.81 |

The float-depth target fixes missing player geometry. The earlier depth
fallback is not suitable for this game's reversed 1/Z depth range.
Three frame packet arenas prevent reuse while the next frame is built on
the game thread and the current one is being submitted on the render thread.
Native game updates remain timed by the original engine clock.

These development runs include a diagnostic readback every 120 frames.
Final performance runs must disable it. Starting directly over SSH must pause
EmulationStation and restore it afterwards, as the Sternenfuchs benchmark does;
otherwise its concurrent renderer distorts the result.

## Upload-stall fix

The CPU-written texture ring improves the same racing interval to **58.65 FPS**
(mean 17.05 ms, 1% low 19.46 FPS). Diagnostic readbacks remain enabled in this
run, including a 57.22 ms worst interval. Raw data: `2026-11-28-texture-ring.csv`.

Before the fix, upload submission alone averaged about 9.7 ms in a racing
sample, with a 14.4 ms median: writes to a texture still being sampled waited
for the previous GPU frame. Rotating the CPU-written textures, uniform buffers
and word textures avoids overwriting those inputs.
