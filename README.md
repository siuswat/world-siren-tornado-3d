# World Siren & Tornado Simulator 3D

An interactive 3D simulation sandbox where players can **activate 27 authentic real-world outdoor emergency sirens across 6 countries and 13 regional spots** (`USA`, `UK`, `Japan`, `Germany`, `France`, `Israel` — 2–3 spots and 4–7 sirens per country) and **transform into an EF1–EF5 Tornado** to tear down the siren towers, landmarks, and surrounding scenery.

This repository contains **two complete playable implementations**:

1. **Zero-Dependency 3D WebGL Browser Game** — [`index.html`](./index.html)
2. **Roblox Studio 3D Experience** — [`roblox/WorldSirenTornado.rbxlx`](./roblox/WorldSirenTornado.rbxlx) (plus Luau sources under [`roblox/src/`](./roblox/src/))

---

## Quick Start

### 1. Play in Browser (WebGL 3D + Procedural Web Audio)

- Open [`index.html`](./index.html) directly in any modern browser, **or** enable **GitHub Pages** on `main` (`/`) to play directly online.
- Runs completely offline/standalone with zero external 3D library CDNs — custom WebGL GLSL shaders with metallic/roughness surface shading and Fresnel rim lighting render all 27 detailed multi-part 3D siren towers across 13 regional pads, waving 3D country flags, volumetric sweeping acoustic beams, terrain, mountains, and an 18-layer 3D tornado funnel, paired with synthesized multi-harmonic Web Audio with outdoor echo reverb and motor spin-up/coast-down inertia.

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
| **Activate / Silence Siren** | Click 3D Tower, press `E`, or use **`#1`–`#7`** tower toggles & country switches in **Dispatch Panel** | Press `E` at tower box or open Dispatch Console (`M`) and use **`#1`–`#7`** / country toggles |
| **Become / Exit Tornado** | `T` or **Become Tornado [T]** | `T` or **BECOME TORNADO** |
| **Vortex Surge (Boost)** | Hold `Space` or `Shift` (or **Hold Surge**) | Hold `Shift` or **VORTEX SURGE** |
| **Quick Jump / Teleport** | Click Mini-Radar or any regional **Jump** button (`Spot 1` / `Spot 2` / `Spot 3`) | Click **`GO 1`**, **`GO 2`**, or **`GO 3`** next to a country in Dispatch Console |
| **Rebuild All** | Click **Rebuild World** | Click **REBUILD WORLD** |

---

## Tornado EF1–EF5 Progression

Destroying siren towers and surrounding country props increases your **Destruction Score**, upgrading the tornado through five Enhanced Fujita tiers (`EF1` → `EF5`) with expanded core radius, speed, and damage:

| Tier | Score Threshold |
| :--- | :--- |
| **EF1** | `0` |
| **EF2** | `300` |
| **EF3** | `800` |
| **EF4** | `1,500` |
| **EF5** | `2,400` |

---

## 27 Real-World Siren Models & 13 Regional Spots

Five countries feature **2 distinct regional spots** (`#1` & `#2` on Spot 1, `#3` & `#4` on Spot 2), while the **United States** expands to **3 regional spots** (`#5`–`#7` on Spot 3), connected to the central Dispatch Plaza:

