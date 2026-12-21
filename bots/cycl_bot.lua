-- cycl_bot

local move = math.random(1, 3)

return {
	name = "Cyclotron",
	func = function(moves)
		return 1 + (move + #moves) % 3
	end
}
