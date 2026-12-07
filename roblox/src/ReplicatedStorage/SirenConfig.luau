--!strict
-- Shared configuration for World Siren & Tornado Sandbox
-- Lists all 27 real-world outdoor warning siren models across 6 countries and 13 regional spots.
-- To assign custom Roblox Creator Store audio IDs per tower, replace any `soundId` below.

local SirenConfig = {}

SirenConfig.COUNTRY_ORDER = { "USA", "UK", "JPN", "DEU", "FRA", "ISR" }

SirenConfig.SIREN_MAX_HEALTH = 100
SirenConfig.SIREN_POINTS = 150
SirenConfig.PROP_POINTS = 25

SirenConfig.REMOTES = {
	SirenCommand = "SirenCommand",
	SirenStateSync = "SirenStateSync",
	ToggleTornado = "ToggleTornado",
	TornadoSurge = "TornadoSurge",
	TornadoStateSync = "TornadoStateSync",
	WorldRebuild = "WorldRebuild",
	AlertBroadcast = "AlertBroadcast",
	TeleportCountry = "TeleportCountry",
}

-- Two-ring polar layout around Global Dispatch Plaza at (0, 0, 0) inside [-338, 338]
local INNER_RADIUS = 150
local OUTER_RADIUS = 258
local USA_OUTPOST_RADIUS = 276
local function polarPos(angleDeg: number, radius: number): Vector3
	local rad = math.rad(angleDeg)
	return Vector3.new(math.round(math.cos(rad) * radius), 0, math.round(math.sin(rad) * radius))
end

