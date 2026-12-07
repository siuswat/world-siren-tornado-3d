# World Siren & Tornado Sandbox (Roblox Studio)

A playable Roblox Studio experience where players can **activate 27 real-world emergency sirens across 6 countries and 13 regional spots** (USA, UK, Japan, Germany, France, Israel — 2–3 spots and 4–7 sirens per country) and **morph into an EF1–EF5 Tornado** to tear down the sirens and surrounding landmarks, featuring upgraded multi-part 3D siren heads, stepped concrete/DiamondPlate foundations, conduits, and beacon assemblies.

## Quick Start in Roblox Studio

1. Open **Roblox Studio**.
2. Choose **File → Open from File...** and select [`WorldSirenTornado.rbxlx`](./WorldSirenTornado.rbxlx).
3. Press **Play (`F5`)** to spawn in the **Global Siren Dispatch Plaza**.

*(Optional Rojo Workflow)*: If you use Rojo 7+, run `rojo serve` in this directory and connect via the Rojo Studio plugin using [`default.project.json`](./default.project.json).

---

## Controls

| Action | Key / Interaction |
| :--- | :--- |
| **Activate / Silence a single siren** | Walk up to a siren's control box and press `E`, or use the **`#1`–`#7`** tower toggles in the Dispatch Console |
| **Open Global Siren Dispatch Console** | Press `M`, click **COUNTRY SIRENS**, or press `E` at the center plaza desk |
| **Become / Exit Tornado** | Press `T` or click **BECOME TORNADO** |
| **Vortex Surge (speed + damage boost)** | Hold `Shift` or hold **VORTEX SURGE** while in Tornado form |
| **Teleport to a Country Spot** | Click **`GO 1`** (inner sector spot), **`GO 2`** (outer sector spot), or **`GO 3`** (USA Great Lakes & Metro NY Spot 3) inside the Dispatch Console |
| **Rebuild All Sirens & Landmarks** | Click **REBUILD WORLD** |

---

## Tornado EF1–EF5 Progression

Tearing down siren towers and surrounding scenery builds **Destruction Score**, upgrading the tornado across five EF tiers:

| Tier | Score Threshold |
| :--- | :--- |
| **EF1** | `0` |
| **EF2** | `300` |
| **EF3** | `800` |
| **EF4** | `1,500` |
| **EF5** | `2,400` |

---

## Real-World Siren Models (27 Units Across 6 Countries & 13 Spots)

