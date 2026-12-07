--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local SirenConfig = require(ReplicatedStorage:WaitForChild("SirenConfig"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local sirenCommandRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.SirenCommand) :: RemoteEvent
local sirenStateSyncRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.SirenStateSync) :: RemoteEvent
local toggleTornadoRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.ToggleTornado) :: RemoteEvent
local tornadoSurgeRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.TornadoSurge) :: RemoteEvent
local tornadoStateSyncRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.TornadoStateSync) :: RemoteEvent
local worldRebuildRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.WorldRebuild) :: RemoteEvent
local alertBroadcastRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.AlertBroadcast) :: RemoteEvent
local teleportRemote = remotesFolder:WaitForChild(SirenConfig.REMOTES.TeleportCountry) :: RemoteEvent

local sirenStates: { [string]: any } = {}
local tornadoState = {
	active = false,
	surging = false,
	score = 0,
	sirensDestroyed = 0,
	efIndex = 1,
	rating = "EF1",
}
local dispatchVisible = false
local isSurgingHeld = false

-- Build UI
local existingGui = playerGui:FindFirstChild("WorldSirenHud")
if existingGui then
	existingGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "WorldSirenHud"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

local function addCorner(parent: GuiObject, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function addStroke(parent: GuiObject, color: Color3, thickness: number)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
end

-- Top Status Bar
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(0, 680, 0, 56)
topBar.Position = UDim2.new(0.5, -340, 0, 12)
topBar.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
topBar.BackgroundTransparency = 0.12
topBar.BorderSizePixel = 0
topBar.Parent = gui
addCorner(topBar, 10)
addStroke(topBar, Color3.fromRGB(58, 68, 86), 1.5)

local topLayout = Instance.new("UIListLayout")
topLayout.FillDirection = Enum.FillDirection.Horizontal
topLayout.HorizontalAlignment = Enum.HorizontalAlignment.SpaceEvenly
topLayout.VerticalAlignment = Enum.VerticalAlignment.Center
topLayout.Padding = UDim.new(0, 8)
topLayout.Parent = topBar

local function makeMetricChip(name: string, labelText: string, valueText: string, accent: Color3): TextLabel
	local box = Instance.new("Frame")
	box.Name = name
	box.Size = UDim2.new(0, 155, 0, 42)
	box.BackgroundColor3 = Color3.fromRGB(24, 30, 42)
	box.BorderSizePixel = 0
	box.Parent = topBar
	addCorner(box, 8)

	local caption = Instance.new("TextLabel")
	caption.Size = UDim2.new(1, -10, 0, 16)
	caption.Position = UDim2.fromOffset(6, 3)
	caption.BackgroundTransparency = 1
	caption.TextXAlignment = Enum.TextXAlignment.Left
	caption.Font = Enum.Font.GothamSemibold
	caption.TextSize = 11
	caption.TextColor3 = Color3.fromRGB(152, 164, 184)
	caption.Text = labelText
	caption.Parent = box

	local val = Instance.new("TextLabel")
	val.Name = "Value"
	val.Size = UDim2.new(1, -10, 0, 20)
	val.Position = UDim2.fromOffset(6, 19)
	val.BackgroundTransparency = 1
	val.TextXAlignment = Enum.TextXAlignment.Left
	val.Font = Enum.Font.GothamBold
	val.TextSize = 15
	val.TextColor3 = accent
	val.Text = valueText
	val.Parent = box

	return val
end

local totalWorldSirens = SirenConfig.getTotalSirenCount()
local totalWorldSpots = SirenConfig.getTotalSpotCount()

local intactValue = makeMetricChip("IntactChip", "INTACT SIRENS", tostring(totalWorldSirens) .. " / " .. tostring(totalWorldSirens), Color3.fromRGB(240, 245, 255))
local activeValue = makeMetricChip("ActiveChip", "SOUNDING NOW", "0 ACTIVE", Color3.fromRGB(255, 190, 62))
local formValue = makeMetricChip("FormChip", "PLAYER FORM", "OPERATOR", Color3.fromRGB(115, 210, 255))
local scoreValue = makeMetricChip("ScoreChip", "STORM SCORE", "0 PTS", Color3.fromRGB(110, 224, 148))

-- Emergency Alert Toast
local alertBanner = Instance.new("Frame")
alertBanner.Name = "AlertBanner"
alertBanner.Size = UDim2.new(0, 520, 0, 54)
alertBanner.Position = UDim2.new(0.5, -260, 0, 76)
alertBanner.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
alertBanner.BackgroundTransparency = 0.08
alertBanner.Visible = false
alertBanner.Parent = gui
addCorner(alertBanner, 8)
addStroke(alertBanner, Color3.fromRGB(245, 165, 55), 2)

local alertTitle = Instance.new("TextLabel")
alertTitle.Size = UDim2.new(1, -16, 0, 20)
alertTitle.Position = UDim2.fromOffset(8, 4)
alertTitle.BackgroundTransparency = 1
alertTitle.Font = Enum.Font.GothamBold
alertTitle.TextSize = 14
alertTitle.TextColor3 = Color3.fromRGB(255, 196, 68)
alertTitle.TextXAlignment = Enum.TextXAlignment.Left
alertTitle.Text = "EMERGENCY BROADCAST"
alertTitle.Parent = alertBanner

local alertMsg = Instance.new("TextLabel")
alertMsg.Size = UDim2.new(1, -16, 0, 24)
alertMsg.Position = UDim2.fromOffset(8, 24)
alertMsg.BackgroundTransparency = 1
alertMsg.Font = Enum.Font.Gotham
alertMsg.TextSize = 13
alertMsg.TextColor3 = Color3.fromRGB(232, 238, 248)
alertMsg.TextXAlignment = Enum.TextXAlignment.Left
alertMsg.TextTruncate = Enum.TextTruncate.AtEnd
alertMsg.Text = ""
alertMsg.Parent = alertBanner

-- Bottom Action Dock
local bottomDock = Instance.new("Frame")
bottomDock.Name = "BottomDock"
bottomDock.Size = UDim2.new(0, 620, 0, 58)
bottomDock.Position = UDim2.new(0.5, -310, 1, -72)
bottomDock.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
bottomDock.BackgroundTransparency = 0.1
bottomDock.BorderSizePixel = 0
bottomDock.Parent = gui
addCorner(bottomDock, 12)
addStroke(bottomDock, Color3.fromRGB(58, 68, 86), 1.5)

local dockLayout = Instance.new("UIListLayout")
dockLayout.FillDirection = Enum.FillDirection.Horizontal
dockLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
dockLayout.VerticalAlignment = Enum.VerticalAlignment.Center
dockLayout.Padding = UDim.new(0, 10)
dockLayout.Parent = bottomDock

local function makeDockButton(name: string, text: string, bg: Color3, width: number): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.fromOffset(width, 40)
	btn.BackgroundColor3 = bg
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(250, 252, 255)
	btn.AutoButtonColor = true
	btn.Text = text
	btn.Parent = bottomDock
	addCorner(btn, 8)
	return btn
end

local tornadoBtn = makeDockButton("TornadoBtn", "BECOME TORNADO [T]", Color3.fromRGB(205, 86, 38), 178)
local surgeBtn = makeDockButton("SurgeBtn", "VORTEX SURGE [Shift]", Color3.fromRGB(224, 146, 36), 156)
surgeBtn.Visible = false
local dispatchBtn = makeDockButton("DispatchBtn", "COUNTRY SIRENS [M]", Color3.fromRGB(40, 110, 198), 164)
local rebuildBtn = makeDockButton("RebuildBtn", "REBUILD WORLD", Color3.fromRGB(52, 134, 96), 132)

-- Global Siren Dispatch Panel
local dispatchPanel = Instance.new("Frame")
dispatchPanel.Name = "DispatchPanel"
dispatchPanel.Size = UDim2.new(0, 660, 0, 490)
dispatchPanel.Position = UDim2.new(0.5, -330, 0.5, -245)
dispatchPanel.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
dispatchPanel.BackgroundTransparency = 0.04
dispatchPanel.Visible = false
dispatchPanel.Parent = gui
addCorner(dispatchPanel, 12)
addStroke(dispatchPanel, Color3.fromRGB(68, 84, 110), 2)

local panelHeader = Instance.new("Frame")
panelHeader.Size = UDim2.new(1, 0, 0, 48)
panelHeader.BackgroundColor3 = Color3.fromRGB(24, 30, 42)
panelHeader.BorderSizePixel = 0
panelHeader.Parent = dispatchPanel
addCorner(panelHeader, 12)

local panelTitle = Instance.new("TextLabel")
panelTitle.Size = UDim2.new(1, -90, 1, 0)
panelTitle.Position = UDim2.fromOffset(16, 0)
panelTitle.BackgroundTransparency = 1
panelTitle.Font = Enum.Font.GothamBold
panelTitle.TextSize = 16
panelTitle.TextColor3 = Color3.fromRGB(240, 245, 255)
panelTitle.TextXAlignment = Enum.TextXAlignment.Left
panelTitle.Text = "GLOBAL SIREN DISPATCH CONSOLE ("
	.. tostring(totalWorldSirens)
	.. " SIRENS / "
	.. tostring(totalWorldSpots)
	.. " SPOTS)"
panelTitle.Parent = panelHeader

local closePanelBtn = Instance.new("TextButton")
closePanelBtn.Size = UDim2.fromOffset(68, 30)
closePanelBtn.Position = UDim2.new(1, -80, 0.5, -15)
closePanelBtn.BackgroundColor3 = Color3.fromRGB(68, 76, 92)
closePanelBtn.Font = Enum.Font.GothamBold
closePanelBtn.TextSize = 12
closePanelBtn.TextColor3 = Color3.fromRGB(245, 248, 255)
closePanelBtn.Text = "CLOSE"
closePanelBtn.Parent = panelHeader
addCorner(closePanelBtn, 6)

local countryScroll = Instance.new("ScrollingFrame")
countryScroll.Size = UDim2.new(1, -24, 1, -118)
countryScroll.Position = UDim2.fromOffset(12, 56)
countryScroll.BackgroundTransparency = 1
countryScroll.BorderSizePixel = 0
countryScroll.ScrollBarThickness = 6
countryScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
countryScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
countryScroll.Parent = dispatchPanel

local scrollLayout = Instance.new("UIListLayout")
scrollLayout.Padding = UDim.new(0, 8)
scrollLayout.Parent = countryScroll

type CountryRowRefs = {
	statusLabel: TextLabel,
	toggleBtn: TextButton,
	modeBtn: TextButton,
	towerBtns: { TextButton },
}
local countryRows: { [string]: CountryRowRefs } = {}

for _, countryId in ipairs(SirenConfig.COUNTRY_ORDER) do
	local country = SirenConfig.COUNTRIES[countryId]
	local countryTotal = #country.towers
	local numSpots = if country.spots then #country.spots else 1
	local towerRowCount = math.max(1, math.ceil(countryTotal / 4))
	local towersHeight = towerRowCount * 28 + (towerRowCount - 1) * 6

	local goBtnWidth = if numSpots >= 3 then 38 else 46
	local goGap = 4
	local goGroupWidth = numSpots * goBtnWidth + math.max(0, numSpots - 1) * goGap
	local rightPadding = 8
	local modeBtnWidth = if numSpots >= 3 then 92 else 104
	local toggleBtnWidth = if numSpots >= 3 then 82 else 90
	local rightTotalWidth = goGroupWidth + 6 + modeBtnWidth + 6 + toggleBtnWidth + rightPadding
	local textCutWidth = 54 + rightTotalWidth + 8

	local row = Instance.new("Frame")
	row.Name = "Row_" .. countryId
	row.Size = UDim2.new(1, -8, 0, 68 + towersHeight + 8)
	row.BackgroundColor3 = Color3.fromRGB(24, 30, 42)
	row.BorderSizePixel = 0
	row.Parent = countryScroll
	addCorner(row, 8)
	addStroke(row, Color3.fromRGB(50, 60, 78), 1)

	-- Authentic 3:2 national flag icon
	local flagFrame = Instance.new("Frame")
	flagFrame.Name = "FlagIcon"
	flagFrame.Size = UDim2.fromOffset(36, 24)
	flagFrame.Position = UDim2.fromOffset(10, 20)
	flagFrame.BorderSizePixel = 0
	flagFrame.Parent = row
	SirenConfig.populateFlagGui(countryId, flagFrame, false)
	addStroke(flagFrame, Color3.fromRGB(70, 82, 102), 1)

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(1, -textCutWidth, 0, 20)
	nameLbl.Position = UDim2.fromOffset(54, 6)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Font = Enum.Font.GothamBold
	nameLbl.TextSize = 14
	nameLbl.TextColor3 = Color3.fromRGB(240, 245, 255)
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	nameLbl.Text = country.name .. " (" .. country.code .. ")"
	nameLbl.Parent = row

	local modelLbl = Instance.new("TextLabel")
	modelLbl.Size = UDim2.new(1, -textCutWidth, 0, 16)
	modelLbl.Position = UDim2.fromOffset(54, 26)
	modelLbl.BackgroundTransparency = 1
	modelLbl.Font = Enum.Font.Gotham
	modelLbl.TextSize = 11
	modelLbl.TextColor3 = Color3.fromRGB(160, 174, 195)
	modelLbl.TextXAlignment = Enum.TextXAlignment.Left
	modelLbl.TextTruncate = Enum.TextTruncate.AtEnd
	modelLbl.Text = country.sirenModel
	modelLbl.Parent = row

	local statusLbl = Instance.new("TextLabel")
	statusLbl.Size = UDim2.new(1, -textCutWidth, 0, 16)
	statusLbl.Position = UDim2.fromOffset(54, 44)
	statusLbl.BackgroundTransparency = 1
	statusLbl.Font = Enum.Font.GothamSemibold
	statusLbl.TextSize = 11
	statusLbl.TextColor3 = Color3.fromRGB(130, 195, 145)
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left
	statusLbl.Text = tostring(countryTotal) .. "/" .. tostring(countryTotal) .. " INTACT - STANDBY"
	statusLbl.Parent = row

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Size = UDim2.fromOffset(toggleBtnWidth, 36)
	toggleBtn.Position = UDim2.new(1, -(goGroupWidth + 6 + modeBtnWidth + 6 + toggleBtnWidth + rightPadding), 0, 14)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(205, 82, 42)
	toggleBtn.Font = Enum.Font.GothamBold
	toggleBtn.TextSize = 12
	toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	toggleBtn.Text = "ACTIVATE"
	toggleBtn.Parent = row
	addCorner(toggleBtn, 6)

	local modeBtn = Instance.new("TextButton")
	modeBtn.Size = UDim2.fromOffset(modeBtnWidth, 36)
	modeBtn.Position = UDim2.new(1, -(goGroupWidth + 6 + modeBtnWidth + rightPadding), 0, 14)
	modeBtn.BackgroundColor3 = Color3.fromRGB(52, 62, 82)
	modeBtn.Font = Enum.Font.GothamSemibold
	modeBtn.TextSize = 11
	modeBtn.TextColor3 = Color3.fromRGB(230, 238, 250)
	modeBtn.Text = country.defaultMode
	modeBtn.Parent = row
	addCorner(modeBtn, 6)

	for sIdx = 1, numSpots do
		local offsetFromRight = rightPadding + (numSpots - sIdx) * (goBtnWidth + goGap) + goBtnWidth
		local goBtn = Instance.new("TextButton")
		goBtn.Name = "GoBtn_" .. tostring(sIdx)
		goBtn.Size = UDim2.fromOffset(goBtnWidth, 36)
		goBtn.Position = UDim2.new(1, -offsetFromRight, 0, 14)
		goBtn.BackgroundColor3 = Color3.fromRGB(38 + sIdx * 6, 102 + sIdx * 10, 178 + sIdx * 10)
		goBtn.Font = Enum.Font.GothamBold
		goBtn.TextSize = if numSpots >= 3 then 10 else 11
		goBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		goBtn.Text = "GO " .. tostring(sIdx)
		goBtn.Parent = row
		addCorner(goBtn, 6)

		goBtn.Activated:Connect(function()
			teleportRemote:FireServer(countryId .. ":" .. tostring(sIdx))
		end)
	end

	-- Individual siren toggle buttons (#1–#N) in a clean 4-column grid
	local towersRow = Instance.new("Frame")
	towersRow.Name = "TowersRow"
	towersRow.Size = UDim2.new(1, -20, 0, towersHeight)
	towersRow.Position = UDim2.fromOffset(10, 68)
	towersRow.BackgroundTransparency = 1
	towersRow.Parent = row

	local towersGrid = Instance.new("UIGridLayout")
	towersGrid.CellSize = UDim2.new(0.25, -5, 0, 28)
	towersGrid.CellPadding = UDim2.fromOffset(6, 6)
	towersGrid.SortOrder = Enum.SortOrder.LayoutOrder
	towersGrid.Parent = towersRow

	local towerBtns: { TextButton } = {}
	for idx, tower in ipairs(country.towers) do
		local tBtn = Instance.new("TextButton")
		tBtn.Name = "TowerBtn_" .. tostring(idx)
		tBtn.LayoutOrder = idx
		tBtn.BackgroundColor3 = Color3.fromRGB(34, 42, 58)
		tBtn.Font = Enum.Font.GothamSemibold
		tBtn.TextSize = 10
		tBtn.TextColor3 = Color3.fromRGB(224, 232, 245)
		tBtn.TextTruncate = Enum.TextTruncate.AtEnd
		tBtn.Text = "#" .. tostring(idx) .. " " .. tower.shortName
		tBtn.Parent = towersRow
		addCorner(tBtn, 5)
		addStroke(tBtn, Color3.fromRGB(58, 70, 92), 1)

		local sirenId = countryId .. "_" .. tostring(idx)
		tBtn.Activated:Connect(function()
			sirenCommandRemote:FireServer("toggle_siren", sirenId)
		end)
		table.insert(towerBtns, tBtn)
	end

	toggleBtn.Activated:Connect(function()
		sirenCommandRemote:FireServer("toggle_country", countryId)
	end)
	modeBtn.Activated:Connect(function()
		sirenCommandRemote:FireServer("set_mode", { countryId = countryId })
	end)

	countryRows[countryId] = {
		statusLabel = statusLbl,
		toggleBtn = toggleBtn,
		modeBtn = modeBtn,
		towerBtns = towerBtns,
	}
end

-- Panel Footer
local panelFooter = Instance.new("Frame")
panelFooter.Size = UDim2.new(1, -24, 0, 48)
panelFooter.Position = UDim2.new(0, 12, 1, -54)
panelFooter.BackgroundTransparency = 1
panelFooter.Parent = dispatchPanel

local footerLayout = Instance.new("UIListLayout")
footerLayout.FillDirection = Enum.FillDirection.Horizontal
footerLayout.HorizontalAlignment = Enum.HorizontalAlignment.SpaceBetween
footerLayout.VerticalAlignment = Enum.VerticalAlignment.Center
footerLayout.Parent = panelFooter

local function makeFooterBtn(text: string, bg: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(196, 38)
	b.BackgroundColor3 = bg
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Text = text
	b.Parent = panelFooter
	addCorner(b, 8)
	return b
end

local activateAllBtn = makeFooterBtn("ACTIVATE ALL SIRENS", Color3.fromRGB(206, 56, 48))
local silenceAllBtn = makeFooterBtn("SILENCE ALL", Color3.fromRGB(64, 74, 92))
local rebuildAllBtn = makeFooterBtn("REBUILD WORLD", Color3.fromRGB(48, 140, 98))

-- Victory Overlay
local victoryOverlay = Instance.new("Frame")
victoryOverlay.Name = "VictoryOverlay"
victoryOverlay.Size = UDim2.fromOffset(420, 220)
victoryOverlay.Position = UDim2.new(0.5, -210, 0.5, -110)
victoryOverlay.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
victoryOverlay.Visible = false
victoryOverlay.Parent = gui
addCorner(victoryOverlay, 14)
addStroke(victoryOverlay, Color3.fromRGB(250, 198, 56), 2.5)

local vicTitle = Instance.new("TextLabel")
vicTitle.Size = UDim2.new(1, -24, 0, 40)
vicTitle.Position = UDim2.fromOffset(12, 18)
vicTitle.BackgroundTransparency = 1
vicTitle.Font = Enum.Font.GothamBold
vicTitle.TextSize = 22
vicTitle.TextColor3 = Color3.fromRGB(250, 204, 64)
vicTitle.Text = "GLOBAL SILENCE ACHIEVED!"
vicTitle.Parent = victoryOverlay

local vicBody = Instance.new("TextLabel")
vicBody.Size = UDim2.new(1, -32, 0, 74)
vicBody.Position = UDim2.fromOffset(16, 62)
vicBody.BackgroundTransparency = 1
vicBody.Font = Enum.Font.Gotham
vicBody.TextSize = 14
vicBody.TextWrapped = true
vicBody.TextColor3 = Color3.fromRGB(220, 228, 242)
vicBody.Text = "All "
	.. tostring(totalWorldSirens)
	.. " country sirens have been demolished by tornado fury. Rebuild the world to trigger another global alarm storm."
vicBody.Parent = victoryOverlay

local vicRebuildBtn = Instance.new("TextButton")
vicRebuildBtn.Size = UDim2.fromOffset(220, 44)
vicRebuildBtn.Position = UDim2.new(0.5, -110, 1, -62)
vicRebuildBtn.BackgroundColor3 = Color3.fromRGB(48, 148, 102)
vicRebuildBtn.Font = Enum.Font.GothamBold
vicRebuildBtn.TextSize = 14
vicRebuildBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
vicRebuildBtn.Text = "REBUILD & PLAY AGAIN"
vicRebuildBtn.Parent = victoryOverlay
addCorner(vicRebuildBtn, 8)

local function refreshUi()
	local totalIntact = 0
	local totalActive = 0

	for _, countryId in ipairs(SirenConfig.COUNTRY_ORDER) do
		local country = SirenConfig.COUNTRIES[countryId]
		local countryTotal = #country.towers
		local intact = 0
		local active = 0
		local mode = country.defaultMode
		for _, st in pairs(sirenStates) do
			if st.countryId == countryId then
				mode = st.mode
				if not st.destroyed then
					intact += 1
					totalIntact += 1
					if st.active then
						active += 1
						totalActive += 1
					end
				end
			end
		end

		local refs = countryRows[countryId]
		if refs then
			refs.modeBtn.Text = mode
			if intact == 0 then
				refs.statusLabel.Text = "0/" .. tostring(countryTotal) .. " INTACT - DESTROYED"
				refs.statusLabel.TextColor3 = Color3.fromRGB(235, 92, 86)
				refs.toggleBtn.Text = "OFFLINE"
				refs.toggleBtn.BackgroundColor3 = Color3.fromRGB(58, 62, 72)
			elseif active > 0 then
				refs.statusLabel.Text = tostring(intact) .. "/" .. tostring(countryTotal) .. " INTACT - SOUNDING"
				refs.statusLabel.TextColor3 = Color3.fromRGB(255, 195, 68)
				refs.toggleBtn.Text = "SILENCE"
				refs.toggleBtn.BackgroundColor3 = Color3.fromRGB(64, 152, 92)
			else
				refs.statusLabel.Text = tostring(intact) .. "/" .. tostring(countryTotal) .. " INTACT - STANDBY"
				refs.statusLabel.TextColor3 = Color3.fromRGB(130, 195, 145)
				refs.toggleBtn.Text = "ACTIVATE"
				refs.toggleBtn.BackgroundColor3 = Color3.fromRGB(205, 82, 42)
			end

			for idx, tBtn in ipairs(refs.towerBtns) do
				local sirenId = countryId .. "_" .. tostring(idx)
				local st = sirenStates[sirenId]
				if st and st.destroyed then
					tBtn.BackgroundColor3 = Color3.fromRGB(48, 30, 34)
					tBtn.TextColor3 = Color3.fromRGB(165, 110, 110)
				elseif st and st.active then
					tBtn.BackgroundColor3 = Color3.fromRGB(196, 118, 32)
					tBtn.TextColor3 = Color3.fromRGB(255, 250, 235)
				else
					tBtn.BackgroundColor3 = Color3.fromRGB(34, 42, 58)
					tBtn.TextColor3 = Color3.fromRGB(224, 232, 245)
				end
			end
		end
	end

	intactValue.Text = tostring(totalIntact) .. " / " .. tostring(totalWorldSirens)
	activeValue.Text = tostring(totalActive) .. " ACTIVE"
	scoreValue.Text = tostring(tornadoState.score) .. " PTS"

	if tornadoState.active then
		formValue.Text = tornadoState.rating .. (if tornadoState.surging then " SURGE!" else " TORNADO")
		formValue.TextColor3 = Color3.fromRGB(255, 145, 72)
		tornadoBtn.Text = "EXIT TORNADO [T]"
		tornadoBtn.BackgroundColor3 = Color3.fromRGB(185, 48, 56)
		surgeBtn.Visible = true
	else
		formValue.Text = "OPERATOR"
		formValue.TextColor3 = Color3.fromRGB(115, 210, 255)
		tornadoBtn.Text = "BECOME TORNADO [T]"
		tornadoBtn.BackgroundColor3 = Color3.fromRGB(205, 86, 38)
		surgeBtn.Visible = false
	end
end

local function setDispatchVisible(visible: boolean)
	dispatchVisible = visible
	dispatchPanel.Visible = visible
end

-- Button connections
tornadoBtn.Activated:Connect(function()
	toggleTornadoRemote:FireServer()
end)

surgeBtn.MouseButton1Down:Connect(function()
	if tornadoState.active and not isSurgingHeld then
		isSurgingHeld = true
		tornadoSurgeRemote:FireServer(true)
	end
end)
surgeBtn.MouseButton1Up:Connect(function()
	if isSurgingHeld then
		isSurgingHeld = false
		tornadoSurgeRemote:FireServer(false)
	end
end)

dispatchBtn.Activated:Connect(function()
	setDispatchVisible(not dispatchVisible)
end)
closePanelBtn.Activated:Connect(function()
	setDispatchVisible(false)
end)
rebuildBtn.Activated:Connect(function()
	victoryOverlay.Visible = false
	worldRebuildRemote:FireServer()
end)
rebuildAllBtn.Activated:Connect(function()
	victoryOverlay.Visible = false
	worldRebuildRemote:FireServer()
end)
vicRebuildBtn.Activated:Connect(function()
	victoryOverlay.Visible = false
	worldRebuildRemote:FireServer()
end)
activateAllBtn.Activated:Connect(function()
	sirenCommandRemote:FireServer("activate_all")
end)
silenceAllBtn.Activated:Connect(function()
	sirenCommandRemote:FireServer("silence_all")
end)

-- Keyboard shortcuts
UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.T then
		toggleTornadoRemote:FireServer()
	elseif input.KeyCode == Enum.KeyCode.M then
		setDispatchVisible(not dispatchVisible)
	elseif input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		if tornadoState.active and not isSurgingHeld then
			isSurgingHeld = true
			tornadoSurgeRemote:FireServer(true)
		end
	end
end)

UserInputService.InputEnded:Connect(function(input: InputObject)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		if isSurgingHeld then
			isSurgingHeld = false
			tornadoSurgeRemote:FireServer(false)
		end
	end
end)

-- Remote listeners
sirenStateSyncRemote.OnClientEvent:Connect(function(states: any)
	if typeof(states) == "table" then
		sirenStates = states
		refreshUi()
	end
end)

tornadoStateSyncRemote.OnClientEvent:Connect(function(state: any)
	if typeof(state) == "table" then
		tornadoState = state
		if not tornadoState.active then
			isSurgingHeld = false
		end
		local tier = SirenConfig.EF_TIERS[tornadoState.efIndex] or SirenConfig.EF_TIERS[1]
		if tornadoState.active then
			player.CameraMinZoomDistance = tier.cameraDistance * 0.75
			player.CameraMaxZoomDistance = math.max(96, tier.cameraDistance * 1.4)
		else
			player.CameraMinZoomDistance = 8
			player.CameraMaxZoomDistance = 90
		end
		refreshUi()
	end
end)

local alertCounter = 0
alertBroadcastRemote.OnClientEvent:Connect(function(payload: any)
	if typeof(payload) ~= "table" then
		return
	end
	if payload.openDispatch then
		setDispatchVisible(true)
		return
	end
	if payload.victory then
		victoryOverlay.Visible = true
	end
	alertCounter += 1
	local myId = alertCounter
	alertTitle.Text = if typeof(payload.title) == "string" then payload.title else "ALERT"
	alertMsg.Text = if typeof(payload.message) == "string" then payload.message else ""
	if typeof(payload.color) == "Color3" then
		alertTitle.TextColor3 = payload.color
	end
	alertBanner.Visible = true
	task.delay(4.5, function()
		if alertCounter == myId then
			alertBanner.Visible = false
		end
	end)
end)

-- Subtle tornado camera shake
RunService.RenderStepped:Connect(function()
	local char = player.Character
	if not char then
		return
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	if tornadoState.active then
		local intensity = (0.14 + tornadoState.efIndex * 0.08) * (if tornadoState.surging then 1.8 else 1.0)
		hum.CameraOffset = Vector3.new(
			(math.random() - 0.5) * intensity,
			(math.random() - 0.5) * intensity,
			(math.random() - 0.5) * intensity
		)
	elseif hum.CameraOffset.Magnitude > 0.001 then
		hum.CameraOffset = Vector3.zero
	end
end)

refreshUi()
