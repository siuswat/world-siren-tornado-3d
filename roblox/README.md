# World Siren & Tornado Sandbox (Roblox Studio)

A playable Roblox Studio experience where players can **activate 12 real-world emergency sirens across 6 countries** (USA, UK, Japan, Germany, France, Israel) and **morph into an EF1–EF5 Tornado** to tear down the sirens and surrounding landmarks.

## Quick Start in Roblox Studio

1. Open **Roblox Studio**.
2. Choose **File → Open from File...** and select [`WorldSirenTornado.rbxlx`](./WorldSirenTornado.rbxlx).
3. Press **Play (`F5`)** to spawn in the **Global Siren Dispatch Plaza**.

*(Optional Rojo Workflow)*: If you use Rojo 7+, run `rojo serve` in this directory and connect via the Rojo Studio plugin using [`default.project.json`](./default.project.json).

---

## Controls

| Action | Key / Interaction |
| :--- | :--- |
| **Activate / Silence a single siren** | Walk up to a siren's control box and press `E` |
| **Open Global Siren Dispatch Console** | Press `M`, click **COUNTRY SIRENS**, or press `E` at the center plaza desk |
| **Become / Exit Tornado** | Press `T` or click **BECOME TORNADO** |
| **Vortex Surge (speed + damage boost)** | Hold `Shift` or hold **VORTEX SURGE** while in Tornado form |
| **Teleport to a Country Zone** | Click **GO** next to any country inside the Dispatch Console |
| **Rebuild All Sirens & Landmarks** | Click **REBUILD WORLD** |

---

## Real-World Siren Models (12 Units Across 6 Countries)

| Country | Tower #1 | Tower #2 | Signal Modes |
| :--- | :--- | :--- | :--- |
| **United States (`USA`)** | **Federal Signal Thunderbolt 1000T** — 4/5-port supercharged rotary chopper, 440/550 Hz, 4 RPM directional horn + ground blower | **Federal Signal 2001-130** — 6-port unidirectional rotating siren, 790 Hz (470–790 Hz wail), 3 RPM 60° beam | `Alert`, `Wail`, `Hi-Lo` |
| **United Kingdom (`UK`)** | **Carter Brothers 4HP Double-Ended** — 10/12-port WWII civil defense twin-rotor, 400/480 Hz minor third | **Gents of Leicester Tritone** — 10/12/15-port municipal air raid siren, 380/456/570 Hz chord | `Air Raid Wail`, `All Clear`, `Flood Alert` |
| **Japan (`JPN`)** | **TOA TC-651M Bousai Musen** — 4× weatherproof aluminum reflex horn cluster + solar panel + Yagi antenna | **TOA Vertical Horn Array** — Stacked directional tsunami line-array loudspeaker mast | `J-Alert`, `Tsunami Wail`, `Chime Test` |
| **Germany (`DEU`)** | **Elektror / Hörmann E57** — 9-port 5 kW motor siren, 420 Hz @ 2,800 RPM with wide conical *Schutzdach* cap | **Hörmann HLS 273** — Compressed-air high-power siren (120 dB(A)), 420 Hz, 4 square radial horns | `Warnung`, `Feueralarm`, `Entwarnung` |
| **France (`FRA`)** | **KM Europ 8-Port (RNA)** — Electromechanical 8-port civil defense siren, 380 Hz with fast wind-up & long coast-down | **Hörmann ECN 2400 (SAIP)** — 4-tier rectangular electronic horn mast for *Signal National d'Alerte* | `Signal National`, `Monthly Test`, `All Clear` |
| **Israel (`ISR`)** | **Hörmann ECN 3000 (Pikud HaOref)** — Electronic 12-horn rectangular array with aviation strobe (*Azaka* 400–780 Hz) | **ATI Systems HPSS32 (Tzeva Adom)** — 4 stacked circular omnidirectional projector discs with red accent collar | `Red Alert`, `Pulse Alert`, `Test` |

---

## Customizing Siren Sound Asset IDs

Each of the 12 towers in [`src/ReplicatedStorage/SirenConfig.luau`](./src/ReplicatedStorage/SirenConfig.luau) includes motor spin-up/coast-down inertia and per-model pitch modulation. To assign your own free siren audio from the Roblox Creator Store:

1. In Roblox Studio, open **Toolbox → Audio** and copy the Asset ID of any siren sound you want to use.
2. Open `ReplicatedStorage → SirenConfig` in Explorer.
3. Replace the `soundId = "rbxassetid://..."` field on any tower (or run `python3 scripts/build_rbxlx.py` after editing `src/ReplicatedStorage/SirenConfig.luau`).
