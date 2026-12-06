# World Siren & Tornado Simulator 3D

An interactive 3D simulation sandbox where players can **activate 12 authentic real-world outdoor emergency sirens across 6 countries** (`USA`, `UK`, `Japan`, `Germany`, `France`, `Israel`) and **transform into an EF1–EF5 Tornado** to tear down the siren towers, landmarks, and surrounding scenery.

This repository contains **two complete playable implementations**:

1. **Zero-Dependency 3D WebGL Browser Game** — [`index.html`](./index.html)
2. **Roblox Studio 3D Experience** — [`roblox/WorldSirenTornado.rbxlx`](./roblox/WorldSirenTornado.rbxlx) (plus Luau sources under [`roblox/src/`](./roblox/src/))

---

## Quick Start

### 1. Play in Browser (WebGL 3D + Procedural Web Audio)

- Open [`index.html`](./index.html) directly in any modern browser, **or** enable **GitHub Pages** on `main` (`/`) to play directly online.
- Runs completely offline/standalone with zero external 3D library CDNs — custom WebGL GLSL shaders render all 12 3D siren towers, waving 3D country flags, volumetric sweeping acoustic beams, terrain, mountains, and an 18-layer 3D tornado funnel, paired with synthesized multi-harmonic Web Audio with outdoor echo reverb and motor spin-up/coast-down inertia.

### 2. Open in Roblox Studio

1. Open **Roblox Studio**.
2. Choose **File → Open from File...** and open [`roblox/WorldSirenTornado.rbxlx`](./roblox/WorldSirenTornado.rbxlx).
3. Press **Play (`F5`)** to spawn in the **Global Siren Dispatch Plaza**.
   - *(Optional Rojo 7+)*: Run `rojo serve` inside [`roblox/`](./roblox/) using [`roblox/default.project.json`](./roblox/default.project.json).
   - Detailed Luau structure & custom Roblox Audio Asset ID instructions are documented in [`roblox/README.md`](./roblox/README.md).

---

## 3D Controls

| Action | Browser (`index.html`) | Roblox Studio (`roblox/`) |
| :--- | :--- | :--- |
| **Move** | `W A S D` / Arrow Keys / Left-Click Terrain | `W A S D` / Arrow Keys |
| **Orbit 3D Camera** | Right-Drag (or `Shift + Drag` / `Q` & `R`) | Right-Drag |
| **Zoom Camera** | Mouse Scroll Wheel | Mouse Scroll Wheel |
| **Switch Camera Preset** | `C` or **Cam: Follow / Storm / Aerial [C]** | — |
| **Activate / Silence Siren** | Click 3D Tower, press `E`, or use **Dispatch Panel** | Press `E` at tower box or open Dispatch Console (`M`) |
| **Become / Exit Tornado** | `T` or **Become Tornado [T]** | `T` or **BECOME TORNADO** |
| **Vortex Surge (Boost)** | Hold `Space` or `Shift` (or **Hold Surge**) | Hold `Shift` or **VORTEX SURGE** |
| **Quick Jump / Teleport** | Click Mini-Radar or **Jump Here** | Click **GO** in Dispatch Console |
| **Rebuild All** | Click **Rebuild World** | Click **REBUILD WORLD** |

---

## 12 Real-World Siren Models & Flag Signals

| Country | Tower #1 | Tower #2 | Hardware & Acoustic Characteristics | Signal Modes |
| :--- | :--- | :--- | :--- | :--- |
| **United States (`USA`)** | **Federal Signal Thunderbolt 1000T** *(Federal Signal)* | **Federal Signal 2001-130** *(Federal Signal)* | `#1`: 4/5-port supercharged rotary chopper, 440/550 Hz, 4 RPM rotating 55° beam, ground blower cabinet & riser pipe<br>`#2`: 6-port unidirectional rotating siren, 790 Hz steady (470–790 Hz wail), 3 RPM 60° beam, twin battery boxes | `Alert`, `Wail`, `Hi-Lo` |
| **United Kingdom (`UK`)** | **Carter Brothers 4HP Double-Ended** *(Carter & Co.)* | **Gents of Leicester Tritone** *(Gent & Co.)* | `#1`: 10/12-port WWII cast-iron dual rotor, 400/480 Hz minor third (4.8s spin-up / 8.5s coast-down)<br>`#2`: 10/12/15-port municipal air raid siren, 380/456/570 Hz chord (4.4s spin-up / 7.8s coast-down) | `Air Raid Wail`, `All Clear`, `Flood Alert` |
| **Japan (`JPN`)** | **TOA TC-651M Bousai Musen** *(TOA Corp.)* | **TOA Vertical Horn Array** *(TOA Corp.)* | `#1`: 4× weatherproof aluminum reflex horns + angled solar panel + Yagi radio antenna, 587 Hz base<br>`#2`: Stacked directional tsunami line-array mast, 420–900 Hz | `J-Alert`, `Tsunami Wail`, `Chime Test` |
| **Germany (`DEU`)** | **Elektror / Hörmann E57** *(Elektror / Hörmann)* | **Hörmann HLS 273** *(Hörmann)* | `#1`: 9-port 5 kW motor siren with conical *Schutzdach* cap, 420 Hz @ 2,800 RPM (3.2s spin-up / 6.2s coast-down)<br>`#2`: Compressed-air 4-square-horn pneumatic siren, 120 dB(A), 420 Hz, ground air-tank bunker (0.35s/0.55s) | `Warnung`, `Feueralarm`, `Entwarnung` |
| **France (`FRA`)** | **KM Europ 8-Port (RNA)** *(KM Europ)* | **Hörmann ECN 2400 (SAIP)** *(Hörmann)* | `#1`: 8-port electromechanical civil defense siren, 380 Hz (1.5s wind-up / 6.8s coast-down)<br>`#2`: SAIP 4-tier rectangular electronic horn mast, 380–530 Hz | `Signal National`, `Monthly Test`, `All Clear` |
| **Israel (`ISR`)** | **Hörmann ECN 3000 (Pikud HaOref)** *(Hörmann)* | **ATI Systems HPSS32 (Tzeva Adom)** *(ATI Systems)* | `#1`: 12-horn electronic array with aviation strobe, *Azaka* 400–780 Hz<br>`#2`: 4 stacked circular omni projector discs with red collar, Red Alert electronic warble | `Red Alert`, `Pulse Alert`, `Test` |

---

## Repository Structure

```text
.
├── .gitignore
├── README.md
├── index.html                        # Standalone 3D WebGL + Web Audio browser game
└── roblox/
    ├── default.project.json          # Rojo 7 project manifest
    ├── README.md                     # Roblox Studio setup & asset guide
    ├── WorldSirenTornado.rbxlx       # Prebuilt Roblox Studio place file
    ├── scripts/
    │   ├── build_rbxlx.py            # Rebuilds WorldSirenTornado.rbxlx from src/
    │   └── verify_roblox.py          # Static validator for Luau syntax, models & XML
    └── src/
        ├── ReplicatedStorage/SirenConfig.luau
        ├── ServerScriptService/
        │   ├── WorldBuilder.server.luau
        │   ├── SirenManager.server.luau
        │   └── TornadoManager.server.luau
        └── StarterPlayer/StarterPlayerScripts/
            ├── SirenAudioClient.client.luau
            └── GameController.client.luau
```

---

## Build & Verification

To rebuild and validate the Roblox `.rbxlx` place file after modifying any Luau script:

```bash
python3 roblox/scripts/build_rbxlx.py
python3 roblox/scripts/verify_roblox.py
```
