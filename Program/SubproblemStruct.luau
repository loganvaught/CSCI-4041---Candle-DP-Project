-- A "library" file for creating SubproblemStruct objects, so they can be indexed in our subproblem matrix

-- Lua doesn't support OOP natively, this is a workaround for object oriented programming
local SubproblemStruct = {}
SubproblemStruct.__index = SubproblemStruct

-- Store the subproblems and keep the context for the current problem alive

local subproblemMatrix = {}
local context = {
	n = -1, -- The number of elements. Used for calculating how far we can move
	candlesArray = {},
	totalOverlap = 0, -- Number of times any subproblem is called but already has been calculated
	numberSuproblems = 0,
	startingCandle = -1,
	originalProblem = nil,
}

function SubproblemStruct.Calculate(nodeOn, left, right, timeElapsed)
	if context.n == -1 then
		print("Initialize context first with SubproblemStruct.InitializeContext(candlesArray)")
		return
	end
	
	local newSubproblem = {}
	setmetatable(newSubproblem, SubproblemStruct)
	
	-- Check if this is the first subproblem
	if context.originalProblem == nil then
		context.originalProblem = newSubproblem
	end
	
	local indexingString = ("B("..tostring(nodeOn)..", "..tostring(left)..", "..tostring(right)..", "..tostring(timeElapsed)..")")
	-- Try to find it in our matrix. If it is not found, findSubproblem will be nil
	local findSubproblem = subproblemMatrix[indexingString]
	
	context.numberSuproblems += 1
	
	if findSubproblem == nil then
		-- Create it
		newSubproblem.nodeOn = nodeOn
		newSubproblem.left = left
		newSubproblem.right = right
		newSubproblem.timeElapsed = timeElapsed
		newSubproblem.timesIndexed = 1
		
		-- Extra properties for tracking / printing out / verifying
		newSubproblem.fuelLeft = 0
		
		-- Calculate. Bellman equation!
		
		newSubproblem.next = nil -- For tracking our path
		newSubproblem.answer = 0
		
		-- This candle's point
		local fuel = context.candlesArray[nodeOn] - timeElapsed
		if fuel > 0 then
			newSubproblem.answer += 1
			newSubproblem.fuelLeft = fuel
		end
		
		-- Points from blowing out left-most available candle, and recurrence!
		local leftPoints = 0
		local leftSubproblem = nil
		if left > 1 then
			local distance = math.abs((left - 1) - nodeOn)
			leftSubproblem = SubproblemStruct.Calculate(left - 1, left - 1, right, timeElapsed + distance)
			leftPoints += leftSubproblem.answer
		end
		
		-- Points from blowing out right-most available candle, and recurrence!
		local rightPoints = 0
		local rightSubproblem = nil
		if right < context.n then
			local distance = math.abs((right + 1) - nodeOn)
			rightSubproblem = SubproblemStruct.Calculate(right + 1, left, right + 1, timeElapsed + distance)
			rightPoints += rightSubproblem.answer
		end
		
		if leftSubproblem ~= nil and leftPoints >= rightPoints then
			newSubproblem.answer += leftPoints
			newSubproblem.next = leftSubproblem
		elseif rightSubproblem ~= nil then
			newSubproblem.answer += rightPoints
			newSubproblem.next = rightSubproblem
		end
		
		-- Store it in our subproblems matrix
		subproblemMatrix[indexingString] = newSubproblem
		
		return newSubproblem
	else
		findSubproblem.timesIndexed += 1
		context.totalOverlap += 1
		return findSubproblem
	end
end

function SubproblemStruct.InitializeContext(candlesArray, startingCandle)
	context.n = #candlesArray
	context.candlesArray = candlesArray
	context.totalOverlap = 0
	context.numberSuproblems = 0
	context.startingCandle = startingCandle
	context.originalProblem = nil
end

function SubproblemStruct.Erase()
	context.n = -1
	context.totalOverlap = 0
	context.numberSuproblems = 0
	context.startingCandle = -1
	context.candlesArray = {}
	context.originalProblem = nil
	subproblemMatrix = {}
end

function SubproblemStruct.PrintContext()
	local candlesString = ""
	
	for _,v in pairs(context.candlesArray) do
		candlesString = candlesString.." "..tostring(v)
	end
	
	print("Candles:"..candlesString)
	print("Starting index: "..tostring(context.startingCandle))
	
	local pathString = ""
	local nextSubproblem = context.originalProblem
	while nextSubproblem ~= nil do
		pathString = pathString.." ("..tostring(nextSubproblem.nodeOn)..", "..tostring(nextSubproblem.fuelLeft)..")"
		nextSubproblem = nextSubproblem.next
	end
	print("Path:"..pathString)
	print("Answer: "..tostring(context.originalProblem.answer))
	
	print("Total subproblems called: "..tostring(context.numberSuproblems))
	print("Number of Overlap: "..tostring(context.totalOverlap))
	--print(subproblemMatrix)
end

function SubproblemStruct.GetAnswer()
	if context.n == -1 then
		return -1
	end
	
	return context.originalProblem.answer
end

function SubproblemStruct.GetTotalSubproblems()
	if context.n == -1 then
		return -1
	end

	return context.numberSuproblems
end

function SubproblemStruct.GetOverlap()
	if context.n == -1 then
		return -1
	end

	return context.totalOverlap
end

function SubproblemStruct.GetPathString()
	if context.n == -1 then
		return "Error: Context not initialized. This is not client's fault"
	end
	
	local pathString = ""
	local nextSubproblem = context.originalProblem
	while nextSubproblem ~= nil do
		-- If statement for spacing formatting quirk handling for first element
		if pathString == "" then
			pathString = tostring(nextSubproblem.nodeOn)
		else
			pathString = pathString.." "..tostring(nextSubproblem.nodeOn)
		end
		nextSubproblem = nextSubproblem.next
	end
	
	return "Path: ["..pathString.."]"
end

return SubproblemStruct
