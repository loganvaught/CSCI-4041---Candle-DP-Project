My program solves a specific problem:

Given a list of candles with varying fuels, and starting at some index, how many candles can you blow out before they die? Going left or right removes 1 fuel from all candles.

Limitations: 
- On Roblox Studio, I am unable to compute the answers to a list of more than 80 candles without the server crashing.
- I am unsure if there is a faster method at this time, but one future improvement is to terminate early once the time elapsed has surpassed the fuel of the largest candle to begin with.
Findings:
- Starting at index 1, or N, is trivial, taking N subproblem calculations
- Starting in the middle leads to the most subproblem calculations
- For larger N, more overlap occurs and caching becomes more necessary
- Based on how the reported number of subproblems scales with N, and based on of the architecture, I believe the program is O(N^4)

## How to Run
You can either:

Play the game on Roblox (Roblox download required), with an interactive UI.
[Link to Roblox Game](https://www.roblox.com/games/80029826597375/Dynamic-Programming-Task)

Or,

Set up the basic files in Roblox Studio (Roblox Studio download required)
1. Download Roblox Studio
2. Create a new experience
3. In the Explorer tab, under ServerScriptService, create a new module script, and add the contents of SubproblemStruct.luau. Name the script SubproblemStruct
4. In the Explorer tab, also under ServerScriptService, create a regular script, and add the contents of main.luau. The name does not matter.
5. In the script from step 4, add your input candle fuel into the "candles" array. Form: {fuel1, fuel2, fuel3}. Add your input starting index into the "candleToStartAt" variable. candleToStartAt must be within bounds of 1 to N (the candles array is 1-indexed).
7. Press RUN, and the output will be displayed in the output window (You may need to enable the output tab)
<img width="293" height="303" alt="image" src="https://github.com/user-attachments/assets/92ef6ca5-ae59-467b-a2e2-567746e00414" />