| Country & Regional Spots | Towers `#1` & `#2` (Spot 1) | Towers `#3`–`#7` (Spots 2–3) | Hardware & Acoustic Characteristics | Signal Modes |
| :--- | :--- | :--- | :--- | :--- |
| **United States (`USA`)**<br>*Spot 1:* Midwest Plains<br>*Spot 2:* Tornado Alley West<br>*Spot 3:* Great Lakes & Metro NY | `#1` **Federal Signal Thunderbolt 1000T** *(Federal Signal)*<br>`#2` **Federal Signal 2001-130** *(Federal Signal)* | *Spot 2:*<br>`#3` **Chrysler Air Raid Siren (V8)** *(Chrysler)*<br>`#4` **Whelen WPS-2908 Omni** *(Whelen)*<br>*Spot 3:*<br>`#5` **Federal Signal EOWS*612 (SiraTone)** *(Federal Signal)*<br>`#6` **ACA Penetrator-50 (P-50)** *(ACA)*<br>`#7` **H.O.R. Siro-Drone** *(H.O.R. Co.)* | `#1`: 4/5-port supercharged rotary chopper, 440/550 Hz, 4 RPM rotating beam + blower cabinet<br>`#2`: 6-port unidirectional rotating siren, 790 Hz steady (470–790 Hz wail), 3 RPM 60° beam, twin battery boxes<br>`#3`: 180 hp Hemi V8 6-horn rotary siren, 400 Hz, 138 dB, 2 RPM rotating<br>`#4`: 8-cell omnidirectional electronic speaker stack, 640–1000 Hz<br>`#5`: Rotating 6-horn (2×3 circular DR-42, 12-driver) SiraTone array on rectangular housing & Dynapac K-25 rotator, 1200W, 124 dB<br>`#6`: Heavy 50 HP directional dual-tone rotating trumpet siren (3 RPM), 460/690/920 Hz<br>`#7`: Domed dual-shroud rooftop civil-defense motor siren, 420/600/840 Hz | `Alert`, `Wail`, `Hi-Lo` |
| **United Kingdom (`UK`)**<br>*Spot 1:* London Sector<br>*Spot 2:* Midlands Outpost | `#1` **Carter Brothers 4HP Double-Ended** *(Carter & Co.)*<br>`#2` **Gents of Leicester Tritone** *(Gent & Co.)* | `#3` **Secomak CS8 Civil Defense** *(Secomak)*<br>`#4` **Klaxon GP12 Dual-Horn** *(Klaxon)* | `#1`: 10/12-port WWII cast-iron dual rotor, 400/480 Hz minor third<br>`#2`: 10/12/15-port municipal air raid siren, 380/456/570 Hz chord<br>`#3`: Horizontal dual-ended 8-port coded-shutter cast-iron civil defense siren, 560 Hz<br>`#4`: Horizontal dual-ended 10/12-port cast-iron industrial motor siren, 620 Hz | `Air Raid Wail`, `All Clear`, `Flood Alert` |
| **Japan (`JPN`)**<br>*Spot 1:* Tokyo Bay<br>*Spot 2:* Pacific Tsunami Coast | `#1` **TOA TC-651M Bousai Musen** *(TOA Corp.)*<br>`#2` **TOA Vertical Horn Array** *(TOA Corp.)* | `#3` **Yamaha MS-10 Motor Siren** *(Yamaha)*<br>`#4` **UNI-PEX H-542 Coastal Array** *(UNI-PEX)* | `#1`: 4× weatherproof aluminum reflex horns + angled solar panel + Yagi radio antenna<br>`#2`: Stacked directional tsunami line-array loudspeaker mast, 420–900 Hz<br>`#3`: Electromechanical fire-watchtower motor siren, 500 Hz<br>`#4`: 8-horn dual-tier tsunami broadcast mast, 460–920 Hz | `J-Alert`, `Tsunami Wail`, `Chime Test` |
| **Germany (`DEU`)**<br>*Spot 1:* Bavaria Sector<br>*Spot 2:* Rhine Industrial | `#1` **Elektror / Hörmann E57** *(Elektror / Hörmann)*<br>`#2` **Hörmann HLS 273** *(Hörmann)* | `#3` **Siemens Fm Si 40 Doppeldach** *(Siemens)*<br>`#4` **Sonnenburg SES 2400 (MoWaS)** *(Sonnenburg)* | `#1`: 9-port 5 kW motor siren with conical *Schutzdach* cap, 420 Hz @ 2,800 RPM<br>`#2`: Compressed-air 4-square-horn pneumatic siren, 120 dB(A), 420 Hz, ground air-tank bunker<br>`#3`: Historic double-roof 9-port motor siren, 400 Hz<br>`#4`: 16-horn MoWaS electronic civil defense array, 420 Hz Warntag | `Warnung`, `Feueralarm`, `Entwarnung` |
| **France (`FRA`)**<br>*Spot 1:* Paris Basin<br>*Spot 2:* Rhône Valley | `#1` **KM Europ 8-Port (RNA)** *(KM Europ)*<br>`#2` **Hörmann ECN 2400 (SAIP)** *(Hörmann)* | `#3` **KM Europ 10-Port (S10)** *(KM Europ)*<br>`#4` **Kockum Sonics Tyfon (EDF Dam)** *(Kockum Sonics)* | `#1`: 8-port electromechanical civil defense siren, 380 Hz (fast wind-up / long coast-down)<br>`#2`: SAIP 4-tier brushed-aluminum rectangular electronic horn mast, 380–530 Hz<br>`#3`: 10-port high-output RNA stator, 435 Hz<br>`#4`: Twin compressed-air hydroelectric dam warning horn, 370/466 Hz | `Signal National`, `Monthly Test`, `All Clear` |
| **Israel (`ISR`)**<br>*Spot 1:* Coastal Plain<br>*Spot 2:* Negev Outpost | `#1` **Hörmann ECN 3000 (Pikud HaOref)** *(Hörmann)*<br>`#2` **ATI Systems HPSS32 (Tzeva Adom)** *(ATI Systems)* | `#3` **Federal Signal Modulator 6024** *(Federal Signal)*<br>`#4` **Historic Haga S4A Rotor** *(Haga)* | `#1`: 12-horn electronic array with aviation strobe, *Azaka* 400–780 Hz<br>`#2`: 8× 400W dual-tier rectangular omni speaker horn station (3200W), Red Alert warble<br>`#3`: 6-tier omnidirectional electronic speaker stack (*Azaka*)<br>`#4`: Classic civil-defense motor rotor siren, 420 Hz *Azaka* | `Red Alert`, `Pulse Alert`, `Test` |

---

## 32 Iconic Country Landmarks & Country Flora

All generic buildings are replaced with **32 destructible national landmarks** (40 pts each in Browser & Roblox) paired with country-authentic flora (oak, sakura blossom, pine, Mediterranean cypress, and desert palm):

| Country | Spot 1 | Spot 2 | Spot 3 |
| :--- | :--- | :--- | :--- |
| **USA (`USA`)** | Gateway Arch, Willis Tower, U.S. Capitol Dome | Space Needle, Golden Gate Tower | Empire State Building, Statue of Liberty |
| **United Kingdom (`UK`)** | Elizabeth Tower (Big Ben), Tower Bridge, The Gherkin | Stonehenge, Windsor Castle | — |
| **Japan (`JPN`)** | Tokyo Tower, Itsukushima Torii Gate, Five-Story Pagoda | Himeji Castle, Tokyo Skytree | — |
| **France (`FRA`)** | Eiffel Tower, Arc de Triomphe, Louvre Glass Pyramid | Notre-Dame Cathedral, Pont du Gard Aqueduct | — |
| **Germany (`DEU`)** | Brandenburg Gate, Neuschwanstein Castle, Berliner Fernsehturm | Cologne Cathedral, Reichstag Dome | — |
| **Israel (`ISR`)** | Dome of the Rock, Azrieli Center Towers, Tower of David Citadel | Masada Desert Fortress, Shrine of the Book | — |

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