SirenConfig.COUNTRIES = {
	USA = {
		id = "USA",
		name = "United States",
		code = "USA",
		sirenModel = "Thunderbolt · 2001 · V8 · Whelen · EOWS 612 · P-50 · Siro-Drone",
		zoneCenter = polarPos(-90, INNER_RADIUS),
		spots = {
			{ name = "Midwest Plains", center = polarPos(-90, INNER_RADIUS), padRadius = 54 },
			{ name = "Tornado Alley West", center = polarPos(-120, OUTER_RADIUS), padRadius = 50 },
			{ name = "Great Lakes & Metro NY", center = polarPos(-90, USA_OUTPOST_RADIUS), padRadius = 48 },
		},
		groundColor = Color3.fromRGB(115, 138, 84),
		accentColor = Color3.fromRGB(238, 186, 48),
		flagColors = {
			Color3.fromRGB(178, 34, 52),
			Color3.fromRGB(255, 255, 255),
			Color3.fromRGB(60, 59, 110),
		},
		modes = { "Alert", "Wail", "Hi-Lo" },
		defaultMode = "Alert",
		soundId = "rbxassetid://9114221580",
		modulation = {
			pattern = "steady_rotary",
			basePitch = 1.0,
			minPitch = 0.74,
			maxPitch = 1.22,
			cycleSec = 4.4,
			rotarySpeed = 2.5,
		},
		towers = {
			{
				modelName = "Federal Signal Thunderbolt 1000T",
				shortName = "Thunderbolt 1000T",
				manufacturer = "Federal Signal",
				specs = "4/5-port supercharged · 440/550 Hz · 4 RPM",
				visualType = "thunderbolt_1000t",
				spotIndex = 1,
				offset = Vector3.new(-26, 0, -16),
				rotates = true,
				rotarySpeed = 2.6,
				spinUpSec = 1.9,
				coastDownSec = 5.5,
				pattern = "steady_rotary",
				basePitch = 0.96,
				minPitch = 0.72,
				maxPitch = 1.18,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Federal Signal 2001-130",
				shortName = "FS 2001-130",
				manufacturer = "Federal Signal",
				specs = "6-port rotary · 790 Hz (470–790 wail) · 3 RPM",
				visualType = "fedsig_2001_130",
				spotIndex = 1,
				offset = Vector3.new(26, 0, 16),
				rotates = true,
				rotarySpeed = 2.0,
				spinUpSec = 3.4,
				coastDownSec = 7.0,
				pattern = "steady_rotary",
				basePitch = 1.26,
				minPitch = 0.86,
				maxPitch = 1.38,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Chrysler Air Raid Siren (V8)",
				shortName = "Chrysler V8",
				manufacturer = "Chrysler / Bell Labs",
				specs = "180 hp Hemi V8 6-horn · 400 Hz · 138 dB · 2 RPM",
				visualType = "chrysler_air_raid",
				spotIndex = 2,
				offset = Vector3.new(-23, 0, -14),
				rotates = true,
				rotarySpeed = 1.4,
				spinUpSec = 4.5,
				coastDownSec = 9.0,
				pattern = "steady_rotary",
				basePitch = 0.86,
				minPitch = 0.62,
				maxPitch = 1.08,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Whelen WPS-2908 Omni",
				shortName = "Whelen WPS-2908",
				manufacturer = "Whelen Engineering",
				specs = "8-cell omni speaker stack · 640–1000 Hz electronic",
				visualType = "whelen_wps2908",
				spotIndex = 2,
				offset = Vector3.new(23, 0, 14),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 0.08,
				coastDownSec = 0.14,
				pattern = "steady_rotary",
				basePitch = 1.18,
				minPitch = 0.84,
				maxPitch = 1.44,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Federal Signal EOWS*612 (SiraTone)",
				shortName = "EOWS 612",
				manufacturer = "Federal Signal",
				specs = "6x DR-42 circular horns (2x3 array, 12 drivers) · 1200W · 2 RPM",
				visualType = "eows_612",
				spotIndex = 3,
				offset = Vector3.new(-24, 0, -10),
				rotates = true,
				rotarySpeed = 1.6,
				spinUpSec = 0.08,
				coastDownSec = 0.14,
				pattern = "steady_rotary",
				basePitch = 1.12,
				minPitch = 0.80,
				maxPitch = 1.42,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "ACA Penetrator-50 (P-50)",
				shortName = "ACA P-50",
				manufacturer = "Alerting Communicators of America",
				specs = "50 HP 8/12-port dual-tone mega-horn · 460/690 Hz · 135 dB · 3 RPM",
				visualType = "aca_p50",
				spotIndex = 3,
				offset = Vector3.new(24, 0, -10),
				rotates = true,
				rotarySpeed = 2.1,
				spinUpSec = 3.6,
				coastDownSec = 9.0,
				pattern = "steady_rotary",
				basePitch = 0.94,
				minPitch = 0.66,
				maxPitch = 1.24,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "H.O.R. Siro-Drone",
				shortName = "Siro-Drone",
				manufacturer = "Harry O. Ricci Siren & Signal",
				specs = "7.5 HP 7/10-port dual-louver vertical omni · 420/600 Hz (NYC CD)",
				visualType = "hor_siro_drone",
				spotIndex = 3,
				offset = Vector3.new(0, 0, 22),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 3.5,
				coastDownSec = 7.2,
				pattern = "steady_rotary",
				basePitch = 0.90,
				minPitch = 0.64,
				maxPitch = 1.18,
				soundId = "rbxassetid://9114221580",
			},
		},
	},
	UK = {
		id = "UK",
		name = "United Kingdom",
		code = "UK",
		sirenModel = "Carter 4HP · Gents · Secomak CS8 · Klaxon",
		zoneCenter = polarPos(-30, INNER_RADIUS),
		spots = {
			{ name = "London Sector", center = polarPos(-30, INNER_RADIUS), padRadius = 54 },
			{ name = "Midlands Outpost", center = polarPos(-60, OUTER_RADIUS), padRadius = 50 },
		},
		groundColor = Color3.fromRGB(82, 122, 86),
		accentColor = Color3.fromRGB(224, 152, 42),
		flagColors = {
			Color3.fromRGB(1, 33, 105),
			Color3.fromRGB(255, 255, 255),
			Color3.fromRGB(200, 16, 46),
		},
		modes = { "Air Raid Wail", "All Clear", "Flood Alert" },
		defaultMode = "Air Raid Wail",
		soundId = "rbxassetid://9114221580",
		modulation = {
			pattern = "air_raid_wail",
			basePitch = 0.88,
			minPitch = 0.54,
			maxPitch = 1.16,
			cycleSec = 7.0,
			rotarySpeed = 0,
		},
		towers = {
			{
				modelName = "Carter Brothers 4HP Double-Ended",
				shortName = "Carter 4HP",
				manufacturer = "Carter & Co.",
				specs = "10/12-port WWII dual rotor · 400/480 Hz",
				visualType = "carter_4hp",
				spotIndex = 1,
				offset = Vector3.new(-26, 0, 16),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 4.8,
				coastDownSec = 8.5,
				pattern = "air_raid_wail",
				basePitch = 0.88,
				minPitch = 0.54,
				maxPitch = 1.14,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Gents of Leicester Tritone",
				shortName = "Gents Tritone",
				manufacturer = "Gent & Co.",
				specs = "10/12/15-port municipal · 380/456/570 Hz",
				visualType = "gents_tritone",
				spotIndex = 1,
				offset = Vector3.new(26, 0, -16),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 4.4,
				coastDownSec = 7.8,
				pattern = "air_raid_wail",
				basePitch = 0.94,
				minPitch = 0.58,
				maxPitch = 1.22,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Secomak CS8 Civil Defense",
				shortName = "Secomak CS8",
				manufacturer = "Secomak",
				specs = "Horizontal dual-ended coded-shutter 8-port · 560 Hz Cold War / flood",
				visualType = "secomak_cs8",
				spotIndex = 2,
				offset = Vector3.new(-23, 0, 14),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 2.8,
				coastDownSec = 6.2,
				pattern = "air_raid_wail",
				basePitch = 1.06,
				minPitch = 0.66,
				maxPitch = 1.32,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Klaxon GP12 Dual-Horn",
				shortName = "Klaxon GP12",
				manufacturer = "Klaxon Ltd.",
				specs = "Horizontal dual-ended 10/12-port cast-iron stator · 620 Hz",
				visualType = "klaxon_gp12",
				spotIndex = 2,
				offset = Vector3.new(23, 0, -14),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 2.4,
				coastDownSec = 5.4,
				pattern = "air_raid_wail",
				basePitch = 1.14,
				minPitch = 0.72,
				maxPitch = 1.38,
				soundId = "rbxassetid://9114221580",
			},
		},
	},
	JPN = {
		id = "JPN",
		name = "Japan",
		code = "JPN",
		sirenModel = "TOA TC-651M · Line Array · Yamaha · UNI-PEX",
		zoneCenter = polarPos(30, INNER_RADIUS),
		spots = {
			{ name = "Tokyo Bay", center = polarPos(30, INNER_RADIUS), padRadius = 54 },
			{ name = "Pacific Tsunami Coast", center = polarPos(0, OUTER_RADIUS), padRadius = 50 },
		},
		groundColor = Color3.fromRGB(104, 134, 102),
		accentColor = Color3.fromRGB(224, 62, 82),
		flagColors = {
			Color3.fromRGB(255, 255, 255),
			Color3.fromRGB(188, 0, 45),
			Color3.fromRGB(255, 255, 255),
		},
		modes = { "J-Alert", "Tsunami Wail", "Chime Test" },
		defaultMode = "J-Alert",
		soundId = "rbxassetid://9114221580",
		modulation = {
			pattern = "j_alert",
			basePitch = 1.24,
			minPitch = 0.96,
			maxPitch = 1.48,
			cycleSec = 3.2,
			rotarySpeed = 0,
		},
		towers = {
			{
				modelName = "TOA TC-651M Bousai Musen",
				shortName = "TOA TC-651M",
				manufacturer = "TOA Corp.",
				specs = "4x aluminum reflex horn · J-Alert / Chime",
				visualType = "toa_tc651m",
				spotIndex = 1,
				offset = Vector3.new(-26, 0, -16),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 0.08,
				coastDownSec = 0.14,
				pattern = "j_alert",
				basePitch = 1.24,
				minPitch = 0.96,
				maxPitch = 1.48,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "TOA Vertical Horn Array",
				shortName = "TOA Line Array",
				manufacturer = "TOA Corp.",
				specs = "Tsunami line-array mast · 420–900 Hz",
				visualType = "toa_line_array",
				spotIndex = 1,
				offset = Vector3.new(26, 0, 16),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 0.08,
				coastDownSec = 0.14,
				pattern = "j_alert",
				basePitch = 1.12,
				minPitch = 0.88,
				maxPitch = 1.42,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Yamaha MS-10 Motor Siren",
				shortName = "Yamaha MS-10",
				manufacturer = "Yamaha / Osaka Siren",
				specs = "Electromechanical fire-watchtower siren · 500 Hz",
				visualType = "yamaha_ms10",
				spotIndex = 2,
				offset = Vector3.new(-23, 0, -14),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 3.6,
				coastDownSec = 7.5,
				pattern = "air_raid_wail",
				basePitch = 0.96,
				minPitch = 0.62,
				maxPitch = 1.24,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "UNI-PEX H-542 Coastal Array",
				shortName = "UNI-PEX H-542",
				manufacturer = "UNI-PEX Corp.",
				specs = "8-horn dual-tier tsunami broadcast mast · 460–920 Hz",
				visualType = "unipex_coastal",
				spotIndex = 2,
				offset = Vector3.new(23, 0, 14),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 0.08,
				coastDownSec = 0.14,
				pattern = "j_alert",
				basePitch = 1.28,
				minPitch = 0.94,
				maxPitch = 1.52,
				soundId = "rbxassetid://9114221580",
			},
		},
	},
	DEU = {
		id = "DEU",
		name = "Germany",
		code = "DEU",
		sirenModel = "E57 · HLS 273 · Siemens Fm Si 40 · SES 2400",
		zoneCenter = polarPos(90, INNER_RADIUS),
		spots = {
			{ name = "Bavaria Sector", center = polarPos(90, INNER_RADIUS), padRadius = 54 },
			{ name = "Rhine Industrial", center = polarPos(60, OUTER_RADIUS), padRadius = 50 },
		},
		groundColor = Color3.fromRGB(92, 118, 84),
		accentColor = Color3.fromRGB(232, 174, 42),
		flagColors = {
			Color3.fromRGB(0, 0, 0),
			Color3.fromRGB(221, 0, 0),
			Color3.fromRGB(255, 206, 0),
		},
		modes = { "Warnung", "Feueralarm", "Entwarnung" },
		defaultMode = "Warnung",
		soundId = "rbxassetid://9114221580",
		modulation = {
			pattern = "e57_wave",
			basePitch = 0.78,
			minPitch = 0.48,
			maxPitch = 1.02,
			cycleSec = 7.6,
			rotarySpeed = 0,
		},
		towers = {
			{
				modelName = "Elektror / Hörmann E57",
				shortName = "Elektror E57",
				manufacturer = "Elektror / Hörmann",
				specs = "9-port 5 kW motor · 420 Hz @ 2,800 RPM",
				visualType = "elektror_e57",
				spotIndex = 1,
				offset = Vector3.new(-26, 0, 16),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 3.2,
				coastDownSec = 6.2,
				pattern = "e57_wave",
				basePitch = 0.78,
				minPitch = 0.48,
				maxPitch = 1.02,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Hörmann HLS 273",
				shortName = "Hörmann HLS 273",
				manufacturer = "Hörmann",
				specs = "4-horn compressed air · 420 Hz · 120 dB(A)",
				visualType = "hormann_hls273",
				spotIndex = 1,
				offset = Vector3.new(26, 0, -16),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 0.35,
				coastDownSec = 0.55,
				pattern = "e57_wave",
				basePitch = 0.84,
				minPitch = 0.52,
				maxPitch = 1.08,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Siemens Fm Si 40 Doppeldach",
				shortName = "Siemens Fm Si 40",
				manufacturer = "Siemens-Schuckert",
				specs = "Historic double-roof 9-port motor · 400 Hz",
				visualType = "siemens_fmsi40",
				spotIndex = 2,
				offset = Vector3.new(-23, 0, 14),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 3.8,
				coastDownSec = 7.4,
				pattern = "e57_wave",
				basePitch = 0.74,
				minPitch = 0.44,
				maxPitch = 0.96,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Sonnenburg SES 2400 (MoWaS)",
				shortName = "Sonnenburg SES",
				manufacturer = "Sonnenburg",
				specs = "16-horn MoWaS electronic array · 420 Hz Warntag",
				visualType = "sonnenburg_ses2400",
				spotIndex = 2,
				offset = Vector3.new(23, 0, -14),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 0.08,
				coastDownSec = 0.14,
				pattern = "e57_wave",
				basePitch = 0.90,
				minPitch = 0.56,
				maxPitch = 1.14,
				soundId = "rbxassetid://9114221580",
			},
		},
	},
	FRA = {
		id = "FRA",
		name = "France",
		code = "FRA",
		sirenModel = "KM Europ 8 · ECN 2400 · KM S10 · Tyfon",
		zoneCenter = polarPos(150, INNER_RADIUS),
		spots = {
			{ name = "Paris Basin", center = polarPos(150, INNER_RADIUS), padRadius = 54 },
			{ name = "Rhône Valley", center = polarPos(120, OUTER_RADIUS), padRadius = 50 },
		},
		groundColor = Color3.fromRGB(108, 132, 98),
		accentColor = Color3.fromRGB(56, 124, 214),
		flagColors = {
			Color3.fromRGB(0, 35, 149),
			Color3.fromRGB(255, 255, 255),
			Color3.fromRGB(237, 41, 57),
		},
		modes = { "Signal National", "Monthly Test", "All Clear" },
		defaultMode = "Signal National",
		soundId = "rbxassetid://9114221580",
		modulation = {
			pattern = "saip_cycles",
			basePitch = 0.96,
			minPitch = 0.68,
			maxPitch = 1.22,
			cycleSec = 6.4,
			rotarySpeed = 0,
		},
		towers = {
			{
				modelName = "KM Europ 8-Port (RNA)",
				shortName = "KM Europ 8-Port",
				manufacturer = "KM Europ",
				specs = "8-port electromechanical · 380 Hz · 1.5s wind-up",
				visualType = "km_europ_8port",
				spotIndex = 1,
				offset = Vector3.new(-26, 0, -16),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 1.5,
				coastDownSec = 6.8,
				pattern = "saip_cycles",
				basePitch = 0.82,
				minPitch = 0.56,
				maxPitch = 1.08,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Hörmann ECN 2400 (SAIP)",
				shortName = "ECN 2400 SAIP",
				manufacturer = "Hörmann",
				specs = "SAIP 4-tier aluminum exponential horn mast · 380–530 Hz",
				visualType = "hormann_ecn2400",
				spotIndex = 1,
				offset = Vector3.new(26, 0, 16),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 0.08,
				coastDownSec = 0.14,
				pattern = "saip_cycles",
				basePitch = 0.98,
				minPitch = 0.72,
				maxPitch = 1.24,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "KM Europ 10-Port (S10)",
				shortName = "KM Europ S10",
				manufacturer = "KM Europ / Motralec",
				specs = "10-port high-output RNA stator · 435 Hz",
				visualType = "motralec_km10",
				spotIndex = 2,
				offset = Vector3.new(-23, 0, -14),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 2.1,
				coastDownSec = 7.2,
				pattern = "saip_cycles",
				basePitch = 0.88,
				minPitch = 0.60,
				maxPitch = 1.16,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Kockum Sonics Tyfon (EDF Dam)",
				shortName = "Kockum Tyfon",
				manufacturer = "Kockum Sonics",
				specs = "Twin compressed-air dam horn · 370/466 Hz",
				visualType = "kockum_tyfon",
				spotIndex = 2,
				offset = Vector3.new(23, 0, 14),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 0.30,
				coastDownSec = 0.50,
				pattern = "saip_cycles",
				basePitch = 0.76,
				minPitch = 0.54,
				maxPitch = 1.02,
				soundId = "rbxassetid://9114221580",
			},
		},
	},
	ISR = {
		id = "ISR",
		name = "Israel",
		code = "ISR",
		sirenModel = "ECN 3000 · ATI HPSS32 · Modulator · Haga S4A",
		zoneCenter = polarPos(210, INNER_RADIUS),
		spots = {
			{ name = "Coastal Plain", center = polarPos(210, INNER_RADIUS), padRadius = 54 },
			{ name = "Negev Outpost", center = polarPos(180, OUTER_RADIUS), padRadius = 50 },
		},
		groundColor = Color3.fromRGB(186, 164, 120),
		accentColor = Color3.fromRGB(224, 52, 52),
		flagColors = {
			Color3.fromRGB(0, 56, 184),
			Color3.fromRGB(255, 255, 255),
			Color3.fromRGB(0, 56, 184),
		},
		modes = { "Red Alert", "Pulse Alert", "Test" },
		defaultMode = "Red Alert",
		soundId = "rbxassetid://9114221580",
		modulation = {
			pattern = "red_alert",
			basePitch = 1.14,
			minPitch = 0.78,
			maxPitch = 1.44,
			cycleSec = 3.6,
			rotarySpeed = 0,
		},
		towers = {
			{
				modelName = "Hörmann ECN 3000 (Pikud HaOref)",
				shortName = "ECN 3000",
				manufacturer = "Hörmann",
				specs = "Electronic 12-horn array · Azaka 400–780 Hz",
				visualType = "hormann_ecn3000",
				spotIndex = 1,
				offset = Vector3.new(-26, 0, 16),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 0.08,
				coastDownSec = 0.14,
				pattern = "red_alert",
				basePitch = 1.14,
				minPitch = 0.78,
				maxPitch = 1.44,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "ATI Systems HPSS32 (Tzeva Adom)",
				shortName = "ATI HPSS32",
				manufacturer = "ATI Systems",
				specs = "8x 400W dual-tier speaker horn station (3200W) · Red Alert",
				visualType = "ati_hpss32",
				spotIndex = 1,
				offset = Vector3.new(26, 0, -16),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 0.08,
				coastDownSec = 0.14,
				pattern = "red_alert",
				basePitch = 1.2,
				minPitch = 0.82,
				maxPitch = 1.48,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Federal Signal Modulator 6024",
				shortName = "FS Modulator",
				manufacturer = "Federal Signal",
				specs = "6-tier omnidirectional electronic stack · Azaka",
				visualType = "fedsig_modulator",
				spotIndex = 2,
				offset = Vector3.new(-23, 0, 14),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 0.08,
				coastDownSec = 0.14,
				pattern = "red_alert",
				basePitch = 1.18,
				minPitch = 0.80,
				maxPitch = 1.46,
				soundId = "rbxassetid://9114221580",
			},
			{
				modelName = "Historic Haga S4A Rotor",
				shortName = "Haga S4A",
				manufacturer = "Elektror / Haga",
				specs = "Classic civil-defense motor siren · 420 Hz Azaka",
				visualType = "haga_s4a_rotor",
				spotIndex = 2,
				offset = Vector3.new(23, 0, -14),
				rotates = false,
				rotarySpeed = 0,
				spinUpSec = 3.5,
				coastDownSec = 7.6,
				pattern = "red_alert",
				basePitch = 0.96,
				minPitch = 0.60,
				maxPitch = 1.28,
				soundId = "rbxassetid://9114221580",
			},
		},
	},
}

