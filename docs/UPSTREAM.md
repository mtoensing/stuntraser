# Upstream inspection, 2026-11-28

- jeff-strutb/stuntracefx: 61b46e8065c49650e03ce7a1bc2532e56192907a
  (see actual submodule gitlink; native/stuntracefx is the current native game).
- jeff-strutb/nativeshvc: c024932eb75a5ef4ee3aec7956b0d593db822135.
  Renderer abstraction: src/render/rr.h. Existing backends: Metal, Vulkan, D3D12.
  Linux host uses X11; replaced here with SDL2. POSIX threading/files retained.
- Mabec-games/Stunt-Race-FX-DECOMP main: 81d848230613ea91db199148de404e466abd552a.
  Branches: native-port d82f1cd6876564e45d2129c99966668bbe88507c,
  reboot fd392edfacce7f5bfc10902ae5846ae2b84d038c.
  Main uses the earlier hybrid port with Super FX interpolation reruns.
  Its GL backend is desktop 3.3, not GLES, and its renderer interface predates
  the current engine. Prefer the current fully native source.
- Sternenfuchs local scripts: ARM64 Ubuntu 22.04 Docker, Cortex-A53 flags,
  LTO, PortMaster control.txt, SDL controller database and non-destructive rsync.
  PGO is intentionally not copied: profiles are game-specific.
