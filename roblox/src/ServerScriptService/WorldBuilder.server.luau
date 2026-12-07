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

	-- Build roads, regional spur roads, and zone pads for each country's spots
	local function buildRoadSegment(roadName: string, fromPos: Vector3, toPos: Vector3, width: number)
		local delta = Vector3.new(toPos.X - fromPos.X, 0, toPos.Z - fromPos.Z)
		local dist = delta.Magnitude
		if dist < 4 then
			return
		end
		local mid = Vector3.new((fromPos.X + toPos.X) * 0.5, 0.12, (fromPos.Z + toPos.Z) * 0.5)
		local look = CFrame.lookAt(mid, Vector3.new(toPos.X, 0.12, toPos.Z))
		createPart({
			Name = roadName,
			Size = Vector3.new(width, 0.3, math.max(8, dist - 20)),
			CFrame = look,
			Color = Color3.fromRGB(58, 62, 70),
			Material = Enum.Material.Asphalt,
			Parent = staticWorld,
		})
	end

	for _, countryId in ipairs(SirenConfig.COUNTRY_ORDER) do
		local country = SirenConfig.COUNTRIES[countryId]
		local spots = country.spots
		if spots and spots[1] then
			buildRoadSegment("Road_" .. countryId, Vector3.zero, spots[1].center, 12)
			for spotIdx = 2, #spots do
				buildRoadSegment(
					"SpurRoad_" .. countryId .. "_" .. tostring(spotIdx),
					spots[1].center,
					spots[spotIdx].center,
					9
				)
			end
		end

		for spotIdx, spot in ipairs(spots) do
			local center: Vector3 = spot.center
			local padRadius: number = spot.padRadius or 54
			local padDiam = padRadius * 2

			-- Country spot pad
			createPart({
				Name = "ZonePad_" .. countryId .. "_" .. tostring(spotIdx),
				Size = Vector3.new(0.6, padDiam, padDiam),
				CFrame = CFrame.new(center.X, 0.05, center.Z) * CFrame.Angles(0, 0, math.rad(90)),
				Shape = Enum.PartType.Cylinder,
				Color = country.groundColor,
				Material = Enum.Material.Grass,
				Parent = staticWorld,
			})

			-- Flagpole, gold finial, and two-sided 3:2 flag cloth with SurfaceGui
			local poleHeight = 26
			local clothW = 10.5
			local clothH = 7
			if spotIdx > 1 then
				poleHeight = 22
				clothW = 9.0
				clothH = 6.0
			end
			local flagBasePos = center + Vector3.new(0, 0, -(padRadius - 14))
			createPart({
				Name = "FlagPole_" .. countryId .. "_" .. tostring(spotIdx),
				Size = Vector3.new(poleHeight, 1.2, 1.2),
				CFrame = CFrame.new(flagBasePos.X, poleHeight * 0.5, flagBasePos.Z) * CFrame.Angles(0, 0, math.rad(90)),
				Shape = Enum.PartType.Cylinder,
				Color = Color3.fromRGB(220, 224, 230),
				Material = Enum.Material.Metal,
				Parent = staticWorld,
			})

			createPart({
				Name = "FlagFinial_" .. countryId .. "_" .. tostring(spotIdx),
				Size = Vector3.new(1.8, 1.8, 1.8),
				Position = Vector3.new(flagBasePos.X, poleHeight + 0.2, flagBasePos.Z),
				Shape = Enum.PartType.Ball,
				Color = Color3.fromRGB(238, 198, 72),
				Material = Enum.Material.Metal,
				Parent = staticWorld,
			})

			local flagCloth = createPart({
				Name = "FlagCloth_" .. countryId .. "_" .. tostring(spotIdx),
				Size = Vector3.new(clothW, clothH, 0.25),
				Position = Vector3.new(flagBasePos.X + clothW * 0.5 + 0.6, poleHeight - clothH * 0.5 - 0.5, flagBasePos.Z),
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
				Name = "ZoneBanner_" .. countryId .. "_" .. tostring(spotIdx),
				Size = Vector3.new(2, 2, 2),
				Position = Vector3.new(flagBasePos.X, poleHeight + 1, flagBasePos.Z),
				Transparency = 1,
				CanCollide = false,
				Parent = staticWorld,
			})

			local banner = Instance.new("BillboardGui")
			banner.Name = "CountryBanner"
			banner.Adornee = zoneSignPart
			banner.Size = UDim2.fromOffset(240, 56)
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
			bannerLabel.Text = string.upper(country.name) .. " · " .. string.upper(spot.name)
			bannerLabel.Parent = banner
		end
	end
end

local function addCylAlongDir(
	name: string,
	startPos: Vector3,
	dirUnit: Vector3,
	length: number,
	diam: number,
	color: Color3,
	material: Enum.Material,
	parentFolder: Instance
)
	local d = dirUnit.Unit
	local midPos = startPos + d * (length * 0.5)
	local cf: CFrame
	if math.abs(d.Y) > 0.95 then
		cf = CFrame.new(midPos) * CFrame.Angles(0, 0, math.rad(90))
	else
		cf = CFrame.lookAt(midPos, midPos + d) * CFrame.Angles(0, math.rad(90), 0)
	end
	createPart({
		Name = name,
		Size = Vector3.new(length, diam, diam),
		CFrame = cf,
		Shape = Enum.PartType.Cylinder,
		Color = color,
		Material = material,
		Parent = parentFolder,
	})
end

