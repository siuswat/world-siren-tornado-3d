--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local SirenConfig = require(ReplicatedStorage:WaitForChild("SirenConfig"))

-- Create Remotes synchronously before other scripts wait on them
local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
if not remotesFolder then
	remotesFolder = Instance.new("Folder")
	remotesFolder.Name = "Remotes"
	remotesFolder.Parent = ReplicatedStorage
end

for _, remoteName in pairs(SirenConfig.REMOTES) do
	if not remotesFolder:FindFirstChild(remoteName) then
		local remote = Instance.new("RemoteEvent")
		remote.Name = remoteName
		remote.Parent = remotesFolder
	end
end

-- Create internal server BindableEvents
local serverEventsFolder = ServerStorage:FindFirstChild("ServerEvents")
if not serverEventsFolder then
	serverEventsFolder = Instance.new("Folder")
	serverEventsFolder.Name = "ServerEvents"
	serverEventsFolder.Parent = ServerStorage
end

local function ensureBindable(name: string): BindableEvent
	local existing = serverEventsFolder:FindFirstChild(name)
	if existing and existing:IsA("BindableEvent") then
		return existing
	end
	local ev = Instance.new("BindableEvent")
	ev.Name = name
	ev.Parent = serverEventsFolder
	return ev
end

local onWorldRebuilt = ensureBindable("OnWorldRebuilt")
ensureBindable("SirenDamageRequest")

local function createPart(props: {
	Name: string?,
	Size: Vector3,
	CFrame: CFrame?,
	Position: Vector3?,
	Color: Color3?,
	Material: Enum.Material?,
	Shape: Enum.PartType?,
	Anchored: boolean?,
	CanCollide: boolean?,
	Transparency: number?,
	Parent: Instance,
}): Part
	local part = Instance.new("Part")
	part.Name = props.Name or "Part"
	part.Size = props.Size
	if props.CFrame then
		part.CFrame = props.CFrame
	elseif props.Position then
		part.Position = props.Position
	end
	part.Color = props.Color or Color3.fromRGB(160, 160, 160)
	part.Material = props.Material or Enum.Material.SmoothPlastic
	part.Shape = props.Shape or Enum.PartType.Block
	part.Anchored = if props.Anchored ~= nil then props.Anchored else true
	part.CanCollide = if props.CanCollide ~= nil then props.CanCollide else true
	part.Transparency = props.Transparency or 0
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = props.Parent
	return part
end

