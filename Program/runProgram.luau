-- Alternative to candleDP when ran in-game
local runProgramEvent = game:GetService("ReplicatedStorage"):WaitForChild("runProgram")
local SubproblemStruct = require(game:GetService("ServerScriptService"):WaitForChild("SubproblemStruct"))

runProgramEvent.OnServerEvent:Connect(function(clientFrom, args)
	-- Assuming the args are not exploited... They are in the form
	-- args[1] = candles
	-- args[2] = candleToStartAt
	
	local candles = args[1]
	local candleToStartAt = args[2]
	
	-- Initialize subproblem library values
	SubproblemStruct.Erase()
	SubproblemStruct.InitializeContext(candles, candleToStartAt)

	local answer = SubproblemStruct.Calculate(candleToStartAt, candleToStartAt, candleToStartAt, 0)
	
	local returningTable = {
		SubproblemStruct.GetAnswer(), -- args[1], answer
		SubproblemStruct.GetTotalSubproblems(), -- args[2], # subproblems
		SubproblemStruct.GetOverlap(), -- args[3], overlap
		SubproblemStruct.GetPathString(), -- args[4], visit path, string
		candles, -- args[5], the candles, returned for convenience
		candleToStartAt, -- args[6], the starting point, returned fro convenience
	}
	
	runProgramEvent:FireClient(clientFrom, returningTable)
end)