local function addFlaredHorn(
	parentFolder: Instance,
	baseName: string,
	startPos: Vector3,
	dirUnit: Vector3,
	length: number,
	mouthDiam: number,
	bodyColor: Color3,
	rimColor: Color3,
	addPlug: boolean
)
	local d = dirUnit.Unit
	local l1 = length * 0.36
	local l2 = length * 0.34
	local l3 = length * 0.30
	addCylAlongDir(baseName .. "_Throat", startPos, d, l1, mouthDiam * 0.34, rimColor, Enum.Material.Metal, parentFolder)
	addCylAlongDir(baseName .. "_Mid", startPos + d * l1, d, l2, mouthDiam * 0.66, bodyColor, Enum.Material.SmoothPlastic, parentFolder)
	addCylAlongDir(baseName .. "_Bell", startPos + d * (l1 + l2), d, l3, mouthDiam, bodyColor, Enum.Material.SmoothPlastic, parentFolder)
	addCylAlongDir(baseName .. "_Rim", startPos + d * (length - 0.12), d, 0.22, mouthDiam * 1.07, rimColor, Enum.Material.Metal, parentFolder)
	addCylAlongDir(
		baseName .. "_MouthDark",
		startPos + d * (length - 0.08),
		d,
		0.16,
		mouthDiam * 0.84,
		Color3.fromRGB(16, 20, 26),
		Enum.Material.SmoothPlastic,
		parentFolder
	)
	if addPlug then
		createPart({
			Name = baseName .. "_PhasePlug",
			Size = Vector3.new(mouthDiam * 0.32, mouthDiam * 0.32, mouthDiam * 0.32),
			Position = startPos + d * (length - mouthDiam * 0.10),
			Shape = Enum.PartType.Ball,
			Color = rimColor,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	end
end

local function addRectHorn(
	parentFolder: Instance,
	baseName: string,
	centerPos: Vector3,
	dirUnit: Vector3,
	length: number,
	mouthW: number,
	mouthH: number,
	bodyColor: Color3,
	rimColor: Color3
)
	local d = dirUnit.Unit
	local mid1 = centerPos + d * (length * 0.25)
	local mid2 = centerPos + d * (length * 0.72)
	local cf1 = CFrame.lookAt(mid1, mid1 + d)
	local cf2 = CFrame.lookAt(mid2, mid2 + d)
	local cfMouth = CFrame.lookAt(centerPos + d * length, centerPos + d * (length + 1))
	createPart({
		Name = baseName .. "_Throat",
		Size = Vector3.new(mouthW * 0.56, mouthH * 0.58, length * 0.52),
		CFrame = cf1,
		Color = bodyColor,
		Material = Enum.Material.Metal,
		Parent = parentFolder,
	})
	createPart({
		Name = baseName .. "_Flare",
		Size = Vector3.new(mouthW, mouthH, length * 0.52),
		CFrame = cf2,
		Color = bodyColor,
		Material = Enum.Material.SmoothPlastic,
		Parent = parentFolder,
	})
	createPart({
		Name = baseName .. "_Rim",
		Size = Vector3.new(mouthW + 0.25, mouthH + 0.25, 0.25),
		CFrame = cfMouth,
		Color = rimColor,
		Material = Enum.Material.Metal,
		Parent = parentFolder,
	})
	createPart({
		Name = baseName .. "_DarkGrille",
		Size = Vector3.new(mouthW * 0.84, mouthH * 0.82, 0.22),
		CFrame = CFrame.lookAt(centerPos + d * (length + 0.04), centerPos + d * (length + 1)),
		Color = Color3.fromRGB(16, 20, 26),
		Material = Enum.Material.SmoothPlastic,
		Parent = parentFolder,
	})
end

local function addConicalSkirt(
	parentFolder: Instance,
	baseName: string,
	baseCenter: Vector3,
	height: number,
	botDiam: number,
	topDiam: number,
	bodyColor: Color3,
	rimColor: Color3
)
	local steps = 3
	local stepH = height / steps
	for s = 1, steps do
		local t = (s - 1) / (steps - 1)
		local diam = botDiam + (topDiam - botDiam) * t
		local y = baseCenter.Y + (s - 0.5) * stepH
		createPart({
			Name = baseName .. "_Tier" .. tostring(s),
			Size = Vector3.new(stepH + 0.08, diam, diam),
			CFrame = CFrame.new(baseCenter.X, y, baseCenter.Z) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = if s == steps then rimColor else bodyColor,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	end
	createPart({
		Name = baseName .. "_Rim",
		Size = Vector3.new(0.22, botDiam + 0.35, botDiam + 0.35),
		CFrame = CFrame.new(baseCenter.X, baseCenter.Y + 0.1, baseCenter.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Shape = Enum.PartType.Cylinder,
		Color = rimColor,
		Material = Enum.Material.Metal,
		Parent = parentFolder,
	})
end

local function buildSirenHeadGeometry(
	visualType: string,
	rotates: boolean,
	pivotPos: Vector3,
	parentFolder: Folder,
	accentColor: Color3
)
	local fwd = Vector3.new(0, 0, -1)
	local back = Vector3.new(0, 0, 1)
	local darkCol = Color3.fromRGB(22, 26, 34)
	local steelCol = Color3.fromRGB(98, 106, 118)
	local silverCol = Color3.fromRGB(196, 204, 214)

	if visualType == "thunderbolt_1000t" then
		-- Yellow Federal Signal Thunderbolt 1000T turntable + chopper box + flared rectangular horn + splitter vane
		createPart({
			Name = "HeadTurntable",
			Size = Vector3.new(0.9, 3.6, 3.6),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 1.4, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = steelCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "HeadChopperBox",
			Size = Vector3.new(3.6, 2.8, 3.6),
			Position = pivotPos,
			Color = Color3.fromRGB(242, 196, 44),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addCylAlongDir("ThunderboltIntake", pivotPos + Vector3.new(0, 0, 1.5), back, 1.4, 2.5, darkCol, Enum.Material.Metal, parentFolder)
		addRectHorn(parentFolder, "ThunderboltHorn", pivotPos + Vector3.new(0, 0.2, -1.6), fwd, 5.2, 4.0, 3.5, Color3.fromRGB(234, 184, 34), Color3.fromRGB(190, 148, 22))
		createPart({
			Name = "ThunderboltSplitterVane",
			Size = Vector3.new(0.28, 2.8, 1.2),
			Position = pivotPos + Vector3.new(0, 0.2, -6.5),
			Color = Color3.fromRGB(234, 184, 34),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "fedsig_2001_130" then
		-- Federal Signal 2001-130 rotator gearbox + brushed stator drum + rear screen + curved white projector cone
		createPart({
			Name = "RotatorBox",
			Size = Vector3.new(2.8, 2.4, 2.8),
			Position = pivotPos - Vector3.new(0, 1.4, 0),
			Color = Color3.fromRGB(82, 88, 98),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addCylAlongDir("RotorDrum", pivotPos + Vector3.new(0, 0.5, 1.4), fwd, 3.2, 3.4, Color3.fromRGB(210, 216, 224), Enum.Material.Metal, parentFolder)
		addCylAlongDir("IntakeScreen", pivotPos + Vector3.new(0, 0.5, 1.4), back, 0.7, 2.7, darkCol, Enum.Material.Metal, parentFolder)
		addFlaredHorn(parentFolder, "ProjectorCone", pivotPos + Vector3.new(0, 0.5, -1.5), fwd, 5.2, 4.4, Color3.fromRGB(246, 248, 250), Color3.fromRGB(184, 192, 202), true)
	elseif visualType == "eows_612" then
		-- Federal Signal EOWS*612 (SiraTone): Dynapac rotator drum + tall dark-gray box + 6 vertically stacked DR-42 circular horns
		createPart({
			Name = "SiraToneRotatorDrum",
			Size = Vector3.new(1.6, 3.8, 3.8),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(66, 74, 86),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "SiraToneCabinet",
			Size = Vector3.new(3.6, 7.6, 3.0),
			Position = pivotPos + Vector3.new(0, 2.6, 0.5),
			Color = Color3.fromRGB(92, 100, 112),
			Material = Enum.Material.SmoothPlastic,
			Parent = parentFolder,
		})
		createPart({
			Name = "SiraToneRoofCap",
			Size = Vector3.new(4.0, 0.5, 3.4),
			Position = pivotPos + Vector3.new(0, 6.5, 0.5),
			Color = Color3.fromRGB(134, 142, 154),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for hIdx = 1, 6 do
			local hy = -0.35 + (hIdx - 1) * 1.18
			addFlaredHorn(
				parentFolder,
				"EOWSHorn_" .. tostring(hIdx),
				pivotPos + Vector3.new(0, hy, -0.9),
				fwd,
				2.3,
				1.38,
				Color3.fromRGB(224, 228, 234),
				steelCol,
				true
			)
		end
	elseif visualType == "aca_p50" then
		-- ACA Penetrator-50 (P-50): Heavy chain rotator + 8/12-port stator + colossal fiberglass mega-horn + conical rear motor cover
		createPart({
			Name = "P50RotatorGearbox",
			Size = Vector3.new(1.8, 4.6, 4.6),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 1.6, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(62, 68, 78),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addCylAlongDir("P50ChopperStator", pivotPos + Vector3.new(0, 0.5, 1.4), fwd, 3.2, 4.2, Color3.fromRGB(72, 80, 92), Enum.Material.Metal, parentFolder)
		addFlaredHorn(
			parentFolder,
			"P50MegaHorn",
			pivotPos + Vector3.new(0, 0.5, -1.6),
			fwd,
			6.6,
			5.8,
			Color3.fromRGB(218, 224, 232),
			Color3.fromRGB(142, 150, 162),
			true
		)
		-- Iconic rear conical fiberglass 50 HP Doerr Electric motor shroud (tapers toward +Z rear)
		addCylAlongDir("P50MotorCone1", pivotPos + Vector3.new(0, 0.5, 1.2), back, 1.6, 4.0, Color3.fromRGB(98, 106, 118), Enum.Material.Metal, parentFolder)
		addCylAlongDir("P50MotorCone2", pivotPos + Vector3.new(0, 0.5, 2.7), back, 1.5, 2.8, Color3.fromRGB(116, 124, 136), Enum.Material.Metal, parentFolder)
		addCylAlongDir("P50MotorIntake", pivotPos + Vector3.new(0, 0.5, 4.1), back, 0.7, 1.6, darkCol, Enum.Material.Metal, parentFolder)
	elseif visualType == "hor_siro_drone" then
		-- H.O.R. Siro-Drone: 3-leg cast pedestal + finned dark-green motor barrel + slotted rotor + twin conical louver hoods + 4 tie-rods + intake dome
		for l = 1, 3 do
			local ang = math.rad((l - 1) * 120)
			createPart({
				Name = "SiroLeg_" .. tostring(l),
				Size = Vector3.new(0.45, 1.8, 0.45),
				Position = pivotPos + Vector3.new(math.cos(ang) * 1.2, -1.1, math.sin(ang) * 1.2),
				Color = steelCol,
				Material = Enum.Material.Metal,
				Parent = parentFolder,
			})
		end
		createPart({
			Name = "SiroMotorBarrel",
			Size = Vector3.new(2.6, 2.6, 2.6),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(48, 88, 60),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "SiroRotorPorts",
			Size = Vector3.new(1.5, 3.0, 3.0),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = darkCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addConicalSkirt(parentFolder, "SiroLowerLouver", pivotPos + Vector3.new(0, 0.9, 0), 1.3, 6.2, 3.2, Color3.fromRGB(64, 112, 78), Color3.fromRGB(48, 86, 58))
		addConicalSkirt(parentFolder, "SiroUpperLouver", pivotPos + Vector3.new(0, 2.2, 0), 1.4, 5.8, 2.8, Color3.fromRGB(78, 128, 92), Color3.fromRGB(48, 86, 58))
		for r = 1, 4 do
			local ang = math.rad((r - 1) * 90 + 45)
			createPart({
				Name = "SiroTieRod_" .. tostring(r),
				Size = Vector3.new(0.24, 2.6, 0.24),
				Position = pivotPos + Vector3.new(math.cos(ang) * 2.1, 2.1, math.sin(ang) * 2.1),
				Color = silverCol,
				Material = Enum.Material.Metal,
				Parent = parentFolder,
			})
		end
		createPart({
			Name = "SiroIntakeCap",
			Size = Vector3.new(2.2, 1.4, 2.2),
			Position = pivotPos + Vector3.new(0, 3.9, 0),
			Shape = Enum.PartType.Ball,
			Color = steelCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "carter_4hp" then
		-- Carter Brothers 4HP Double-Ended twin WWII shrouded rotors + intake cones + rain shield
		addCylAlongDir("CarterMotorBarrel", pivotPos - Vector3.new(1.4, 0, 0), Vector3.xAxis, 2.8, 2.5, Color3.fromRGB(48, 54, 58), Enum.Material.Metal, parentFolder)
		createPart({
			Name = "CarterRotorLeft",
			Size = Vector3.new(2.4, 3.5, 3.5),
			CFrame = CFrame.new(pivotPos + Vector3.new(-2.5, 0.2, 0)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(46, 84, 54),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "CarterRotorRight",
			Size = Vector3.new(2.4, 3.5, 3.5),
			CFrame = CFrame.new(pivotPos + Vector3.new(2.5, 0.2, 0)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(46, 84, 54),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addFlaredHorn(parentFolder, "CarterHornLeft", pivotPos + Vector3.new(-3.2, 0.2, 0), Vector3.new(-1, 0, 0), 1.8, 2.6, Color3.fromRGB(38, 70, 44), steelCol, false)
		addFlaredHorn(parentFolder, "CarterHornRight", pivotPos + Vector3.new(3.2, 0.2, 0), Vector3.new(1, 0, 0), 1.8, 2.6, Color3.fromRGB(38, 70, 44), steelCol, false)
		createPart({
			Name = "CarterRainHood",
			Size = Vector3.new(8.0, 0.65, 4.0),
			Position = pivotPos + Vector3.new(0, 2.2, 0),
			Color = Color3.fromRGB(38, 70, 44),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "gents_tritone" then
		-- Gents of Leicester vertical slotted cast-iron 10/12/15-port bell housing + tiered conical weather cowl
		createPart({
			Name = "GentsStator",
			Size = Vector3.new(3.4, 3.5, 3.5),
			CFrame = CFrame.new(pivotPos) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(46, 86, 54),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "GentsPortsBand",
			Size = Vector3.new(1.1, 3.7, 3.7),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = darkCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addConicalSkirt(parentFolder, "GentsHood", pivotPos + Vector3.new(0, 1.5, 0), 1.7, 5.8, 2.4, Color3.fromRGB(56, 102, 66), Color3.fromRGB(38, 70, 44))
	elseif visualType == "toa_tc651m" then
		-- TOA TC-651M 4x flared reflex horns + solar panel frame + Yagi antenna elements
		createPart({
			Name = "HeadHub",
			Size = Vector3.new(2.2, 3.2, 2.2),
			Position = pivotPos,
			Color = Color3.fromRGB(235, 238, 242),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for i, dir in ipairs({
			Vector3.new(0, 0, -1),
			Vector3.new(0, 0, 1),
			Vector3.new(-1, 0, 0),
			Vector3.new(1, 0, 0),
		}) do
			addFlaredHorn(parentFolder, "TOAHorn_" .. tostring(i), pivotPos + dir * 1.1 + Vector3.new(0, 0.4, 0), dir, 2.7, 1.9, Color3.fromRGB(242, 244, 248), silverCol, true)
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
			Name = "YagiMast",
			Size = Vector3.new(0.25, 3.2, 0.25),
			Position = pivotPos + Vector3.new(0, 4.4, 0),
			Color = Color3.fromRGB(190, 198, 208),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "YagiCrossBeam",
			Size = Vector3.new(2.8, 0.22, 0.22),
			Position = pivotPos + Vector3.new(0, 5.2, 0),
			Color = Color3.fromRGB(210, 218, 228),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "toa_line_array" then
		-- TOA Vertical Horn Array tsunami stacked speaker column with flared waveguide horns
		createPart({
			Name = "LineArraySpine",
			Size = Vector3.new(2.0, 7.2, 2.0),
			Position = pivotPos + Vector3.new(0, 0.8, 0),
			Color = Color3.fromRGB(218, 224, 232),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for modIdx = 1, 4 do
			local hy = -1.8 + (modIdx - 1) * 1.5
			addRectHorn(parentFolder, "ArrayHorn_" .. tostring(modIdx), pivotPos + Vector3.new(0, hy, -0.7), fwd, 2.2, 3.8, 1.1, Color3.fromRGB(240, 244, 248), steelCol)
		end
	elseif visualType == "elektror_e57" then
		-- Elektror / Hörmann E57 9-port dark stator + wide conical Schutzdach + 3 struts
		createPart({
			Name = "E57Stator",
			Size = Vector3.new(2.2, 3.0, 3.0),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(92, 98, 108),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "E57PortRing",
			Size = Vector3.new(0.85, 3.2, 3.2),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = darkCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addConicalSkirt(parentFolder, "E57Schutzdach", pivotPos + Vector3.new(0, 0.5, 0), 1.9, 7.8, 2.2, Color3.fromRGB(156, 164, 174), steelCol)
	elseif visualType == "hormann_hls273" then
		-- Hörmann HLS 273 manifold + 4 radial flared square compressed-air horns with dark mouths
		createPart({
			Name = "HLSHead",
			Size = Vector3.new(2.8, 2.8, 2.8),
			Position = pivotPos,
			Shape = Enum.PartType.Ball,
			Color = Color3.fromRGB(88, 94, 104),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for i, dir in ipairs({
			Vector3.new(0, 0, -1),
			Vector3.new(0, 0, 1),
			Vector3.new(-1, 0, 0),
			Vector3.new(1, 0, 0),
		}) do
			addRectHorn(parentFolder, "HLSHorn_" .. tostring(i), pivotPos + dir * 1.2 + Vector3.new(0, 0.2, 0), dir, 2.8, 2.3, 2.3, Color3.fromRGB(206, 212, 220), steelCol)
		end
	elseif visualType == "km_europ_8port" then
		-- KM Europ 8-Port cylindrical stator + acoustic diffuser discs + conical hood
		createPart({
			Name = "KMEuropDrum",
			Size = Vector3.new(3.2, 3.6, 3.6),
			CFrame = CFrame.new(pivotPos) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(84, 92, 104),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "KM8PortBand",
			Size = Vector3.new(1.0, 3.8, 3.8),
			CFrame = CFrame.new(pivotPos) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = darkCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addConicalSkirt(parentFolder, "KMRainCap", pivotPos + Vector3.new(0, 1.5, 0), 1.6, 5.8, 2.0, Color3.fromRGB(142, 150, 162), steelCol)
	elseif visualType == "hormann_ecn2400" then
		-- Hörmann ECN 2400 SAIP 4-tier rectangular electronic horn mast
		createPart({
			Name = "ECN2400Column",
			Size = Vector3.new(2.0, 5.6, 2.0),
			Position = pivotPos + Vector3.new(0, 0.4, 0),
			Color = Color3.fromRGB(48, 84, 146),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for tier = 1, 4 do
			local hy = -1.6 + (tier - 1) * 1.35
			addRectHorn(parentFolder, "ECN2400HornL_" .. tostring(tier), pivotPos + Vector3.new(0.8, hy, 0), Vector3.new(1, 0, 0), 2.2, 2.6, 0.9, Color3.fromRGB(82, 128, 194), Color3.fromRGB(48, 84, 146))
			addRectHorn(parentFolder, "ECN2400HornR_" .. tostring(tier), pivotPos + Vector3.new(-0.8, hy, 0), Vector3.new(-1, 0, 0), 2.2, 2.6, 0.9, Color3.fromRGB(82, 128, 194), Color3.fromRGB(48, 84, 146))
		end
	elseif visualType == "hormann_ecn3000" then
		-- Hörmann ECN 3000 Pikud HaOref multi-tier rectangular horn array
		createPart({
			Name = "ECN3000Spine",
			Size = Vector3.new(2.0, 6.2, 2.0),
			Position = pivotPos + Vector3.new(0, 0.5, 0),
			Color = silverCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for tier = 1, 3 do
			local hy = -1.3 + (tier - 1) * 1.75
			addRectHorn(parentFolder, "ECN3000HornL_" .. tostring(tier), pivotPos + Vector3.new(0.8, hy, 0), Vector3.new(1, 0, 0), 2.4, 3.0, 1.2, Color3.fromRGB(236, 238, 242), steelCol)
			addRectHorn(parentFolder, "ECN3000HornR_" .. tostring(tier), pivotPos + Vector3.new(-0.8, hy, 0), Vector3.new(-1, 0, 0), 2.4, 3.0, 1.2, Color3.fromRGB(236, 238, 242), steelCol)
		end
	elseif visualType == "chrysler_air_raid" then
		-- Chrysler Air Raid Siren (V8) turntable + crimson V8 cowling + radiator grille + dual chrome stacks + 6 fanned megaphones
		createPart({
			Name = "ChryslerTurntable",
			Size = Vector3.new(1.4, 4.8, 4.8),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(64, 70, 82),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "ChryslerV8Cab",
			Size = Vector3.new(4.4, 3.2, 5.2),
			Position = pivotPos + Vector3.new(0, 0.4, 0),
			Color = Color3.fromRGB(196, 36, 36),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "ChryslerRadiatorGrille",
			Size = Vector3.new(3.2, 2.2, 0.4),
			Position = pivotPos + Vector3.new(0, 0.4, 2.6),
			Color = darkCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for sSide = -1, 1, 2 do
			createPart({
				Name = "ChryslerExhaust_" .. tostring(sSide),
				Size = Vector3.new(2.8, 0.65, 0.65),
				CFrame = CFrame.new(pivotPos + Vector3.new(sSide * 1.4, 2.6, 1.5)) * CFrame.Angles(0, 0, math.rad(90)),
				Shape = Enum.PartType.Cylinder,
				Color = Color3.fromRGB(218, 224, 232),
				Material = Enum.Material.Metal,
				Parent = parentFolder,
			})
		end
		for hIdx = -1, 1 do
			local dir = Vector3.new(hIdx * 0.28, 0.08, -1).Unit
			local hornColor = if hIdx == 0 then Color3.fromRGB(238, 186, 48) else Color3.fromRGB(212, 52, 46)
			addFlaredHorn(parentFolder, "ChryslerHorn_" .. tostring(hIdx + 2), pivotPos + Vector3.new(hIdx * 1.3, 0.7, -2.2), dir, 4.4, 2.1, hornColor, silverCol, false)
		end
	elseif visualType == "whelen_wps2908" then
		-- Whelen WPS-2908 8 stacked circular omni speaker cells + dark acoustic gaps + 4 tie-rods
		createPart({
			Name = "WhelenCore",
			Size = Vector3.new(8.2, 2.2, 2.2),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = darkCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for disc = 1, 8 do
			local col = if disc % 2 == 0 then Color3.fromRGB(238, 242, 248) else Color3.fromRGB(205, 212, 222)
			createPart({
				Name = "WhelenCell_" .. tostring(disc),
				Size = Vector3.new(0.68, 4.6, 4.6),
				CFrame = CFrame.new(pivotPos + Vector3.new(0, -2.2 + (disc - 1) * 0.95, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				Shape = Enum.PartType.Cylinder,
				Color = col,
				Material = Enum.Material.SmoothPlastic,
				Parent = parentFolder,
			})
		end
		addConicalSkirt(parentFolder, "WhelenCap", pivotPos + Vector3.new(0, 4.8, 0), 1.1, 4.8, 2.2, silverCol, steelCol)
	elseif visualType == "secomak_cs8" then
		-- Secomak CS8 slate-gray rotor + dark 8-port ring + conical weather cowl
		createPart({
			Name = "SecomakStator",
			Size = Vector3.new(2.4, 3.6, 3.6),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(64, 74, 88),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "SecomakPorts",
			Size = Vector3.new(0.9, 3.8, 3.8),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = darkCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addConicalSkirt(parentFolder, "SecomakCowl", pivotPos + Vector3.new(0, 1.0, 0), 1.8, 6.4, 2.0, Color3.fromRGB(98, 114, 132), steelCol)
	elseif visualType == "klaxon_gp12" then
		-- Klaxon GP12 crimson motor barrel + twin opposed flared trumpets with dark mouths
		createPart({
			Name = "KlaxonMotor",
			Size = Vector3.new(3.4, 2.6, 2.6),
			CFrame = CFrame.new(pivotPos),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(196, 38, 44),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addFlaredHorn(parentFolder, "KlaxonHornL", pivotPos + Vector3.new(-1.5, 0, 0), Vector3.new(-1, 0, 0), 3.4, 3.2, Color3.fromRGB(218, 48, 52), steelCol, true)
		addFlaredHorn(parentFolder, "KlaxonHornR", pivotPos + Vector3.new(1.5, 0, 0), Vector3.new(1, 0, 0), 3.4, 3.2, Color3.fromRGB(218, 48, 52), steelCol, true)
	elseif visualType == "yamaha_ms10" then
		-- Yamaha MS-10 fire-watchtower twin-intake flared horns + pagoda roof
		createPart({
			Name = "YamahaCollar",
			Size = Vector3.new(2.2, 2.8, 2.8),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 1.1, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(204, 38, 46),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "YamahaMotor",
			Size = Vector3.new(3.2, 2.4, 2.4),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 0.4, 0)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(88, 96, 108),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addFlaredHorn(parentFolder, "YamahaHornL", pivotPos + Vector3.new(-1.4, 0.4, 0), Vector3.new(-1, 0, 0), 2.4, 2.8, steelCol, darkCol, false)
		addFlaredHorn(parentFolder, "YamahaHornR", pivotPos + Vector3.new(1.4, 0.4, 0), Vector3.new(1, 0, 0), 2.4, 2.8, steelCol, darkCol, false)
		createPart({
			Name = "YamahaPagodaRoof",
			Size = Vector3.new(6.8, 1.0, 6.8),
			Position = pivotPos + Vector3.new(0, 2.5, 0),
			Color = Color3.fromRGB(46, 54, 68),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
	elseif visualType == "unipex_coastal" then
		-- UNI-PEX H-542 8-horn dual-tier coastal tsunami mast with orange trim band
		createPart({
			Name = "UnipexSpine",
			Size = Vector3.new(2.2, 7.6, 2.2),
			Position = pivotPos + Vector3.new(0, 1.0, 0),
			Color = Color3.fromRGB(240, 242, 246),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "UnipexStripe",
			Size = Vector3.new(2.6, 1.1, 2.6),
			Position = pivotPos - Vector3.new(0, 1.6, 0),
			Color = Color3.fromRGB(235, 96, 32),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for tierIdx = 1, 2 do
			local tierY = -0.6 + (tierIdx - 1) * 3.0
			for hDirIdx, dir in ipairs({
				Vector3.new(0, 0, -1),
				Vector3.new(0, 0, 1),
				Vector3.new(-1, 0, 0),
				Vector3.new(1, 0, 0),
			}) do
				addFlaredHorn(
					parentFolder,
					"UnipexHorn_" .. tostring(tierIdx) .. "_" .. tostring(hDirIdx),
					pivotPos + dir * 1.1 + Vector3.new(0, tierY, 0),
					dir,
					2.5,
					1.75,
					Color3.fromRGB(244, 246, 250),
					silverCol,
					true
				)
			end
		end
	elseif visualType == "siemens_fmsi40" then
		-- Siemens Fm Si 40 double-skirt Doppeldach motor siren
		createPart({
			Name = "SiemensStator",
			Size = Vector3.new(2.8, 3.2, 3.2),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(68, 74, 84),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "SiemensPorts",
			Size = Vector3.new(0.8, 3.4, 3.4),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = darkCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addConicalSkirt(parentFolder, "SiemensLowerRoof", pivotPos + Vector3.new(0, 0.4, 0), 1.4, 7.6, 3.2, Color3.fromRGB(92, 98, 108), steelCol)
		addConicalSkirt(parentFolder, "SiemensUpperRoof", pivotPos + Vector3.new(0, 1.9, 0), 1.4, 5.6, 2.0, Color3.fromRGB(132, 138, 148), steelCol)
	elseif visualType == "sonnenburg_ses2400" then
		-- Sonnenburg SES 2400 4-tier 16-horn MoWaS cross array
		createPart({
			Name = "SESColumn",
			Size = Vector3.new(2.2, 7.6, 2.2),
			Position = pivotPos + Vector3.new(0, 1.0, 0),
			Color = Color3.fromRGB(52, 70, 96),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for tier = 1, 4 do
			local ty = -1.8 + (tier - 1) * 1.7
			for dIdx, dir in ipairs({
				Vector3.new(0, 0, -1),
				Vector3.new(0, 0, 1),
				Vector3.new(-1, 0, 0),
				Vector3.new(1, 0, 0),
			}) do
				addRectHorn(parentFolder, "SESHorn_" .. tostring(tier) .. "_" .. tostring(dIdx), pivotPos + dir * 1.1 + Vector3.new(0, ty, 0), dir, 2.2, 1.85, 1.0, Color3.fromRGB(212, 218, 226), steelCol)
			end
		end
	elseif visualType == "motralec_km10" then
		-- KM Europ 10-Port stepped acoustic diffuser + nosecone
		createPart({
			Name = "KM10Drum",
			Size = Vector3.new(3.8, 3.8, 3.8),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(64, 88, 122),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for ring = 1, 3 do
			createPart({
				Name = "KM10Diffuser_" .. tostring(ring),
				Size = Vector3.new(0.6, 5.4, 5.4),
				CFrame = CFrame.new(pivotPos + Vector3.new(0, -1.2 + (ring - 1) * 1.4, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				Shape = Enum.PartType.Cylinder,
				Color = Color3.fromRGB(194, 204, 216),
				Material = Enum.Material.Metal,
				Parent = parentFolder,
			})
		end
		addConicalSkirt(parentFolder, "KM10Nosecone", pivotPos + Vector3.new(0, 2.0, 0), 1.4, 4.8, 1.6, steelCol, silverCol)
	elseif visualType == "kockum_tyfon" then
		-- Kockum Sonics Tyfon twin compressed-air dam horns
		createPart({
			Name = "TyfonManifold",
			Size = Vector3.new(2.8, 2.4, 2.8),
			Position = pivotPos,
			Color = Color3.fromRGB(58, 64, 74),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addFlaredHorn(parentFolder, "TyfonHornL", pivotPos + Vector3.new(-1.3, 0.2, 0), Vector3.new(-1, 0, 0), 4.0, 3.2, Color3.fromRGB(238, 152, 26), darkCol, true)
		addFlaredHorn(parentFolder, "TyfonHornR", pivotPos + Vector3.new(1.3, 0.2, 0), Vector3.new(1, 0, 0), 4.0, 3.2, Color3.fromRGB(238, 152, 26), darkCol, true)
	elseif visualType == "fedsig_modulator" then
		-- Federal Signal Modulator 6-tier wide fluted omni stack
		createPart({
			Name = "ModulatorCore",
			Size = Vector3.new(7.2, 2.4, 2.4),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 0.8, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = darkCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for pod = 1, 6 do
			local podCol = if pod % 2 == 0 then Color3.fromRGB(242, 240, 232) else Color3.fromRGB(224, 214, 194)
			createPart({
				Name = "ModulatorPod_" .. tostring(pod),
				Size = Vector3.new(0.75, 5.4, 5.4),
				CFrame = CFrame.new(pivotPos + Vector3.new(0, -1.8 + (pod - 1) * 1.15, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				Shape = Enum.PartType.Cylinder,
				Color = podCol,
				Material = Enum.Material.SmoothPlastic,
				Parent = parentFolder,
			})
		end
		addConicalSkirt(parentFolder, "ModulatorCap", pivotPos + Vector3.new(0, 4.4, 0), 1.1, 5.4, 2.0, silverCol, steelCol)
	elseif visualType == "haga_s4a_rotor" then
		-- Historic Israeli Haga S4A civil-defense dual-skirt rotor siren
		createPart({
			Name = "HagaStator",
			Size = Vector3.new(3.2, 3.6, 3.6),
			CFrame = CFrame.new(pivotPos - Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(168, 154, 122),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		createPart({
			Name = "HagaPorts",
			Size = Vector3.new(0.9, 3.8, 3.8),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = darkCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		addConicalSkirt(parentFolder, "HagaSkirt", pivotPos + Vector3.new(0, 1.0, 0), 1.8, 6.8, 2.4, Color3.fromRGB(196, 182, 148), steelCol)
	elseif visualType == "ati_hpss32" then
		-- ATI Systems HPSS32 stacked circular omni speaker discs
		createPart({
			Name = "ATICore",
			Size = Vector3.new(5.6, 2.2, 2.2),
			CFrame = CFrame.new(pivotPos + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = darkCol,
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
		for disc = 1, 4 do
			createPart({
				Name = "ATIDisc_" .. tostring(disc),
				Size = Vector3.new(0.75, 4.8, 4.8),
				CFrame = CFrame.new(pivotPos + Vector3.new(0, -1.6 + (disc - 1) * 1.35, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				Shape = Enum.PartType.Cylinder,
				Color = if disc == 3 then accentColor else Color3.fromRGB(238, 234, 224),
				Material = Enum.Material.Metal,
				Parent = parentFolder,
			})
		end
	else
		createPart({
			Name = "DefaultSirenCap",
			Size = Vector3.new(3.2, 3.2, 3.2),
			Position = pivotPos,
			Color = Color3.fromRGB(140, 148, 160),
			Material = Enum.Material.Metal,
			Parent = parentFolder,
		})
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

local function buildSingleSiren(country: any, tower: any, index: number, worldPos: Vector3, spotName: string, sirensFolder: Folder)
	local sirenId = country.id .. "_" .. tostring(index)
	local model = Instance.new("Model")
	model.Name = sirenId
	model:SetAttribute("SirenId", sirenId)
	model:SetAttribute("CountryId", country.id)
	model:SetAttribute("SpotName", spotName)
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

	-- Stepped concrete foundation + bolted DiamondPlate steel baseplate & anchor bolts
	local basePad = createPart({
		Name = "BasePad",
		Size = Vector3.new(8.4, 1.0, 8.4),
		Position = worldPos + Vector3.new(0, 0.5, 0),
		Color = Color3.fromRGB(74, 78, 86),
		Material = Enum.Material.Concrete,
		Parent = model,
	})
	createPart({
		Name = "BasePlinth",
		Size = Vector3.new(5.6, 0.8, 5.6),
		Position = worldPos + Vector3.new(0, 1.4, 0),
		Color = Color3.fromRGB(92, 98, 108),
		Material = Enum.Material.Concrete,
		Parent = model,
	})
	createPart({
		Name = "BaseFlangePlate",
		Size = Vector3.new(4.2, 0.4, 4.2),
		Position = worldPos + Vector3.new(0, 2.0, 0),
		Color = Color3.fromRGB(64, 70, 80),
		Material = Enum.Material.DiamondPlate,
		Parent = model,
	})
	for _, bx in ipairs({ -1.5, 1.5 }) do
		for _, bz in ipairs({ -1.5, 1.5 }) do
			createPart({
				Name = "AnchorBolt",
				Size = Vector3.new(0.42, 0.65, 0.42),
				Position = worldPos + Vector3.new(bx, 2.25, bz),
				Color = Color3.fromRGB(204, 212, 222),
				Material = Enum.Material.Metal,
				Parent = model,
			})
		end
	end

	-- NEMA 4X Control Cabinet with rain hood, door seam, latch & warning placard
	local controlBox = createPart({
		Name = "ControlBox",
		Size = Vector3.new(2.6, 4.2, 1.8),
		Position = worldPos + Vector3.new(0, 3.6, 2.2),
		Color = Color3.fromRGB(92, 98, 108),
		Material = Enum.Material.Metal,
		Parent = model,
	})
	createPart({
		Name = "ControlBoxHood",
		Size = Vector3.new(2.9, 0.35, 2.1),
		Position = worldPos + Vector3.new(0, 5.8, 2.2),
		Color = Color3.fromRGB(70, 76, 86),
		Material = Enum.Material.Metal,
		Parent = model,
	})
	createPart({
		Name = "ControlDoorBezel",
		Size = Vector3.new(2.0, 3.2, 0.16),
		Position = worldPos + Vector3.new(0, 3.6, 3.12),
		Color = Color3.fromRGB(48, 54, 62),
		Material = Enum.Material.Metal,
		Parent = model,
	})
	createPart({
		Name = "HighVoltagePlacard",
		Size = Vector3.new(1.1, 0.6, 0.18),
		Position = worldPos + Vector3.new(0, 4.5, 3.16),
		Color = Color3.fromRGB(240, 192, 32),
		Material = Enum.Material.SmoothPlastic,
		Parent = model,
	})

	-- Rigid electrical conduit up the mast + alternating climbing rungs
	createPart({
		Name = "ConduitPipe",
		Size = Vector3.new(19.5, 0.32, 0.32),
		CFrame = CFrame.new(worldPos + Vector3.new(-0.95, 13.0, 0.6)) * CFrame.Angles(0, 0, math.rad(90)),
		Shape = Enum.PartType.Cylinder,
		Color = Color3.fromRGB(162, 170, 182),
		Material = Enum.Material.Metal,
		Parent = model,
	})
	for rung = 1, 5 do
		local sideSign = if rung % 2 == 0 then 1 else -1
		createPart({
			Name = "ClimbRung_" .. tostring(rung),
			Size = Vector3.new(1.1, 0.24, 0.24),
			Position = worldPos + Vector3.new(sideSign * 1.15, 6.2 + rung * 2.8, 0),
			Color = Color3.fromRGB(168, 176, 186),
			Material = Enum.Material.Metal,
			Parent = model,
		})
	end

	-- Model-specific ground & mid-pole hardware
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
	elseif tower.visualType == "aca_p50" then
		-- 50 HP 3-phase motor starter cabinet + dual power conduits
		createPart({
			Name = "P50StarterCabinet",
			Size = Vector3.new(3.4, 4.6, 2.6),
			Position = worldPos + Vector3.new(3.3, 3.3, 0),
			Color = Color3.fromRGB(152, 160, 172),
			Material = Enum.Material.Metal,
			Parent = model,
		})
		createPart({
			Name = "P50PowerConduit",
			Size = Vector3.new(21, 0.45, 0.45),
			CFrame = CFrame.new(worldPos + Vector3.new(1.5, 12.2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
			Shape = Enum.PartType.Cylinder,
			Color = Color3.fromRGB(132, 140, 152),
			Material = Enum.Material.Metal,
			Parent = model,
		})
	elseif tower.visualType == "eows_612" then
		-- Twin pole-mounted SiraTone battery/amplifier NEMA enclosures
		createPart({
			Name = "SiraToneAmpBoxL",
			Size = Vector3.new(1.5, 3.0, 1.8),
			Position = worldPos + Vector3.new(-1.5, 9.2, 0),
			Color = Color3.fromRGB(184, 192, 204),
			Material = Enum.Material.Metal,
			Parent = model,
		})
		createPart({
			Name = "SiraToneAmpBoxR",
			Size = Vector3.new(1.5, 3.0, 1.8),
			Position = worldPos + Vector3.new(1.5, 9.2, 0),
			Color = Color3.fromRGB(184, 192, 204),
			Material = Enum.Material.Metal,
			Parent = model,
		})
	elseif tower.visualType == "hor_siro_drone" then
		-- Vintage NYC Civil Defense cast-iron dark-green pole switchbox
		createPart({
			Name = "NYCCivilDefenseBox",
			Size = Vector3.new(2.0, 2.6, 1.6),
			Position = worldPos + Vector3.new(1.8, 9.4, 0),
			Color = Color3.fromRGB(48, 88, 60),
			Material = Enum.Material.Metal,
			Parent = model,
		})
	elseif tower.visualType == "chrysler_air_raid" then
		createPart({
			Name = "V8GeneratorBox",
			Size = Vector3.new(3.6, 4.0, 3.0),
			Position = worldPos + Vector3.new(3.2, 3.1, 0),
			Color = Color3.fromRGB(196, 36, 36),
			Material = Enum.Material.Metal,
			Parent = model,
		})
	elseif tower.visualType == "hormann_hls273" or tower.visualType == "kockum_tyfon" then
		local tankColor = if tower.visualType == "kockum_tyfon" then Color3.fromRGB(238, 152, 26) else Color3.fromRGB(108, 114, 124)
		createPart({
			Name = "CompressedAirTank",
			Size = Vector3.new(3.4, 3.6, 4.2),
			Position = worldPos + Vector3.new(-3.1, 2.8, 0),
			Color = tankColor,
			Material = Enum.Material.Metal,
			Parent = model,
		})
		if tower.visualType == "kockum_tyfon" then
			createPart({
				Name = "AirFeedPipe",
				Size = Vector3.new(22, 0.45, 0.45),
				CFrame = CFrame.new(worldPos + Vector3.new(-1.4, 12, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				Shape = Enum.PartType.Cylinder,
				Color = tankColor,
				Material = Enum.Material.Metal,
				Parent = model,
			})
		end
	elseif tower.visualType == "sonnenburg_ses2400" then
		createPart({
			Name = "MoWaSCabinet",
			Size = Vector3.new(2.8, 4.2, 2.2),
			Position = worldPos + Vector3.new(2.9, 3.2, 0),
			Color = Color3.fromRGB(192, 198, 208),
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
	elseif tower.visualType == "whelen_wps2908" then
		createPart({
			Name = "WhelenControllerBox",
			Size = Vector3.new(2.2, 3.2, 2.0),
			Position = worldPos + Vector3.new(2.0, 9.0, 0),
			Color = Color3.fromRGB(214, 218, 224),
			Material = Enum.Material.Metal,
			Parent = model,
		})
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "SirenTogglePrompt"
	prompt.ActionText = "Activate / Silence Siren"
	prompt.ObjectText = tower.modelName .. " (" .. country.code .. " · " .. spotName .. ")"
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
	createPart({
		Name = "PoleTopFlange",
		Size = Vector3.new(0.6, 2.8, 2.8),
		CFrame = CFrame.new(worldPos + Vector3.new(0, 22.8, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Shape = Enum.PartType.Cylinder,
		Color = Color3.fromRGB(76, 84, 96),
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

	local beaconOffsetY = 4.2
	if tower.visualType == "eows_612" then
		beaconOffsetY = 7.4
	elseif tower.visualType == "whelen_wps2908"
		or tower.visualType == "unipex_coastal"
		or tower.visualType == "sonnenburg_ses2400"
		or tower.visualType == "fedsig_modulator"
		or tower.visualType == "toa_line_array"
		or tower.visualType == "ati_hpss32" then
		beaconOffsetY = 5.6
	elseif tower.visualType == "aca_p50" or tower.visualType == "hor_siro_drone" then
		beaconOffsetY = 5.0
	end
	createPart({
		Name = "BeaconStem",
		Size = Vector3.new(1.4, 0.35, 0.35),
		CFrame = CFrame.new(pivotPos + Vector3.new(0, beaconOffsetY - 0.8, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Shape = Enum.PartType.Cylinder,
		Color = Color3.fromRGB(168, 176, 188),
		Material = Enum.Material.Metal,
		Parent = model,
	})
	local beacon = createPart({
		Name = "Beacon",
		Size = Vector3.new(1.8, 1.8, 1.8),
		Position = pivotPos + Vector3.new(0, beaconOffsetY, 0),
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
	billboard.StudsOffset = Vector3.new(0, 7.6, 0)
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

local function buildOutpostProps(countryId: string, center: Vector3, destFolder: Folder, spotIdx: number)
	if countryId == "USA" then
		if spotIdx >= 3 then
			addDestructibleProp("USA_Spot3Substation", Vector3.new(11, 7, 8), center + Vector3.new(-24, 3.5, 20), Color3.fromRGB(168, 176, 188), Enum.Material.Concrete, destFolder)
			addDestructibleProp("USA_Spot3Bunker", Vector3.new(10, 6, 9), center + Vector3.new(24, 3.0, 20), Color3.fromRGB(196, 186, 168), Enum.Material.Brick, destFolder)
			addDestructibleProp("USA_Spot3Oak", Vector3.new(6, 10, 6), center + Vector3.new(18, 5, -26), Color3.fromRGB(54, 114, 58), Enum.Material.Grass, destFolder, Enum.PartType.Ball)
		else
			addDestructibleProp("USA_OutpostSilo", Vector3.new(7, 14, 7), center + Vector3.new(-22, 7, 20), Color3.fromRGB(196, 202, 212), Enum.Material.Metal, destFolder, Enum.PartType.Cylinder)
			addDestructibleProp("USA_OutpostShed", Vector3.new(11, 7, 9), center + Vector3.new(22, 3.5, -20), Color3.fromRGB(172, 48, 44), Enum.Material.WoodPlanks, destFolder)
			addDestructibleProp("USA_OutpostTree", Vector3.new(6, 10, 6), center + Vector3.new(0, 5, 28), Color3.fromRGB(52, 110, 56), Enum.Material.Grass, destFolder, Enum.PartType.Ball)
		end
	elseif countryId == "UK" then
		addDestructibleProp("UK_OutpostPub", Vector3.new(12, 8, 9), center + Vector3.new(-20, 4, -20), Color3.fromRGB(148, 86, 70), Enum.Material.Brick, destFolder)
		addDestructibleProp("UK_OutpostRoof", Vector3.new(13, 2.4, 10), center + Vector3.new(-20, 9.2, -20), Color3.fromRGB(56, 62, 68), Enum.Material.Slate, destFolder)
		addDestructibleProp("UK_OutpostOak", Vector3.new(7, 9, 7), center + Vector3.new(18, 4.5, 22), Color3.fromRGB(56, 108, 60), Enum.Material.Grass, destFolder, Enum.PartType.Ball)
	elseif countryId == "JPN" then
		addDestructibleProp("JPN_OutpostStation", Vector3.new(12, 8, 9), center + Vector3.new(-22, 4, 20), Color3.fromRGB(224, 226, 232), Enum.Material.Concrete, destFolder)
		addDestructibleProp("JPN_OutpostRoof", Vector3.new(13, 2.2, 10), center + Vector3.new(-22, 9.1, 20), Color3.fromRGB(48, 62, 84), Enum.Material.Slate, destFolder)
		addDestructibleProp("JPN_OutpostSakura", Vector3.new(8, 7, 8), center + Vector3.new(22, 6, -20), Color3.fromRGB(246, 174, 200), Enum.Material.Grass, destFolder, Enum.PartType.Ball)
	elseif countryId == "DEU" then
		addDestructibleProp("DEU_OutpostMill", Vector3.new(11, 10, 10), center + Vector3.new(-20, 5, -20), Color3.fromRGB(226, 218, 200), Enum.Material.Plaster, destFolder)
		addDestructibleProp("DEU_OutpostPine1", Vector3.new(5, 12, 5), center + Vector3.new(20, 6, 22), Color3.fromRGB(44, 88, 52), Enum.Material.Grass, destFolder)
		addDestructibleProp("DEU_OutpostPine2", Vector3.new(5, 10, 5), center + Vector3.new(0, 5, 28), Color3.fromRGB(38, 78, 46), Enum.Material.Grass, destFolder)
	elseif countryId == "FRA" then
		addDestructibleProp("FRA_OutpostDamWall", Vector3.new(15, 9, 7), center + Vector3.new(-20, 4.5, 22), Color3.fromRGB(168, 174, 182), Enum.Material.Concrete, destFolder)
		addDestructibleProp("FRA_OutpostHouse", Vector3.new(10, 7, 9), center + Vector3.new(22, 3.5, -20), Color3.fromRGB(232, 220, 198), Enum.Material.Limestone, destFolder)
		addDestructibleProp("FRA_OutpostTree", Vector3.new(4, 13, 4), center + Vector3.new(0, 6.5, 28), Color3.fromRGB(54, 100, 64), Enum.Material.Grass, destFolder)
	else
		addDestructibleProp("ISR_OutpostBunker", Vector3.new(13, 7, 10), center + Vector3.new(-20, 3.5, -20), Color3.fromRGB(218, 198, 158), Enum.Material.Sandstone, destFolder)
		addDestructibleProp("ISR_OutpostTower", Vector3.new(8, 12, 8), center + Vector3.new(20, 6, 22), Color3.fromRGB(224, 204, 166), Enum.Material.Sandstone, destFolder)
		addDestructibleProp("ISR_OutpostPalm", Vector3.new(7, 4, 7), center + Vector3.new(0, 9, 28), Color3.fromRGB(82, 138, 66), Enum.Material.Grass, destFolder, Enum.PartType.Ball)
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
			local spotIdx = tower.spotIndex or 1
			local spot = country.spots[spotIdx]
			buildSingleSiren(country, tower, idx, spot.center + tower.offset, spot.name, sirensFolder)
		end
		buildCountryProps(countryId, country.spots[1].center, destFolder)
		for spotIdx = 2, #country.spots do
			buildOutpostProps(countryId, country.spots[spotIdx].center, destFolder, spotIdx)
		end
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
		message = player.DisplayName .. " restored all " .. tostring(SirenConfig.getTotalSirenCount()) .. " country sirens and landmarks.",
		color = Color3.fromRGB(64, 196, 128),
	})
end)
