# Stuntraser

Native Stunt Race FX prototype for Anbernic RG40XX-H / KNULLI / PortMaster.
Uses the current native game by Jeffrey Wilbur / Strut B and NativeSHVC,
with this repository's SDL2 host and GLES 3.1 renderer.

Work in progress: hardware validation and performance work are ongoing.
A stable 60 FPS race has **not yet been demonstrated**.

## Build

On Apple Silicon or ARM64 Linux with Docker:

```
git clone --recurse-submodules https://github.com/mtoensing/stuntraser.git
cd stuntraser
scripts/build-arm64.sh
scripts/deploy-rg40xx.sh
```

The Docker image extends the locally available Sternenfuchs Ubuntu 22.04
build image. A standalone bootstrap will follow. Output: `dist/stuntraser.zip`.
Deploy uses the Sternenfuchs device address, override with `RG40XX_HOST`.

Supply your own Stunt Race FX (USA) (Rev 1) ROM in `ports/stuntraser`.
SHA-1: `781e376ff453a83c7bcf72339abe6b842efd9c86`.
The launcher extracts only the data regions using the upstream manifest.
ROMs, extracted assets, saves and private paths are excluded from Git/packages.

## Licenses

NativeSHVC is AGPL-3.0; Stunt Race FX decompilation is CC0.
This integration is distributed under AGPL-3.0. See LICENSE and packaged notices.
Stunt Race FX game data belongs to its respective copyright holders and is not included.
Complete corresponding source: this repository and its pinned Git submodules.
