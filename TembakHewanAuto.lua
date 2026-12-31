-- Check for table that is shared between executions.
if not shared then
	return warn("No shared, no script.")
end

-- Constants.
local LOG_FILE = "BloxPassLog.txt"
local AUTO_INTERVAL = 60
local CALL_DELAY = 0.6

-- Services.
local replicatedStorage = game:GetService("ReplicatedStorage")

-- Detach the previous instance.
if shared.BloxPassClaim then
	shared.BloxPassClaim.detach()
end

local BloxPassClaim = { running = true, auto = false, busy = false }
shared.BloxPassClaim = BloxPassClaim

-- State.
local actionRemote = replicatedStorage:WaitForChild("Remotes"):WaitForChild("Action")
local passConfig = nil
local logLines = {}
local logLabel = nil

---@module Utility.Data2Code
local dataOk, Data2Code = pcall(function()
	return loadstring(game:HttpGet("https://raw.githubusercontent.com/Awakenchan/GcViewerV2/refs/heads/main/Utility/Data2Code%40Amity.lua"))()
end)

local function serialize(value)
	if dataOk and Data2Code then
		local ok, result = pcall(Data2Code.Convert, value, false)
		if ok then
			return result
		end
	end

	return tostring(value)
end

local function addLog(text)
	table.insert(logLines, string.format("[%s] %s", os.date("%H:%M:%S"), text))

	if logLabel then
		local first = math.max(1, #logLines - 13)
		logLabel.Text = table.concat(logLines, "\n", first)
	end

	pcall(writefile, LOG_FILE, table.concat(logLines, "\n"))
end

-- Read the battle pass config straight from the game.
local function findConfig()
	for _, value in ipairs(getgc(true)) do
		local pass = type(value) == "table" and rawget(value, "BloxPass")
		if type(pass) == "table" and rawget(pass, "Step") and rawget(pass, "Daily") then
			return pass
		end
	end

	return nil
end

local function call(...)
	local args = { "BloxPass", ... }
	local ok, result = pcall(actionRemote.InvokeServer, actionRemote, unpack(args))
	addLog(string.format("%s -> ok=%s result=%s", serialize(args), tostring(ok), serialize(result)))
	task.wait(CALL_DELAY)
	return ok and result or nil
end

local function getLevel(xp)
	local level = 0

	while level < passConfig.Max and passConfig.Step * (level + 1) * (level + 2) // 2 <= xp do
		level = level + 1
	end

	return level
end

-- Claim only the missions the game itself marks as ready.
local function claimMissions(data)
	for box, missions in pairs({ D = passConfig.Daily, W = passConfig.Weekly }) do
		local progress = data[box] or {}

		for index, mission in ipairs(missions) do
			local claimed = bit32.btest(progress.C or 0, bit32.lshift(1, index - 1))
			if not claimed and (progress[mission.Key] or 0) >= mission.Goal then
				call("Mission", box, index)
			end
		end
	end
end

local function countRewards(data)
	local pending = 0
	local level = getLevel(data.X or 0)

	for index = 1, level do
		local bit = bit32.lshift(1, index - 1)

		if not bit32.btest(data.F or 0, bit) then
			pending = pending + 1
		end

		if data.Pre and not bit32.btest(data.E or 0, bit) then
			pending = pending + 1
		end
	end

	return pending, level
end

local function claimEverything()
	local data = call("Get")
	if not data then
		return addLog("Gagal ambil data pass")
	end

	claimMissions(data)

	data = call("Get") or data

	local pending, level = countRewards(data)
	addLog(string.format("Level %d | XP %s | premium %s | belum diklaim %d", level, tostring(data.X), tostring(data.Pre and true or false), pending))

	if pending == 0 then
		return addLog("Ga ada reward yg bisa diklaim")
	end

	call("All")

	local after = call("Get")
	if after then
		addLog(string.format("Selesai, sisa %d", countRewards(after)))
	end
end

local function run()
	if BloxPassClaim.busy then
		return
	end

	BloxPassClaim.busy = true

	local ok, err = xpcall(claimEverything, debug.traceback)
	if not ok then
		addLog("Error: " .. tostring(err))
	end

	BloxPassClaim.busy = false
end

-- Interface.
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BloxPassClaim"
screenGui.ResetOnSpawn = false
screenGui.Parent = gethui()

function BloxPassClaim.detach()
	BloxPassClaim.running = false
	screenGui:Destroy()
end

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(380, 260)
frame.Position = UDim2.new(0.5, -190, 0.5, -130)
frame.BackgroundColor3 = Color3.fromRGB(20, 34, 26)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui
Instance.new("UICorner").Parent = frame

logLabel = Instance.new("TextLabel")
logLabel.Size = UDim2.new(1, -16, 1, -56)
logLabel.Position = UDim2.fromOffset(8, 8)
logLabel.BackgroundColor3 = Color3.fromRGB(10, 18, 14)
logLabel.TextColor3 = Color3.fromRGB(230, 240, 232)
logLabel.Font = Enum.Font.Code
logLabel.TextSize = 11
logLabel.TextXAlignment = Enum.TextXAlignment.Left
logLabel.TextYAlignment = Enum.TextYAlignment.Bottom
logLabel.TextTruncate = Enum.TextTruncate.AtEnd
logLabel.ClipsDescendants = true
logLabel.Text = ""
logLabel.Parent = frame

local function createButton(text, column, callback)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(0.25, -10, 0, 34)
	button.Position = UDim2.new(0.25 * column, 8, 1, -42)
	button.BackgroundColor3 = Color3.fromRGB(230, 120, 30)
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 12
	button.Text = text
	button.Parent = frame
	Instance.new("UICorner").Parent = button

	button.MouseButton1Click:Connect(function()
		callback(button)
	end)
end

createButton("Klaim", 0, function()
	task.spawn(run)
end)

createButton("Auto: OFF", 1, function(button)
	BloxPassClaim.auto = not BloxPassClaim.auto
	button.Text = BloxPassClaim.auto and "Auto: ON" or "Auto: OFF"
end)

createButton("Salin Log", 2, function()
	setclipboard(table.concat(logLines, "\n"))
	addLog("Log disalin")
end)

createButton("Tutup", 3, function()
	BloxPassClaim.detach()
end)

passConfig = findConfig()

if not passConfig then
	return addLog("Config BloxPass ga ketemu, tunggu game loading lalu execute ulang")
end

addLog("Siap. Season " .. tostring(passConfig.Season))

-- Keep claiming while auto mode is on.
task.spawn(function()
	while BloxPassClaim.running do
		if BloxPassClaim.auto then
			run()
		end

		task.wait(AUTO_INTERVAL)
	end
end)
