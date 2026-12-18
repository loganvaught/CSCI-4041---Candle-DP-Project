--[[
Main program that uses SubproblemStruct (A module script I made in Roblox Studio)
to calculate the optimal (or AN optimal, if there's more than one) path to travel
between candles to blow them out, in order to maximize the number you blow out
(before they die).

The program starts at the candle index stored in "candleToStartAt" (1-indexed list)
Uses the array "candles", where each value is the amount of fuel for every candle.
Going left or right takes away 1 fuel from each candle (internally represented by
candle fuel - time elapsed)

Future improvements would be:
- Terminating early once the total time elapsed has been more than the largest
  value in the candle list. Currently, the program has to check every candle,
  even when all of them are dead.

Findings:
- Starting at index 1, or N, is trivial, taking N subproblem calculations
- Starting in the middle leads to the most subproblem calculations
- For larger N, more overlap occurs and caching becomes more necessary
- I think its O(N^4)

How To Run:
- Download Roblox Studio
]]

-- Test array of candles (Values are amount of fuel)
local candles = {}
local candleToStartAt = 50 -- 1-indexed


--Populate candles with random integers (not necessary if already manually populated)
for i = 1, 100, 1 do
	candles[i] = math.random(1, 500)
end

-- Initialize SubproblemStruct values
local SubproblemStruct = require(game:GetService("ServerScriptService"):WaitForChild("SubproblemStruct"))
SubproblemStruct.Erase()
SubproblemStruct.InitializeContext(candles, candleToStartAt)

-- Calculate, and print the answer in the Roblox Studio output
local answer = SubproblemStruct.Calculate(candleToStartAt, candleToStartAt, candleToStartAt, 0).answer
SubproblemStruct.PrintContext()