function SirenConfig.getTotalSirenCount(): number
	local total = 0
	for _, countryId in ipairs(SirenConfig.COUNTRY_ORDER) do
		local c = SirenConfig.COUNTRIES[countryId]
		if c and c.towers then
			total += #c.towers
		end
	end
	return total
end

function SirenConfig.getTotalSpotCount(): number
	local total = 0
	for _, countryId in ipairs(SirenConfig.COUNTRY_ORDER) do
		local c = SirenConfig.COUNTRIES[countryId]
		if c and c.spots then
			total += #c.spots
		end
	end
	return total
end

SirenConfig.EF_TIERS = {
	{
		rating = "EF1",
		minScore = 0,
		funnelRadius = 11,
		funnelHeight = 56,
		suctionRadius = 26,
		damageRadius = 20,
		damagePerSecond = 26,
		walkSpeed = 28,
		cameraDistance = 42,
		lightningChance = 0.0,
		color = Color3.fromRGB(168, 178, 192),
	},
	{
		rating = "EF2",
		minScore = 300,
		funnelRadius = 15,
		funnelHeight = 68,
		suctionRadius = 34,
		damageRadius = 25,
		damagePerSecond = 34,
		walkSpeed = 34,
		cameraDistance = 52,
		lightningChance = 0.0,
		color = Color3.fromRGB(142, 152, 168),
	},
	{
		rating = "EF3",
		minScore = 800,
		funnelRadius = 20,
		funnelHeight = 82,
		suctionRadius = 44,
		damageRadius = 31,
		damagePerSecond = 44,
		walkSpeed = 40,
		cameraDistance = 64,
		lightningChance = 0.08,
		color = Color3.fromRGB(116, 126, 144),
	},
	{
		rating = "EF4",
		minScore = 1500,
		funnelRadius = 26,
		funnelHeight = 98,
		suctionRadius = 56,
		damageRadius = 38,
		damagePerSecond = 56,
		walkSpeed = 46,
		cameraDistance = 78,
		lightningChance = 0.18,
		color = Color3.fromRGB(92, 102, 120),
	},
	{
		rating = "EF5",
		minScore = 2400,
		funnelRadius = 33,
		funnelHeight = 116,
		suctionRadius = 72,
		damageRadius = 46,
		damagePerSecond = 72,
		walkSpeed = 54,
		cameraDistance = 94,
		lightningChance = 0.32,
		color = Color3.fromRGB(70, 78, 96),
	},
}