local function buildStaticTerrain()
	-- Remove starter placeholder Baseplate/SpawnLocation if present
	local starterPlate = Workspace:FindFirstChild("Baseplate")
	if starterPlate then
		starterPlate:Destroy()
	end
	local starterSpawn = Workspace:FindFirstChild("SpawnLocation")
	if starterSpawn then
		starterSpawn:Destroy()
	end

	local existingMap = Workspace:FindFirstChild("StaticWorld")
	if existingMap then
		existingMap:Destroy()
	end

	local staticWorld = Instance.new("Folder")
	staticWorld.Name = "StaticWorld"
	staticWorld.Parent = Workspace

	-- Main world slab (top surface at Y = 0)
	createPart({
		Name = "WorldGround",
		Size = Vector3.new(680, 6, 680),
		Position = Vector3.new(0, -3, 0),
		Color = Color3.fromRGB(72, 92, 74),
		Material = Enum.Material.Grass,
		Parent = staticWorld,
	})

	-- Boundary walls (subtle low curb)
	local borderOffsets = {
		{ Vector3.new(0, 2, -338), Vector3.new(680, 4, 4) },
		{ Vector3.new(0, 2, 338), Vector3.new(680, 4, 4) },
		{ Vector3.new(-338, 2, 0), Vector3.new(4, 4, 680) },
		{ Vector3.new(338, 2, 0), Vector3.new(4, 4, 680) },
	}
	for idx, info in ipairs(borderOffsets) do
		createPart({
			Name = "Boundary_" .. tostring(idx),
			Size = info[2],
			Position = info[1],
			Color = Color3.fromRGB(48, 54, 62),
			Material = Enum.Material.Concrete,
			Parent = staticWorld,
		})
	end

	-- Central Global Dispatch Plaza
	createPart({
		Name = "PlazaPad",
		Size = Vector3.new(4, 84, 84),
		CFrame = CFrame.new(0, -1.8, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Shape = Enum.PartType.Cylinder,
		Color = Color3.fromRGB(64, 70, 82),
		Material = Enum.Material.Concrete,
		Parent = staticWorld,
	})

	local spawnLoc = Instance.new("SpawnLocation")
	spawnLoc.Name = "PlazaSpawn"
	spawnLoc.Size = Vector3.new(12, 1, 12)
	spawnLoc.Position = Vector3.new(0, 0.7, 16)
	spawnLoc.Anchored = true
	spawnLoc.CanCollide = true
	spawnLoc.Neutral = true
	spawnLoc.Material = Enum.Material.SmoothPlastic
	spawnLoc.Color = Color3.fromRGB(45, 110, 175)
	spawnLoc.Duration = 0
	spawnLoc.Parent = staticWorld

	-- Dispatch Console Desk at origin
	local deskBase = createPart({
		Name = "DispatchDesk",
		Size = Vector3.new(14, 4, 7),
		Position = Vector3.new(0, 2.2, -10),
		Color = Color3.fromRGB(36, 42, 54),
		Material = Enum.Material.Metal,
		Parent = staticWorld,
	})

	createPart({
		Name = "DispatchHoloTable",
		Size = Vector3.new(11, 0.6, 5),
		Position = Vector3.new(0, 4.5, -10),
		Color = Color3.fromRGB(38, 175, 232),
		Material = Enum.Material.Neon,
		Transparency = 0.2,
		Parent = staticWorld,
	})

	local deskPrompt = Instance.new("ProximityPrompt")
	deskPrompt.Name = "OpenDispatchPrompt"
	deskPrompt.ActionText = "Open Global Siren Dispatch"
	deskPrompt.ObjectText = "World Emergency Console"
	deskPrompt.KeyboardKeyCode = Enum.KeyCode.E
	deskPrompt.HoldDuration = 0
	deskPrompt.MaxActivationDistance = 14
	deskPrompt.RequiresLineOfSight = false
	deskPrompt.Parent = deskBase

	local plazaSign = Instance.new("BillboardGui")
	plazaSign.Name = "DispatchSign"
	plazaSign.Adornee = deskBase
	plazaSign.Size = UDim2.fromOffset(260, 64)
	plazaSign.StudsOffset = Vector3.new(0, 7, 0)
	plazaSign.MaxDistance = 160
	plazaSign.Parent = deskBase

	local signLabel = Instance.new("TextLabel")
	signLabel.Size = UDim2.fromScale(1, 1)
	signLabel.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
	signLabel.BackgroundTransparency = 0.25
	signLabel.TextColor3 = Color3.fromRGB(240, 245, 255)
	signLabel.Font = Enum.Font.GothamBold
	signLabel.TextScaled = true
	signLabel.Text = "GLOBAL SIREN DISPATCH\n[M] Console  |  [T] Become Tornado"
	signLabel.Parent = plazaSign

	-- Build roads and zone pads for each country
	for _, countryId in ipairs(SirenConfig.COUNTRY_ORDER) do
		local country = SirenConfig.COUNTRIES[countryId]
		local center: Vector3 = country.zoneCenter
		local roadVec = Vector3.new(center.X, 0, center.Z)
		local dist = roadVec.Magnitude
		local mid = roadVec * 0.5
		local look = CFrame.lookAt(mid + Vector3.new(0, 0.12, 0), center + Vector3.new(0, 0.12, 0))

		createPart({
			Name = "Road_" .. countryId,
			Size = Vector3.new(12, 0.3, math.max(10, dist - 28)),
			CFrame = look,
			Color = Color3.fromRGB(58, 62, 70),
			Material = Enum.Material.Asphalt,
			Parent = staticWorld,
		})

		-- Country zone pad
		createPart({
			Name = "ZonePad_" .. countryId,
			Size = Vector3.new(0.6, 128, 128),
			CFrame = CFrame.new(center.X, 0.05, center.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = country.groundColor,
			Material = Enum.Material.Grass,
			Parent = staticWorld,
		})

		-- Flagpole, gold finial, and two-sided 3:2 flag cloth with SurfaceGui
		local flagBasePos = center + Vector3.new(0, 0, -44)
		createPart({
			Name = "FlagPole_" .. countryId,
			Size = Vector3.new(26, 1.2, 1.2),
			CFrame = CFrame.new(flagBasePos.X, 13, flagBasePos.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(220, 224, 230),
			Material = Enum.Material.Metal,
			Parent = staticWorld,
		})

		createPart({
			Name = "FlagFinial_" .. countryId,
			Size = Vector3.new(1.8, 1.8, 1.8),
			Position = Vector3.new(flagBasePos.X, 26.2, flagBasePos.Z),
			Shape = Enum.PartType.Ball,
			Color = Color3.fromRGB(238, 198, 72),
			Material = Enum.Material.Metal,
			Parent = staticWorld,
		})

		local flagCloth = createPart({
			Name = "FlagCloth_" .. countryId,
			Size = Vector3.new(10.5, 7, 0.25),
			Position = Vector3.new(flagBasePos.X + 5.85, 22.0, flagBasePos.Z),
			Color = Color3.fromRGB(245, 247, 250),
			Material = Enum.Material.Fabric,
			Parent = staticWorld,
		})

		for _, faceDef in ipairs({
			{ name = "FlagFaceBack", face = Enum.NormalId.Back, mirrored = false },
			{ name = "FlagFaceFront", face = Enum.NormalId.Front, mirrored = true },
		}) do
			local surfaceGui = Instance.new("SurfaceGui")
			surfaceGui.Name = faceDef.name
			surfaceGui.Face = faceDef.face
			surfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			surfaceGui.CanvasSize = Vector2.new(300, 200)
			surfaceGui.LightInfluence = 0.25
			surfaceGui.Parent = flagCloth

			local flagFrame = Instance.new("Frame")
			flagFrame.Name = "FlagRoot"
			flagFrame.Size = UDim2.fromScale(1, 1)
			flagFrame.BorderSizePixel = 0
			flagFrame.Parent = surfaceGui
			SirenConfig.populateFlagGui(countryId, flagFrame, faceDef.mirrored)
		end

		local zoneSignPart = createPart({
			Name = "ZoneBanner_" .. countryId,
			Size = Vector3.new(2, 2, 2),
			Position = Vector3.new(flagBasePos.X, 27, flagBasePos.Z),
			Transparency = 1,
			CanCollide = false,
			Parent = staticWorld,
		})

		local banner = Instance.new("BillboardGui")
		banner.Name = "CountryBanner"
		banner.Adornee = zoneSignPart
		banner.Size = UDim2.fromOffset(220, 56)
		banner.StudsOffset = Vector3.new(0, 2, 0)
		banner.MaxDistance = 260
		banner.Parent = zoneSignPart

		local bannerLabel = Instance.new("TextLabel")
		bannerLabel.Size = UDim2.fromScale(1, 1)
		bannerLabel.BackgroundColor3 = Color3.fromRGB(20, 24, 30)
		bannerLabel.BackgroundTransparency = 0.2
		bannerLabel.TextColor3 = country.accentColor
		bannerLabel.Font = Enum.Font.GothamBold
		bannerLabel.TextScaled = true
		bannerLabel.Text = string.upper(country.name) .. "\n" .. country.sirenModel
		bannerLabel.Parent = banner
	end
end

local function buildSirenHeadGeometry(
	visualType: string,
	rotates: boolean,
	pivotPos: Vector3,
	parentFolder: Folder,
	accentColor: Color3
)
	if visualType == "thunderbolt_1000t" then
		-- Yellow Federal Signal Thunderbolt 1000T directional blower & flared horn
		createPart({
			Name = "HeadChopperBox",
			Size = Vector3.new(3.6, 2.8, 3.6),
			Position = pivotPos,
			Color = Color3.fromRGB(242, 196, 44),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "HeadHorn",
			Size = Vector3.new(2.8, 2.6, 5.4),
			Position = pivotPos + Vector3.new(0, 0.2, -3.5),
			Color = Color3.fromRGB(234, 184, 34),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "HornMouth",
			Size = Vector3.new(3.8, 3.4, 1.0),
			Position = pivotPos + Vector3.new(0, 0.2, -6.0),
			Color = Color3.fromRGB(36, 38, 44),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "fedsig_2001_130" then
		-- Federal Signal 2001-130 rotator gearbox + white fiberglass projector cone
		createPart({
			Name = "RotatorBox",
			Size = Vector3.new(2.8, 2.4, 2.8),
			Position = pivotPos - Vector3.new(0, 1.4, 0),
			Color = Color3.fromRGB(92, 98, 108),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "RotorDrum",
			Size = Vector3.new(3.2, 3.2, 3.2),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 0.6, 0)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(224, 228, 234),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "ProjectorCone",
			Size = Vector3.new(4.2, 4.0, 5.0),
			Position = pivotPos + Vector3.new(0, 0.6, -3.6),
			Color = Color3.fromRGB(246, 248, 250),
			Material = Enum.Material.SmoothPlastic,
			Parent = parentFolder,
		})
		createPart({
			Name = "ConeMouth",
			Size = Vector3.new(4.4, 4.2, 0.6),
			Position = pivotPos + Vector3.new(0, 0.6, -6.0),
			Color = Color3.fromRGB(36, 40, 46),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "carter_4hp" then
		-- Carter Brothers 4HP Double-Ended twin WWII shrouded rotors
		createPart({
			Name = "CarterMotorBarrel",
			Size = Vector3.new(2.4, 2.6, 2.4),
			Position = pivotPos,
			Color = Color3.fromRGB(48, 54, 58),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "CarterRotorLeft",
			Size = Vector3.new(2.4, 3.4, 3.4),
			CFrame = CFrame.new(pivotPos + Vector3.new(-2.4, 0.2, 0)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(46, 84, 54),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "CarterRotorRight",
			Size = Vector3.new(2.4, 3.4, 3.4),
			CFrame = CFrame.new(pivotPos + Vector3.new(2.4, 0.2, 0)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(46, 84, 54),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "CarterRainHood",
			Size = Vector3.new(7.4, 0.6, 3.8),
			Position = pivotPos + Vector3.new(0, 2.1, 0),
			Color = Color3.fromRGB(38, 70, 44),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "gents_tritone" then
		-- Gents of Leicester vertical slotted cast-iron 10/12/15-port bell housing
		createPart({
			Name = "GentsStator",
			Size = Vector3.new(3.4, 4.2, 3.4),
			Position = pivotPos,
			Color = Color3.fromRGB(46, 86, 54),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "GentsDome",
			Size = Vector3.new(2.0, 5.2, 5.2),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(56, 102, 66),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "toa_tc651m" then
		-- TOA TC-651M 4x weatherproof reflex horn cluster + solar panel + Yagi antenna
		createPart({
			Name = "HeadHub",
			Size = Vector3.new(2.2, 3.2, 2.2),
			Position = pivotPos,
			Color = Color3.fromRGB(235, 238, 242),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		local hornOffsets = {
			{ Vector3.new(0, 0.4, -2.3), Vector3.new(1.9, 1.9, 3.0) },
			{ Vector3.new(0, 0.4, 2.3), Vector3.new(1.9, 1.9, 3.0) },
			{ Vector3.new(-2.3, 0.4, 0), Vector3.new(3.0, 1.9, 1.9) },
			{ Vector3.new(2.3, 0.4, 0), Vector3.new(3.0, 1.9, 1.9) },
		}
		for i, info in ipairs(hornOffsets) do
			createPart({
				Name = "TOAHorn_" .. tostring(i),
				Size = info[2],
				Position = pivotPos + info[1],
				Color = Color3.fromRGB(242, 244, 248),
				Material = Enum.Material.Metal,
				Parent = parentFolder,
			})
		end
		createPart({
			Name = "SolarPanel",
			Size = Vector3.new(4.4, 0.3, 3.2),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 2.8, 0)) * CFrame.Angles(math.rad(22), 0, 0),
			Color = Color3.fromRGB(24, 52, 118),
			Material = Enum.Material.Glass,
			Parent = parentFolder,
		})
		createPart({
			Name = "YagiAntenna",
			Size = Vector3.new(0.25, 3.2, 0.25),
			Position = pivotPos + Vector3.new(0, 4.4, 0),
			Color = Color3.fromRGB(190, 198, 208),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "toa_line_array" then
		-- TOA Vertical Horn Array tsunami stacked speaker column
		createPart({
			Name = "LineArraySpine",
			Size = Vector3.new(2.2, 7.2, 2.2),
			Position = pivotPos + Vector3.new(0, 0.8, 0),
			Color = Color3.fromRGB(228, 232, 238),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for modIdx = 1, 4 do
			createPart({
				Name = "ArrayHorn_" .. tostring(modIdx),
				Size = Vector3.new(3.8, 1.1, 3.2),
				Position = pivotPos + Vector3.new(0, -1.8 + (modIdx - 1) * 1.5, -0.4),
				Color = Color3.fromRGB(240, 244, 248),
				Material = Enum.Material.Metal,
				Parent = parentFolder,
			})
		end
	elseif visualType == "elektror_e57" then
		-- Elektror / Hörmann E57 9-port stator + wide conical mushroom Schutzdach
		createPart({
			Name = "E57Stator",
			Size = Vector3.new(2.8, 2.2, 2.8),
			Position = pivotPos - Vector3.new(0, 0.6, 0),
			Color = Color3.fromRGB(108, 114, 124),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "E57MushroomCap",
			Size = Vector3.new(1.5, 7.6, 7.6),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 0.9, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(152, 158, 168),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "hormann_hls273" then
		-- Hörmann HLS 273 4 square radial fiberglass compressed-air horns
		createPart({
			Name = "HLSHead",
			Size = Vector3.new(2.6, 2.6, 2.6),
			Position = pivotPos,
			Color = Color3.fromRGB(102, 108, 118),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		local radial = {
			{ Vector3.new(0, 0.2, -2.5), Vector3.new(2.2, 2.2, 3.2) },
			{ Vector3.new(0, 0.2, 2.5), Vector3.new(2.2, 2.2, 3.2) },
			{ Vector3.new(-2.5, 0.2, 0), Vector3.new(3.2, 2.2, 2.2) },
			{ Vector3.new(2.5, 0.2, 0), Vector3.new(3.2, 2.2, 2.2) },
		}
		for i, info in ipairs(radial) do
			createPart({
				Name = "HLSHorn_" .. tostring(i),
				Size = info[2],
				Position = pivotPos + info[1],
				Color = Color3.fromRGB(206, 212, 220),
				Material = Enum.Material.SmoothPlastic,
				Parent = parentFolder,
			})
		end
	elseif visualType == "km_europ_8port" then
		-- KM Europ 8-Port French RNA electromechanical cylindrical stator + hood
		createPart({
			Name = "KMEuropDrum",
			Size = Vector3.new(3.4, 3.6, 3.6),
			CFrame = CFrame.new(pivotPos) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(84, 92, 104),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "KMRainCap",
			Size = Vector3.new(1.2, 5.4, 5.4),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 2.1, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(132, 140, 152),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "hormann_ecn2400" then
		-- Hörmann ECN 2400 SAIP 4-tier rectangular electronic horn mast
		createPart({
			Name = "ECN2400Column",
			Size = Vector3.new(2.2, 5.6, 2.2),
			Position = pivotPos + Vector3.new(0, 0.4, 0),
			Color = Color3.fromRGB(48, 84, 146),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for tier = 1, 4 do
			createPart({
				Name = "ECN2400Horn_" .. tostring(tier),
				Size = Vector3.new(5.2, 0.9, 2.8),
				Position = pivotPos + Vector3.new(0, -1.6 + (tier - 1) * 1.35, 0),
				Color = Color3.fromRGB(82, 128, 194),
				Material = Enum.Material.Metal,
				Parent = parentFolder,
			})
		end
	elseif visualType == "hormann_ecn3000" then
		-- Hörmann ECN 3000 Pikud HaOref multi-tier rectangular horn array
		createPart({
			Name = "ECN3000Spine",
			Size = Vector3.new(2.2, 6.2, 2.2),
			Position = pivotPos + Vector3.new(0, 0.5, 0),
			Color = Color3.fromRGB(218, 222, 228),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for tier = 1, 3 do
			createPart({
				Name = "ECN3000Tier_" .. tostring(tier),
				Size = Vector3.new(5.6, 1.2, 3.2),
				Position = pivotPos + Vector3.new(0, -1.3 + (tier - 1) * 1.75, 0),
				Color = Color3.fromRGB(236, 238, 242),
				Material = Enum.Material.SmoothPlastic,
				Parent = parentFolder,
			})
		end
	else
		-- ATI Systems HPSS32 stacked circular omni speaker discs
		createPart({
			Name = "ATICore",
			Size = Vector3.new(2.0, 5.6, 2.0),
			Position = pivotPos + Vector3.new(0, 0.3, 0),
			Color = Color3.fromRGB(228, 222, 208),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for disc = 1, 4 do
			createPart({
				Name = "ATIDisc_" .. tostring(disc),
				Size = Vector3.new(0.7, 4.8, 4.8),
				CFrame = CFrame.new(pivotPos + Vector3.new(0, -1.6 + (disc - 1) * 1.35, 0))
					* CFrame.Angles(0, 0, math.rad(90)),
				Shape = Enum.PartType.Cylinder,
				Color = if disc == 3 then accentColor else Color3.fromRGB(238, 234, 224),
				Material = Enum.Material.Metal,
				Parent = parentFolder,
			})
		end
	end

	-- Directional acoustic beam cone for rotating models
	if rotates then
		createPart({
			Name = "BeamCone",
			Size = Vector3.new(6.5, 5.0, 26),
			Position = pivotPos + Vector3.new(0, 0.2, -18),
			Color = accentColor,
			Material = Enum.Material.Neon,
			CanCollide = false,
			Transparency = 1,
			Parent = parentFolder,
		})
	end
end

local function buildSingleSiren(country: any, tower: any, index: number, worldPos: Vector3, sirensFolder: Folder)
	local sirenId = country.id .. "_" .. tostring(index)
	local model = Instance.new("Model")
	model.Name = sirenId
	model:SetAttribute("SirenId", sirenId)
	model:SetAttribute("CountryId", country.id)
	model:SetAttribute("Index", index)
	model:SetAttribute("ModelName", tower.modelName)
	model:SetAttribute("ShortName", tower.shortName)
	model:SetAttribute("VisualType", tower.visualType)
	model:SetAttribute("Rotates", tower.rotates)
	model:SetAttribute("RotarySpeed", tower.rotarySpeed)
	model:SetAttribute("SpinUpSec", tower.spinUpSec)
	model:SetAttribute("CoastDownSec", tower.coastDownSec)
	model:SetAttribute("Active", false)
	model:SetAttribute("Destroyed", false)
	model:SetAttribute("Mode", country.defaultMode)
	model:SetAttribute("Health", SirenConfig.SIREN_MAX_HEALTH)
	model:SetAttribute("MaxHealth", SirenConfig.SIREN_MAX_HEALTH)
	model:SetAttribute("DebrisLaunched", false)

	local basePad = createPart({
		Name = "BasePad",
		Size = Vector3.new(8, 1.2, 8),
		Position = worldPos + Vector3.new(0, 0.6, 0),
		Color = Color3.fromRGB(74, 78, 86),
		Material = Enum.Material.Concrete,
		Parent = model,
	})

	local controlBox = createPart({
		Name = "ControlBox",
		Size = Vector3.new(2.6, 4.2, 1.8),
		Position = worldPos + Vector3.new(0, 3.2, 2.2),
		Color = Color3.fromRGB(92, 98, 108),
		Material = Enum.Material.Metal,
		Parent = model,
	})

	-- Model-specific ground hardware (Thunderbolt blower box / HLS air bunker)
	if tower.visualType == "thunderbolt_1000t" then
		createPart({
			Name = "BlowerCabinet",
			Size = Vector3.new(3.2, 4.2, 2.6),
			Position = worldPos + Vector3.new(3.0, 3.2, 0),
			Color = Color3.fromRGB(234, 184, 34),
			Material = Enum.Material.Metal,
			Parent = model,
		})
		createPart({
			Name = "AirRiserPipe",
			Size = Vector3.new(22, 0.55, 0.55),
			CFrame = CFrame.new(worldPos + Vector3.new(1.5, 12, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(234, 184, 34),
			Material = Enum.Material.Metal,
			Parent = model,
		})
	elseif tower.visualType == "hormann_hls273" then
		createPart({
			Name = "CompressedAirTank",
			Size = Vector3.new(3.4, 3.6, 4.2),
			Position = worldPos + Vector3.new(-3.1, 2.8, 0),
			Color = Color3.fromRGB(108, 114, 124),
			Material = Enum.Material.Metal,
			Parent = model,
		})
	elseif tower.visualType == "fedsig_2001_130" then
		createPart({
			Name = "BatteryCabinetLeft",
			Size = Vector3.new(1.4, 2.8, 1.8),
			Position = worldPos + Vector3.new(-1.4, 8.5, 0),
			Color = Color3.fromRGB(210, 214, 220),
			Material = Enum.Material.Metal,
			Parent = model,
		})
		createPart({
			Name = "BatteryCabinetRight",
			Size = Vector3.new(1.4, 2.8, 1.8),
			Position = worldPos + Vector3.new(1.4, 8.5, 0),
			Color = Color3.fromRGB(210, 214, 220),
			Material = Enum.Material.Metal,
			Parent = model,
		})
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "SirenTogglePrompt"
	prompt.ActionText = "Activate / Silence Siren"
	prompt.ObjectText = tower.modelName .. " (" .. country.code .. ")"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = controlBox

	local pole = createPart({
		Name = "Pole",
		Size = Vector3.new(22, 1.6, 1.6),
		CFrame = CFrame.new(worldPos + Vector3.new(0, 12, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Shape = Enum.PartType.Cylinder,
		Color = Color3.fromRGB(122, 128, 138),
		Material = Enum.Material.Metal,
		Parent = model,
	})

	local pivotPos = worldPos + Vector3.new(0, 23.6, 0)
	local headPivot = createPart({
		Name = "HeadPivot",
		Size = Vector3.new(1.5, 1.5, 1.5),
		Position = pivotPos,
		Transparency = 1,
		CanCollide = false,
		Parent = model,
	})

	local headFolder = Instance.new("Folder")
	headFolder.Name = "HeadParts"
	headFolder.Parent = model
	buildSirenHeadGeometry(tower.visualType, tower.rotates, pivotPos, headFolder, country.accentColor)

	local beacon = createPart({
		Name = "Beacon",
		Size = Vector3.new(1.8, 1.8, 1.8),
		Position = pivotPos + Vector3.new(0, 4.2, 0),
		Shape = Enum.PartType.Ball,
		Color = Color3.fromRGB(65, 65, 72),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Parent = model,
	})

	local beaconLight = Instance.new("PointLight")
	beaconLight.Name = "BeaconLight"
	beaconLight.Color = country.accentColor
	beaconLight.Range = 46
	beaconLight.Brightness = 0
	beaconLight.Enabled = false
	beaconLight.Parent = beacon

	local soundEmitter = createPart({
		Name = "SoundEmitter",
		Size = Vector3.new(1, 1, 1),
		Position = pivotPos,
		Transparency = 1,
		CanCollide = false,
		Parent = model,
	})

	local sirenSound = Instance.new("Sound")
	sirenSound.Name = "SirenAudio"
	sirenSound.SoundId = tower.soundId or country.soundId
	sirenSound.Looped = true
	sirenSound.Volume = 0.85
	sirenSound.PlaybackSpeed = tower.basePitch or country.modulation.basePitch
	sirenSound.RollOffMode = Enum.RollOffMode.InverseTapered
	sirenSound.RollOffMinDistance = 28
	sirenSound.RollOffMaxDistance = 320
	sirenSound.Parent = soundEmitter

	local sparkAttachment = Instance.new("Attachment")
	sparkAttachment.Name = "SparkAttachment"
	sparkAttachment.Parent = pole

	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "Sparks"
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 200, 70), Color3.fromRGB(255, 90, 20))
	sparks.Size = NumberSequence.new(0.6, 0.1)
	sparks.Lifetime = NumberRange.new(0.25, 0.55)
	sparks.Rate = 45
	sparks.Speed = NumberRange.new(12, 26)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Enabled = false
	sparks.Parent = sparkAttachment

	-- Status & Health Billboard
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "StatusBillboard"
	billboard.Adornee = headPivot
	billboard.Size = UDim2.fromOffset(210, 60)
	billboard.StudsOffset = Vector3.new(0, 7.2, 0)
	billboard.MaxDistance = 170
	billboard.Parent = headPivot

	local container = Instance.new("Frame")
	container.Name = "Container"
	container.Size = UDim2.fromScale(1, 1)
	container.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	container.BackgroundTransparency = 0.25
	container.BorderSizePixel = 0
	container.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = container

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Name = "TitleLabel"
	titleLabel.Size = UDim2.new(1, -8, 0.45, 0)
	titleLabel.Position = UDim2.fromOffset(4, 2)
	titleLabel.BackgroundTransparency = 1
	titleLabel.TextColor3 = Color3.fromRGB(240, 244, 250)
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextScaled = true
	titleLabel.Text = country.code .. " #" .. tostring(index) .. " - " .. tower.modelName
	titleLabel.Parent = container

	local statusLabel = Instance.new("TextLabel")
	statusLabel.Name = "StatusLabel"
	statusLabel.Size = UDim2.new(1, -8, 0.3, 0)
	statusLabel.Position = UDim2.new(0, 4, 0.45, 0)
	statusLabel.BackgroundTransparency = 1
	statusLabel.TextColor3 = Color3.fromRGB(165, 175, 190)
	statusLabel.Font = Enum.Font.GothamSemibold
	statusLabel.TextScaled = true
	statusLabel.Text = "STANDBY"
	statusLabel.Parent = container

	local hpBg = Instance.new("Frame")
	hpBg.Name = "HealthBarBg"
	hpBg.Size = UDim2.new(1, -12, 0, 7)
	hpBg.Position = UDim2.new(0, 6, 1, -11)
	hpBg.BackgroundColor3 = Color3.fromRGB(45, 50, 60)
	hpBg.BorderSizePixel = 0
	hpBg.Parent = container

	local hpFill = Instance.new("Frame")
	hpFill.Name = "HealthBarFill"
	hpFill.Size = UDim2.fromScale(1, 1)
	hpFill.BackgroundColor3 = Color3.fromRGB(64, 200, 120)
	hpFill.BorderSizePixel = 0
	hpFill.Parent = hpBg

	model.PrimaryPart = basePad
	model.Parent = sirensFolder
end

local function addDestructibleProp(
	name: string,
	size: Vector3,
	pos: Vector3,
	color: Color3,
	material: Enum.Material,
	parentFolder: Folder,
	shape: Enum.PartType?
)
	local p = createPart({
		Name = name,
		Size = size,
		Position = pos,
		Color = color,
		Material = material,
		Shape = shape,
		Parent = parentFolder,
	})
	p:SetAttribute("Destructible", true)
	p:SetAttribute("Points", SirenConfig.PROP_POINTS)
	p:SetAttribute("Captured", false)
end

local function buildCountryProps(countryId: string, center: Vector3, destFolder: Folder)
	if countryId == "USA" then
		-- Red Barn
		addDestructibleProp("USA_BarnBody", Vector3.new(14, 10, 18), center + Vector3.new(-32, 5, 22), Color3.fromRGB(168, 42, 42), Enum.Material.WoodPlanks, destFolder)
		addDestructibleProp("USA_BarnRoof", Vector3.new(15, 3, 19), center + Vector3.new(-32, 11.5, 22), Color3.fromRGB(68, 54, 46), Enum.Material.Slate, destFolder)
		-- Midwest House
		addDestructibleProp("USA_HouseWall", Vector3.new(10, 7, 10), center + Vector3.new(30, 3.5, -24), Color3.fromRGB(224, 214, 194), Enum.Material.Wood, destFolder)
		addDestructibleProp("USA_HouseRoof", Vector3.new(11, 2.6, 11), center + Vector3.new(30, 8.3, -24), Color3.fromRGB(92, 68, 54), Enum.Material.Slate, destFolder)
		-- Water tower tank
		addDestructibleProp("USA_WaterTank", Vector3.new(8, 9, 8), center + Vector3.new(0, 12, 32), Color3.fromRGB(190, 200, 210), Enum.Material.Metal, destFolder, Enum.PartType.Cylinder)
		addDestructibleProp("USA_WaterLeg", Vector3.new(4, 8, 4), center + Vector3.new(0, 4, 32), Color3.fromRGB(108, 114, 122), Enum.Material.Metal, destFolder)
	elseif countryId == "UK" then
		-- Brick Cottages & Red Phone Booth
		addDestructibleProp("UK_Cottage1", Vector3.new(12, 8, 10), center + Vector3.new(-30, 4, -22), Color3.fromRGB(154, 84, 68), Enum.Material.Brick, destFolder)
		addDestructibleProp("UK_Cottage1Roof", Vector3.new(13, 2.5, 11), center + Vector3.new(-30, 9.2, -22), Color3.fromRGB(58, 62, 68), Enum.Material.Slate, destFolder)
		addDestructibleProp("UK_ClockTower", Vector3.new(6, 20, 6), center + Vector3.new(28, 10, 22), Color3.fromRGB(186, 168, 134), Enum.Material.Limestone, destFolder)
		addDestructibleProp("UK_ClockFace", Vector3.new(6.4, 3.4, 6.4), center + Vector3.new(28, 17, 22), Color3.fromRGB(245, 240, 222), Enum.Material.Neon, destFolder)
		addDestructibleProp("UK_PhoneBooth", Vector3.new(3.2, 7.5, 3.2), center + Vector3.new(4, 3.75, 24), Color3.fromRGB(205, 28, 36), Enum.Material.SmoothPlastic, destFolder)
	elseif countryId == "JPN" then
		-- Torii Gate & Pagoda + Sakura Trees
		addDestructibleProp("JPN_ToriiLeft", Vector3.new(2, 12, 2), center + Vector3.new(-6, 6, 24), Color3.fromRGB(204, 38, 38), Enum.Material.Wood, destFolder)
		addDestructibleProp("JPN_ToriiRight", Vector3.new(2, 12, 2), center + Vector3.new(6, 6, 24), Color3.fromRGB(204, 38, 38), Enum.Material.Wood, destFolder)
		addDestructibleProp("JPN_ToriiBeam", Vector3.new(17, 2.2, 2.6), center + Vector3.new(0, 12.5, 24), Color3.fromRGB(204, 38, 38), Enum.Material.Wood, destFolder)
		addDestructibleProp("JPN_Pagoda", Vector3.new(11, 10, 11), center + Vector3.new(-30, 5, 20), Color3.fromRGB(224, 218, 208), Enum.Material.Wood, destFolder)
		addDestructibleProp("JPN_PagodaRoof", Vector3.new(14, 2.5, 14), center + Vector3.new(-30, 11.2, 20), Color3.fromRGB(52, 60, 74), Enum.Material.Slate, destFolder)
		addDestructibleProp("JPN_SakuraTrunk", Vector3.new(2.2, 7, 2.2), center + Vector3.new(28, 3.5, -20), Color3.fromRGB(96, 66, 48), Enum.Material.Wood, destFolder)
		addDestructibleProp("JPN_SakuraCanopy", Vector3.new(9, 7, 9), center + Vector3.new(28, 9, -20), Color3.fromRGB(246, 174, 200), Enum.Material.Grass, destFolder, Enum.PartType.Ball)
	elseif countryId == "DEU" then
		-- Half-Timbered Houses & Pines
		addDestructibleProp("DEU_House1", Vector3.new(12, 9, 11), center + Vector3.new(-28, 4.5, -24), Color3.fromRGB(232, 224, 204), Enum.Material.Plaster, destFolder)
		addDestructibleProp("DEU_House1Roof", Vector3.new(13, 3.2, 12), center + Vector3.new(-28, 10.5, -24), Color3.fromRGB(168, 66, 46), Enum.Material.Slate, destFolder)
		addDestructibleProp("DEU_House2", Vector3.new(10, 8, 10), center + Vector3.new(30, 4, 24), Color3.fromRGB(220, 210, 190), Enum.Material.Plaster, destFolder)
		addDestructibleProp("DEU_Pine1", Vector3.new(6, 13, 6), center + Vector3.new(0, 6.5, 28), Color3.fromRGB(46, 92, 54), Enum.Material.Grass, destFolder)
		addDestructibleProp("DEU_Pine2", Vector3.new(5, 11, 5), center + Vector3.new(-10, 5.5, 32), Color3.fromRGB(40, 82, 48), Enum.Material.Grass, destFolder)
	elseif countryId == "FRA" then
		-- Café & Miniature Iron Lattice Tower
		addDestructibleProp("FRA_Cafe", Vector3.new(14, 8, 10), center + Vector3.new(-30, 4, 22), Color3.fromRGB(234, 222, 198), Enum.Material.Limestone, destFolder)
		addDestructibleProp("FRA_CafeAwning", Vector3.new(14, 1.2, 4), center + Vector3.new(-30, 5.5, 29), Color3.fromRGB(194, 48, 54), Enum.Material.Fabric, destFolder)
		addDestructibleProp("FRA_TowerBase", Vector3.new(8, 10, 8), center + Vector3.new(28, 5, -22), Color3.fromRGB(92, 86, 80), Enum.Material.Metal, destFolder)
		addDestructibleProp("FRA_TowerSpire", Vector3.new(3.5, 14, 3.5), center + Vector3.new(28, 16, -22), Color3.fromRGB(108, 102, 96), Enum.Material.Metal, destFolder)
		addDestructibleProp("FRA_Cypress", Vector3.new(4, 14, 4), center + Vector3.new(4, 7, 28), Color3.fromRGB(54, 100, 64), Enum.Material.Grass, destFolder)
	else
		-- ISR Sandstone Terraced Buildings & Palms
		addDestructibleProp("ISR_Building1", Vector3.new(14, 9, 12), center + Vector3.new(-28, 4.5, -22), Color3.fromRGB(224, 204, 166), Enum.Material.Sandstone, destFolder)
		addDestructibleProp("ISR_Building2", Vector3.new(11, 12, 10), center + Vector3.new(28, 6, 22), Color3.fromRGB(216, 194, 152), Enum.Material.Sandstone, destFolder)
		addDestructibleProp("ISR_PalmTrunk", Vector3.new(2, 11, 2), center + Vector3.new(2, 5.5, 28), Color3.fromRGB(122, 92, 62), Enum.Material.Wood, destFolder)
		addDestructibleProp("ISR_PalmCrown", Vector3.new(9, 4, 9), center + Vector3.new(2, 12, 28), Color3.fromRGB(78, 134, 62), Enum.Material.Grass, destFolder, Enum.PartType.Ball)
	end
end

local function buildDynamicEntities()
	local existingSirens = Workspace:FindFirstChild("Sirens")
	if existingSirens then
		existingSirens:Destroy()
	end
	local existingDest = Workspace:FindFirstChild("Destructibles")
	if existingDest then
		existingDest:Destroy()
	end

	local sirensFolder = Instance.new("Folder")
	sirensFolder.Name = "Sirens"
	sirensFolder.Parent = Workspace

	local destFolder = Instance.new("Folder")
	destFolder.Name = "Destructibles"
	destFolder.Parent = Workspace

	for _, countryId in ipairs(SirenConfig.COUNTRY_ORDER) do
		local country = SirenConfig.COUNTRIES[countryId]
		for idx, tower in ipairs(country.towers) do
			buildSingleSiren(country, tower, idx, country.zoneCenter + tower.offset, sirensFolder)
		end
		buildCountryProps(countryId, country.zoneCenter, destFolder)
	end
end

buildStaticTerrain()
buildDynamicEntities()

-- Ensure Tornadoes folder exists
if not Workspace:FindFirstChild("Tornadoes") then
	local tFolder = Instance.new("Folder")
	tFolder.Name = "Tornadoes"
	tFolder.Parent = Workspace
end

workspace:SetAttribute("WorldReady", true)

-- World Rebuild handler with 3-second cooldown
local rebuildRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.WorldRebuild) :: RemoteEvent
local alertRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.AlertBroadcast) :: RemoteEvent
local lastRebuildClock = 0

rebuildRemote.OnServerEvent:Connect(function(player: Player)
	local now = os.clock()
	if now - lastRebuildClock < 3 then
		return
	end
	lastRebuildClock = now
	buildDynamicEntities()
	onWorldRebuilt:Fire(player)
	alertRemote:FireAllClients({
		title = "WORLD REBUILT",
		message = player.DisplayName .. " restored all 12 country sirens and landmarks.",
		color = Color3.fromRGB(64, 196, 128),
	})
end)
