-- Globals (defines)
local MANUAL_ENUM = 1
local RANDOM_ENUM = 2
local MAX_CANDLES = 80
-- Answer items
local answerFrame = script.Parent:WaitForChild("answer")
local answerClose = answerFrame:WaitForChild("close")
local answerStats = answerFrame:WaitForChild("stats") -- Display # subproblems and # overlap
local answerDescription = answerFrame:WaitForChild("description") -- Display the path
local answerCandles = answerFrame:WaitForChild("candles") -- Display the candles inputted, and the starting index
-- Input items
local inputFrame = script.Parent:WaitForChild("input")
local inputManualBox = inputFrame:WaitForChild("manualEntry")
local inputManualRun = inputFrame:WaitForChild("manual")
local inputRandomRun = inputFrame:WaitForChild("random")
local inputNBox = inputFrame:WaitForChild("n")
local inputMinBox = inputFrame:WaitForChild("min")
local inputMaxBox = inputFrame:WaitForChild("max")
local inputManualStartBox = inputFrame:WaitForChild("manualStartPoint")
local inputRandomStartBox = inputFrame:WaitForChild("randomStartPoint")
-- Other items
local display = script.Parent:WaitForChild("display")
local displayText = display:WaitForChild("display")
local displayClose = display:WaitForChild("close")

-- Server items
local runProgramEvent = game:GetService("ReplicatedStorage"):WaitForChild("runProgram")






--[[ CLIENT CODE ]] --
local function displayFlash(message)
	displayText.Text = message
	display.Visible = true
end

displayClose.MouseButton1Up:Connect(function()
	display.Visible = false
end)

local startPoint = 0
local candles = {}

local function generateRequirements(runType)
	if runType == MANUAL_ENUM then
		-- Make sure all manual boxes filled and get their values
		-- Candle Box
		local candleBoxString = inputManualBox.Text
		local numbers = {}
		
		-- Match every chunk of non-whitespace characters, add to numbers list
		for token in string.gmatch(candleBoxString, "%S+") do
			local num = tonumber(token)
			if num then
				table.insert(numbers, num)
			else
				displayFlash("Spaces and numerals only! Manual run detected, but entries had a weird character.")
				return 0
			end
		end
		
		if #numbers == 0 then
			displayFlash("Add more candles! Manual run detected, but #entries is 0.")
			return 0
		end
		
		if #numbers > MAX_CANDLES then
			displayFlash("Invalid candle count! Manual run detected, but you either added < 1, or > "..tostring(MAX_CANDLES).." candles. The computer can't handle that!")
			return 0
		end
		
		candles = numbers
		
		local startNumber = tonumber(inputManualStartBox.Text)
		if not startNumber then
			displayFlash("Invalid starting candle index! Manual run detected, but that box had a weird character. Provide one number")
			return 0
		end
		
		if startNumber < 1 or startNumber > #numbers then
			displayFlash("Invalid starting candle index! Manual run detected, but index was < 1 or > N. Provide a 1-indexed number")
			return 0
		end
		
		startPoint = startNumber
		
		return 1
	elseif runType == RANDOM_ENUM then
		-- Make sure all random boxes are filled and get their values
		local minNumber = tonumber(inputMinBox.Text)
		if not minNumber then
			displayFlash("Invalid min RNG value! Random run detected, but MIN had a weird character. Provide one number")
			return 0
		end
		
		local maxNumber = tonumber(inputMaxBox.Text)
		if not maxNumber then
			displayFlash("Invalid min RNG value! Random run detected, but MAX had a weird character. Provide one number")
			return 0
		end
		
		local NNumber = tonumber(inputNBox.Text)
		if not NNumber then
			displayFlash("Invalid N RNG value! Random run detected, but number-of-candles box had a weird character. Provide one number")
			return 0
		end
		
		if NNumber < 1 or NNumber > MAX_CANDLES then
			displayFlash("Invalid N RNG value! Random run detected, but you either put < 1, or > "..tostring(MAX_CANDLES).." candles. The computer can't handle that!")
			return 0
		end
		
		if minNumber > maxNumber then
			displayFlash("Invalid min/max range! Random run detected, but min was > max.")
			return 0
		end
		
		local numbers = {}
		for i = 1, NNumber, 1 do
			numbers[i] = math.random(minNumber, maxNumber) -- Generate random integer from 1 to 500 inclusive, at this index
		end
		
		candles = numbers
		
		local startNumber = tonumber(inputRandomStartBox.Text)
		if not startNumber then
			displayFlash("Invalid starting candle index! Random run detected, but that box had a weird character. Provide one number")
			return 0
		end

		if startNumber < 1 or startNumber > #numbers then
			displayFlash("Invalid starting candle index! Random run detected, but index was < 1 or > N. Provide a 1-indexed number")
			return 0
		end

		startPoint = startNumber
		
		return 1
	else
		return 0
	end
end

inputManualRun.MouseButton1Up:Connect(function()
	local success = generateRequirements(MANUAL_ENUM)
	if success == 1 then
		local args = {candles, startPoint}
		runProgramEvent:FireServer(args)
		displayFlash("Generating answer... May take longer for larger N")
	end
end)

inputRandomRun.MouseButton1Up:Connect(function()
	local success = generateRequirements(RANDOM_ENUM)
	if success == 1 then
		local args = {candles, startPoint}
		runProgramEvent:FireServer(args)
		displayFlash("Generating answer... May take longer for larger N")
	end
end)

runProgramEvent.OnClientEvent:Connect(function(args)
	-- Assuming the server does its job right, this function is called when it has results for you
	-- args[1] is the answer number
	-- args[2] is the total subproblem amount
	-- args[3] is the total overlap
	-- args[4] is the path, as a string
	-- args[5] is the candle input, returned back for convenience
	-- args[6] is the candle start index, returned back for convenience
	
	local candlesString = ""

	for _,v in pairs(args[5]) do
		-- If statement to handle space formatting quirk at first element append
		if candlesString == "" then
			candlesString = tostring(v)
		else
			candlesString = candlesString.." "..tostring(v)
		end
	end

	candlesString = "Candles: ["..candlesString.."]".." | Starting index: "..tostring(args[6])
	answerCandles.Text = candlesString
	
	local statsText = "Answer: "..tostring(args[1]).." | #Subproblems: "..tostring(args[2]).." | #Overlap: "..tostring(args[3])
	answerStats.Text = statsText
	
	local pathText = args[4]
	answerDescription.Text = pathText
	
	answerFrame.Visible = true
	inputFrame.Visible = false
	display.Visible = false
end)

answerClose.MouseButton1Up:Connect(function()
	answerFrame.Visible = false
	inputFrame.Visible = true
end)