function SirenConfig.getTierForScore(score: number): (number, any)
	local bestIdx = 1
	for i, tier in ipairs(SirenConfig.EF_TIERS) do
		if score >= tier.minScore then
			bestIdx = i
		end
	end
	return bestIdx, SirenConfig.EF_TIERS[bestIdx]
end

local function makeFlagRect(
	parent: Instance,
	size: UDim2,
	pos: UDim2,
	color: Color3,
	zIndex: number,
	rot: number?,
	anchor: Vector2?
): Frame
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = pos
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	f.ZIndex = zIndex
	if rot then
		f.Rotation = rot
	end
	if anchor then
		f.AnchorPoint = anchor
	end
	f.Parent = parent
	return f
end

function SirenConfig.populateFlagGui(countryId: string, container: GuiObject, mirrored: boolean?)
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	container.ClipsDescendants = true
	container.BorderSizePixel = 0
	container.BackgroundTransparency = 0
	local isMirrored = mirrored == true

	if countryId == "USA" then
		container.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		local sh = 1 / 13
		for i = 0, 12, 2 do
			makeFlagRect(
				container,
				UDim2.fromScale(1, sh + 0.004),
				UDim2.fromScale(0, i * sh),
				Color3.fromRGB(178, 34, 52),
				1
			)
		end

		local cantonX = if isMirrored then 0.6 else 0
		local cantonH = 7 * sh
		local canton = makeFlagRect(
			container,
			UDim2.fromScale(0.4, cantonH),
			UDim2.fromScale(cantonX, 0),
			Color3.fromRGB(60, 59, 110),
			2
		)
		for row = 0, 8 do
			local count = if row % 2 == 0 then 6 else 5
			local cy = (row + 1) / 10
			for col = 0, count - 1 do
				local off = if row % 2 == 0 then 1 else 2
				local cx = (col * 2 + off) / 12
				local star = makeFlagRect(
					canton,
					UDim2.fromScale(0.068, 0.072),
					UDim2.fromScale(cx, cy),
					Color3.fromRGB(255, 255, 255),
					3,
					nil,
					Vector2.new(0.5, 0.5)
				)
				local corner = Instance.new("UICorner")
				corner.CornerRadius = UDim.new(1, 0)
				corner.Parent = star
			end
		end
	elseif countryId == "UK" then
		local navy = Color3.fromRGB(1, 33, 105)
		local white = Color3.fromRGB(255, 255, 255)
		local red = Color3.fromRGB(200, 16, 46)
		container.BackgroundColor3 = navy

		makeFlagRect(container, UDim2.fromScale(1.45, 0.19), UDim2.fromScale(0.5, 0.5), white, 1, 33.69, Vector2.new(0.5, 0.5))
		makeFlagRect(container, UDim2.fromScale(1.45, 0.19), UDim2.fromScale(0.5, 0.5), white, 1, -33.69, Vector2.new(0.5, 0.5))

		local sgn = if isMirrored then -1 else 1
		local dx = 0.022 * sgn
		local dy = 0.050 * sgn
		local quadrants = {
			{ pos = UDim2.fromScale(0, 0), rot = 33.69, off = UDim2.fromScale(0.5 - dx, 0.5 + dy) },
			{ pos = UDim2.fromScale(0.5, 0.5), rot = 33.69, off = UDim2.fromScale(0.5 + dx, 0.5 - dy) },
			{ pos = UDim2.fromScale(0.5, 0), rot = -33.69, off = UDim2.fromScale(0.5 - dx, 0.5 - dy) },
			{ pos = UDim2.fromScale(0, 0.5), rot = -33.69, off = UDim2.fromScale(0.5 + dx, 0.5 + dy) },
		}
		for _, q in ipairs(quadrants) do
			local qFrame = Instance.new("Frame")
			qFrame.Size = UDim2.fromScale(0.502, 0.502)
			qFrame.Position = q.pos
			qFrame.BackgroundTransparency = 1
			qFrame.ClipsDescendants = true
			qFrame.BorderSizePixel = 0
			qFrame.ZIndex = 2
			qFrame.Parent = container
			makeFlagRect(qFrame, UDim2.fromScale(2.8, 0.12), q.off, red, 2, q.rot, Vector2.new(0.5, 0.5))
		end

		makeFlagRect(container, UDim2.fromScale(7 / 30, 1), UDim2.fromScale(0.5, 0.5), white, 3, nil, Vector2.new(0.5, 0.5))
		makeFlagRect(container, UDim2.fromScale(1, 7 / 20), UDim2.fromScale(0.5, 0.5), white, 3, nil, Vector2.new(0.5, 0.5))
		makeFlagRect(container, UDim2.fromScale(4 / 30, 1), UDim2.fromScale(0.5, 0.5), red, 4, nil, Vector2.new(0.5, 0.5))
		makeFlagRect(container, UDim2.fromScale(1, 4 / 20), UDim2.fromScale(0.5, 0.5), red, 4, nil, Vector2.new(0.5, 0.5))
	elseif countryId == "JPN" then
		container.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		local disc = makeFlagRect(
			container,
			UDim2.fromScale(0.4, 0.6),
			UDim2.fromScale(0.5, 0.5),
			Color3.fromRGB(188, 0, 45),
			1,
			nil,
			Vector2.new(0.5, 0.5)
		)
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = disc
	elseif countryId == "FRA" then
		local blue = Color3.fromRGB(0, 35, 149)
		local white = Color3.fromRGB(255, 255, 255)
		local red = Color3.fromRGB(237, 41, 57)
		local order = if isMirrored then { red, white, blue } else { blue, white, red }
		container.BackgroundColor3 = white
		for idx, col in ipairs(order) do
			makeFlagRect(container, UDim2.fromScale(1 / 3 + 0.006, 1), UDim2.fromScale((idx - 1) / 3, 0), col, 1)
		end
	elseif countryId == "DEU" then
		local colors = {
			Color3.fromRGB(0, 0, 0),
			Color3.fromRGB(221, 0, 0),
			Color3.fromRGB(255, 206, 0),
		}
		container.BackgroundColor3 = colors[2]
		for idx, col in ipairs(colors) do
			makeFlagRect(container, UDim2.fromScale(1, 1 / 3 + 0.006), UDim2.fromScale(0, (idx - 1) / 3), col, 1)
		end
	elseif countryId == "ISR" then
		local blue = Color3.fromRGB(0, 56, 184)
		container.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		makeFlagRect(container, UDim2.fromScale(1, 0.14), UDim2.fromScale(0, 0.1), blue, 1)
		makeFlagRect(container, UDim2.fromScale(1, 0.14), UDim2.fromScale(0, 0.76), blue, 1)

		local starBox = Instance.new("Frame")
		starBox.Size = UDim2.fromScale(0.28, 0.42)
		starBox.Position = UDim2.fromScale(0.5, 0.5)
		starBox.AnchorPoint = Vector2.new(0.5, 0.5)
		starBox.BackgroundTransparency = 1
		starBox.BorderSizePixel = 0
		starBox.ZIndex = 2
		starBox.Parent = container

		local bars = {
			{ 0.5, 0.73, 0 },
			{ 0.301, 0.385, -60 },
			{ 0.699, 0.385, 60 },
			{ 0.5, 0.27, 0 },
			{ 0.301, 0.615, 60 },
			{ 0.699, 0.615, -60 },
		}
		for _, b in ipairs(bars) do
			makeFlagRect(
				starBox,
				UDim2.fromScale(0.84, 0.085),
				UDim2.fromScale(b[1], b[2]),
				blue,
				2,
				b[3],
				Vector2.new(0.5, 0.5)
			)
		end
	end
end

return SirenConfig