| Country & Spots | Towers `#1` & `#2` (Spot 1) | Towers `#3`–`#7` (Spots 2–3) | Signal Modes |
| :--- | :--- | :--- | :--- |
| **United States (`USA`)**<br>*Spot 1:* Midwest Plains<br>*Spot 2:* Tornado Alley West<br>*Spot 3:* Great Lakes & Metro NY | `#1` **Federal Signal Thunderbolt 1000T** — 4/5-port supercharged rotary chopper, 440/550 Hz, 4 RPM directional horn + ground blower<br>`#2` **Federal Signal 2001-130** — 6-port unidirectional rotating siren, 790 Hz (470–790 Hz wail), 3 RPM 60° beam | *Spot 2:*<br>`#3` **Chrysler Air Raid Siren (V8)** — 180 hp Hemi V8 6-horn rotary siren, 400 Hz, 138 dB, 2 RPM rotating<br>`#4` **Whelen WPS-2908 Omni** — 8-cell omnidirectional electronic speaker stack, 640–1000 Hz<br>*Spot 3:*<br>`#5` **Federal Signal EOWS*612 (SiraTone)** — Rotating 6-horn (2×3 circular DR-42, 12-driver) SiraTone array on rectangular housing & Dynapac K-25 rotator, 1200W, 124 dB<br>`#6` **ACA Penetrator-50 (P-50)** — Heavy 50 HP directional dual-tone rotating trumpet siren (3 RPM), 460/690/920 Hz<br>`#7` **H.O.R. Siro-Drone** — Domed dual-shroud rooftop civil-defense motor siren, 420/600/840 Hz | `Alert`, `Wail`, `Hi-Lo` |
| **United Kingdom (`UK`)**<br>*Spot 1:* London Sector<br>*Spot 2:* Midlands Outpost | `#1` **Carter Brothers 4HP Double-Ended** — 10/12-port WWII civil defense twin-rotor, 400/480 Hz minor third<br>`#2` **Gents of Leicester Tritone** — 10/12/15-port municipal air raid siren, 380/456/570 Hz chord | `#3` **Secomak CS8 Civil Defense** — Horizontal dual-ended 8-port coded-shutter cast-iron civil defense siren, 560 Hz<br>`#4` **Klaxon GP12 Dual-Horn** — Horizontal dual-ended 10/12-port cast-iron industrial motor siren, 620 Hz | `Air Raid Wail`, `All Clear`, `Flood Alert` |
| **Japan (`JPN`)**<br>*Spot 1:* Tokyo Bay<br>*Spot 2:* Pacific Tsunami Coast | `#1` **TOA TC-651M Bousai Musen** — 4× weatherproof aluminum reflex horn cluster + solar panel + Yagi antenna<br>`#2` **TOA Vertical Horn Array** — Stacked directional tsunami line-array loudspeaker mast, 420–900 Hz | `#3` **Yamaha MS-10 Motor Siren** — Electromechanical fire-watchtower motor siren, 500 Hz<br>`#4` **UNI-PEX H-542 Coastal Array** — 8-horn dual-tier tsunami broadcast mast, 460–920 Hz | `J-Alert`, `Tsunami Wail`, `Chime Test` |
| **Germany (`DEU`)**<br>*Spot 1:* Bavaria Sector<br>*Spot 2:* Rhine Industrial | `#1` **Elektror / Hörmann E57** — 9-port 5 kW motor siren, 420 Hz @ 2,800 RPM with wide conical *Schutzdach* cap<br>`#2` **Hörmann HLS 273** — Compressed-air 4-square-horn high-power siren (120 dB(A)), 420 Hz + air-tank bunker | `#3` **Siemens Fm Si 40 Doppeldach** — Historic double-roof 9-port motor siren, 400 Hz<br>`#4` **Sonnenburg SES 2400 (MoWaS)** — 16-horn MoWaS electronic civil defense array, 420 Hz Warntag | `Warnung`, `Feueralarm`, `Entwarnung` |
| **France (`FRA`)**<br>*Spot 1:* Paris Basin<br>*Spot 2:* Rhône Valley | `#1` **KM Europ 8-Port (RNA)** — Electromechanical 8-port civil defense siren, 380 Hz with fast wind-up & long coast-down<br>`#2` **Hörmann ECN 2400 (SAIP)** — SAIP 4-tier brushed-aluminum rectangular electronic horn mast, 380–530 Hz | `#3` **KM Europ 10-Port (S10)** — 10-port high-output RNA stator, 435 Hz<br>`#4` **Kockum Sonics Tyfon (EDF Dam)** — Twin compressed-air hydroelectric dam warning horn, 370/466 Hz | `Signal National`, `Monthly Test`, `All Clear` |
| **Israel (`ISR`)**<br>*Spot 1:* Coastal Plain<br>*Spot 2:* Negev Outpost | `#1` **Hörmann ECN 3000 (Pikud HaOref)** — Electronic 12-horn rectangular array with aviation strobe (*Azaka* 400–780 Hz)<br>`#2` **ATI Systems HPSS32 (Tzeva Adom)** — 8× 400W dual-tier rectangular omni speaker horn station (3200W), Red Alert warble | `#3` **Federal Signal Modulator 6024** — 6-tier omnidirectional electronic speaker stack (*Azaka*)<br>`#4` **Historic Haga S4A Rotor** — Classic civil-defense motor rotor siren, 420 Hz *Azaka* | `Red Alert`, `Pulse Alert`, `Test` |

---

## 32 Iconic Country Landmarks & Flora

Every spot features destructible multi-part **national landmarks** (40 pts each, flying apart as orbiting tornado debris) and regional trees (oak, sakura, pine, cypress, palm):

- **USA**: Gateway Arch, Willis Tower, U.S. Capitol Dome *(Spot 1)*; Space Needle, Golden Gate Tower *(Spot 2)*; Empire State Building, Statue of Liberty *(Spot 3)*
- **UK**: Elizabeth Tower (Big Ben), Tower Bridge, The Gherkin *(Spot 1)*; Stonehenge, Windsor Castle *(Spot 2)*
- **Japan**: Tokyo Tower, Itsukushima Torii Gate, Five-Story Pagoda *(Spot 1)*; Himeji Castle, Tokyo Skytree *(Spot 2)*
- **France**: Eiffel Tower, Arc de Triomphe, Louvre Glass Pyramid *(Spot 1)*; Notre-Dame Cathedral, Pont du Gard Aqueduct *(Spot 2)*
- **Germany**: Brandenburg Gate, Neuschwanstein Castle, Berliner Fernsehturm *(Spot 1)*; Cologne Cathedral, Reichstag Dome *(Spot 2)*
- **Israel**: Dome of the Rock, Azrieli Center Towers, Tower of David Citadel *(Spot 1)*; Masada Desert Fortress, Shrine of the Book *(Spot 2)*

---

## Customizing Siren Sound Asset IDs

Each of the 27 towers in [`src/ReplicatedStorage/SirenConfig.luau`](./src/ReplicatedStorage/SirenConfig.luau) includes motor spin-up/coast-down inertia and per-model pitch modulation. To assign your own free siren audio from the Roblox Creator Store:

1. In Roblox Studio, open **Toolbox → Audio** and copy the Asset ID of any siren sound you want to use.
2. Open `ReplicatedStorage → SirenConfig` in Explorer.
3. Replace the `soundId = "rbxassetid://..."` field on any tower (or run `python3 scripts/build_rbxlx.py` inside `roblox/` after editing `src/ReplicatedStorage/SirenConfig.luau`).
