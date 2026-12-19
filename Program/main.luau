-- Test array of candles (Values are amount of fuel)
local candles = {}
local candleToStartAt = 40 -- 1-indexed

-- Populate candles with random integers (not necessary if already manually populated)
for i = 1, 80, 1 do -- Avoid going larger, or the server might crash!
	candles[i] = math.random(1, 500)
end

-- Initialize SubproblemStruct values
local SubproblemStruct = require(game:GetService("ServerScriptService"):WaitForChild("SubproblemStruct"))
SubproblemStruct.Erase()
SubproblemStruct.InitializeContext(candles, candleToStartAt)

-- Calculate, and print the answer in the Roblox Studio output
local answer = SubproblemStruct.Calculate(candleToStartAt, candleToStartAt, candleToStartAt, 0).answer
SubproblemStruct.PrintContext()